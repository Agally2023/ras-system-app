// Generates the Studio 5000 Logix Designer program for the RAS hatchery from the project's own tag list and limits.
// Run:  node generate.mjs      Output: RAS_Hatchery.L5X, RAS_Hatchery_IO_List.csv, routines/*.st
// The limits below are the farm standards used by the HMI/SCADA (src/lib/standards.ts) and the loop settings used by the DCS page.
import fs from 'node:fs'

const LINES = ['1A', '1B', '2A', '2B', '3A', '3B']
const JARS_PER_LINE = 18, NJARS = LINES.length * JARS_PER_LINE, REGS_PER_LINE = 80
const P = { crit: 1, high: 2, med: 3, low: 4 }
const f = n => { n = Math.round(n * 1e6) / 1e6; return Number.isInteger(n) ? n.toFixed(1) : String(n) }
const q = 70, rt = LINES.length * q

// ---- points: [member, description, unit, lo, hi, alarmLow, alarmHigh, priority, tolerance]
const PLANT = [
  ['PT100', 'Pump discharge pressure', 'bar', 0, 4, 0.15, 1, P.high, 0],
  ['FT100', 'Total supply flow', 'L/min', 0, 1000, 0.8 * rt, 1.2 * rt, P.high, 0],
  ['TT100', 'Sump water temperature', 'C', 0, 50, 26, 31, P.high, 0],
  ['AT100', 'Sump dissolved oxygen', 'mg/L', 0, 20, 5, 12, P.crit, 0],
]
const LINEPT = [
  ['FT', 'flow', 'L/min', 0, 300, Math.round(0.8 * q), Math.round(1.2 * q), P.high, 0],
  ['PT', 'header pressure', 'bar', 0, 2.5, 0.08, 0.6, P.high, 0],
  ['TT', 'temperature', 'C', 0, 50, 26, 31, P.high, 0],
  ['DOin', 'inlet dissolved oxygen', 'mg/L', 0, 20, 6, 12, P.high, 0],
  ['DOout', 'overflow dissolved oxygen', 'mg/L', 0, 20, 5, 12, P.crit, 0],
  ['ZT', 'mean valve position', '%', 0, 100, null, null, P.low, 0],
]
const WQ = [
  ['WQ_NH3', 'Ammonia', 'mg/L', 0, 10, null, 0.25, P.crit, 0],
  ['WQ_NO2', 'Nitrite', 'mg/L', 0, 5, null, 0, P.crit, 0.01],
  ['WQ_NO3', 'Nitrate', 'mg/L', 0, 200, null, 0, P.med, 0.01],
  ['WQ_PH', 'pH', '', 0, 14, 6.8, 8.2, P.high, 0],
  ['WQ_ALK', 'Alkalinity', 'mg/L', 0, 300, null, 100, P.med, 0],
  ['WQ_TURB', 'Turbidity', 'NTU', 0, 100, null, 15, P.med, 0],
  ['WQ_CAH', 'Calcium hardness', 'mg/L', 0, 500, null, 200, P.med, 0],
  ['WQ_HARD', 'Total water hardness', 'mg/L CaCO3', 0, 500, null, null, P.low, 0],
]
const JARPT = [   // register offset within the jar's 4 registers; value = register / 100
  ['Flow', 0, 'flow', 'L/min', 0, 10, 3.42, 5.14, P.high],
  ['Oxy', 1, 'oxygen out', 'mg/L', 0, 20, 5, null, P.crit],
  ['Press', 2, 'water pressure', 'bar', 0, 2.5, 0.08, 0.6, P.high],
  ['Temp', 3, 'temperature', 'C', 0, 50, 26, 31, P.high],
]
const PIDS = [   // name, description, PV, SP, Kp, Ti(s), outMin, outMax, hiLimit, deviation band
  ['PID_F', 'Pump speed (pressure)', 'PT100', 0.2, 60, 15, 0, 110, 0.6, 0.08],
  ['PID_D', 'Aeration valve (sump oxygen)', 'AT100', 6.5, 40, 120, 0, 100, 0, 1.0],
  ['PID_T', 'Heater and chiller (temperature)', 'TT100', 29, 50, 180, -100, 100, 0, 1.5],
]

// ---- data types ------------------------------------------------------------------------------------------
const mem = (name, type, radix) => `<Member Name="${name}" DataType="${type}" Dimension="0" Radix="${radix}" Hidden="false" ExternalAccess="Read/Write"/>`
const R = n => mem(n, 'REAL', 'Float'), D = n => mem(n, 'DINT', 'Decimal'), U = (n, t) => mem(n, t, 'NullType')
const dtype = (name, desc, members) => `<DataType Name="${name}" Family="NoFamily" Class="User"><Description><![CDATA[${desc}]]></Description><Members>${members.join('')}</Members></DataType>`
const DATATYPES = [
  dtype('UDT_Analog', 'Analog point: 4-20 mA input, engineering value, limits and alarm state', [
    R('mA'), R('Value'), R('EngLo'), R('EngHi'), R('LoLim'), R('HiLim'), R('Tol'),
    D('UseLo'), D('UseHi'), D('Prio'), D('Bad'), D('Low'), D('High'), D('Cnt'), D('Alarm'), D('Prev'), D('Acked')]),
  dtype('UDT_Line', 'One hatchery line: flow, pressure, temperature, oxygen in and out, mean valve position', ['FT', 'PT', 'TT', 'DOin', 'DOout', 'ZT'].map(n => U(n, 'UDT_Analog'))),
  dtype('UDT_Jar', 'One McDonald jar: flow, oxygen out, pressure, temperature', JARPT.map(j => U(j[0], 'UDT_Analog'))),
  dtype('UDT_PID', 'PI loop with AUTO/MAN, limits and deviation alarm', [
    D('Mode'), D('ModePrev'), R('PV'), R('SP'), R('Kp'), R('Ti'), R('OutMin'), R('OutMax'), R('OutMan'), R('Out'), R('ErrPrev'), R('HiLim'), R('DevBand'), D('DevAlarm'), D('Interlock')]),
]
// ---- tags -----------------------------------------------------------------------------------------------
const tag = (name, type, dims, desc) => {
  const radix = type === 'REAL' ? ' Radix="Float"' : ['DINT', 'INT', 'BOOL'].includes(type) ? ' Radix="Decimal"' : ''
  return `<Tag Name="${name}" TagType="Base" DataType="${type}"${dims ? ` Dimensions="${dims}"` : ''}${radix} Constant="false" ExternalAccess="Read/Write">${desc ? `<Description><![CDATA[${desc}]]></Description>` : ''}</Tag>`
}
const TAGS = [
  ...PLANT.map(p => tag(p[0], 'UDT_Analog', 0, p[1])),
  ...WQ.map(p => tag(p[0], 'UDT_Analog', 0, p[1])),
  tag('Line', 'UDT_Line', LINES.length, 'Index 0..5 = 1A, 1B, 2A, 2B, 3A, 3B'),
  tag('Jar', 'UDT_Jar', NJARS, 'Index = line * 18 + (jar position - 1)'),
  tag('JarBus', 'INT', LINES.length * REGS_PER_LINE, 'Jar sensor bus registers: line * 80 + jar * 4 + (0 flow, 1 oxygen out, 2 pressure, 3 temperature), value x 100, -32768 = sensor fault'),
  ...['PumpRun', 'PumpFault', 'SumpLow'].map(n => tag(n, 'BOOL', 0, 'Digital input')),
  ...['PumpCmd', 'Horn'].map(n => tag(n, 'BOOL', 0, 'Digital output')),
  ...['StartPB', 'StopPB', 'AckAll', 'SilenceHorn'].map(n => tag(n, 'BOOL', 0, 'HMI momentary command')),
  tag('PumpFbFail', 'BOOL', 0, 'Pump commanded but no running feedback for 10 s'),
  tag('HornSilenced', 'BOOL'), tag('InitDone', 'BOOL'),
  ...['VFD_Spd_mA', 'AerValve_mA', 'Heater_mA', 'Chiller_mA'].map(n => tag(n, 'REAL', 0, 'Analog output, 4-20 mA')),
  ...PIDS.map(p => tag(p[0], 'UDT_PID', 0, p[1])),
  tag('AlmCnt', 'DINT', 5, 'Active alarms by priority, index 1 critical, 2 high, 3 medium, 4 low'),
  tag('AlmUnack', 'DINT', 0, 'Active alarms not yet acknowledged'),
  tag('UnackPrev', 'DINT'), tag('DelayScans', 'DINT', 0, 'Scans a limit must be exceeded before the alarm is raised (50 = 5 s at 100 ms)'),
  ...['ScanCtr', 'PidCtr', 'FbCtr', 'i', 'j', 'k', 'Base', 'Raw'].map(n => tag(n, 'DINT')),
  tag('PidErr', 'REAL'),
]

// ---- structured text ------------------------------------------------------------------------------------------
const ind = (s, n = 2) => s.split('\n').map(l => ' '.repeat(n) + l).join('\n')
const scaleSt = r => `IF ${r}.mA < 3.8 OR ${r}.mA > 20.5 THEN\n  ${r}.Bad := 1;\nELSE\n  ${r}.Bad := 0;\n  ${r}.Value := ${r}.EngLo + (${r}.mA - 4.0) / 16.0 * (${r}.EngHi - ${r}.EngLo);\nEND_IF;`
const alarmSt = r => [
  `${r}.Low := 0;`, `${r}.High := 0;`,
  `IF ${r}.Bad = 0 THEN`,
  `  IF ${r}.UseLo = 1 AND ${r}.Value < ${r}.LoLim THEN ${r}.Low := 1; END_IF;`,
  `  IF ${r}.UseHi = 1 AND ${r}.Value > ${r}.HiLim + ${r}.Tol THEN ${r}.High := 1; END_IF;`,
  `END_IF;`,
  `IF ${r}.Low = 1 OR ${r}.High = 1 OR ${r}.Bad = 1 THEN`,
  `  IF ${r}.Cnt < DelayScans THEN ${r}.Cnt := ${r}.Cnt + 1; END_IF;`,
  `ELSE`, `  ${r}.Cnt := 0;`, `END_IF;`,
  `IF ${r}.Cnt >= DelayScans THEN ${r}.Alarm := 1; ELSE ${r}.Alarm := 0; END_IF;`,
  `IF ${r}.Alarm = 1 AND ${r}.Prev = 0 THEN ${r}.Acked := 0; END_IF;`,
  `IF AckAll AND ${r}.Alarm = 1 THEN ${r}.Acked := 1; END_IF;`,
  `${r}.Prev := ${r}.Alarm;`,
  `IF ${r}.Alarm = 1 THEN`,
  `  AlmCnt[${r}.Prio] := AlmCnt[${r}.Prio] + 1;`,
  `  IF ${r}.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;`,
  `END_IF;`,
].join('\n')
const initSt = (r, [, , , lo, hi, al, ah, pr, tol]) => [
  `${r}.EngLo := ${f(lo)}; ${r}.EngHi := ${f(hi)};`,
  `${r}.UseLo := ${al == null ? 0 : 1}; ${r}.LoLim := ${f(al ?? 0)};`,
  `${r}.UseHi := ${ah == null ? 0 : 1}; ${r}.HiLim := ${f(ah ?? 0)};`,
  `${r}.Prio := ${pr}; ${r}.Tol := ${f(tol ?? 0)};`,
].join('\n')
const pidInit = p => `${p[0]}.SP := ${f(p[3])}; ${p[0]}.Kp := ${f(p[4])}; ${p[0]}.Ti := ${f(p[5])};\n${p[0]}.OutMin := ${f(p[6])}; ${p[0]}.OutMax := ${f(p[7])}; ${p[0]}.HiLim := ${f(p[8])}; ${p[0]}.DevBand := ${f(p[9])};\n${p[0]}.Mode := 1; ${p[0]}.ModePrev := 1;`
const pidRun = (L, pv) => `${L}.PV := ${pv}.Value;
IF ${L}.Mode = 1 THEN
  IF ${L}.ModePrev = 0 THEN ${L}.ErrPrev := ${L}.SP - ${L}.PV; END_IF;
  PidErr := ${L}.SP - ${L}.PV;
  IF ${L}.Ti > 0.0 AND ${pv}.Bad = 0 THEN
    ${L}.Out := ${L}.Out + ${L}.Kp * (PidErr - ${L}.ErrPrev) + ${L}.Kp * 1.0 / ${L}.Ti * PidErr;
  END_IF;
  ${L}.ErrPrev := PidErr;
ELSE
  IF ${L}.ModePrev = 1 THEN ${L}.OutMan := ${L}.Out; END_IF;
  ${L}.Out := ${L}.OutMan;
  ${L}.ErrPrev := ${L}.SP - ${L}.PV;
END_IF;
${L}.ModePrev := ${L}.Mode;
IF ${L}.Out > ${L}.OutMax THEN ${L}.Out := ${L}.OutMax; END_IF;
IF ${L}.Out < ${L}.OutMin THEN ${L}.Out := ${L}.OutMin; END_IF;
IF ${L}.Mode = 1 AND ${pv}.Bad = 0 AND ABS(${L}.SP - ${L}.PV) > ${L}.DevBand THEN ${L}.DevAlarm := 1; ELSE ${L}.DevAlarm := 0; END_IF;`

const lineRefs = LINEPT.map(p => `Line[i].${p[0]}`)
const jarRefs = JARPT.map(p => `Jar[i].${p[0]}`)
const staticRefs = [...PLANT, ...WQ].map(p => p[0])

// AI channel plan: same order as the PLC + HMI page (pump 4, then per line 5, then valve position per line, then 8 analysers)
const AI = []
PLANT.forEach(p => AI.push({ ref: p[0], p }))
LINES.forEach((l, i) => ['FT', 'PT', 'TT', 'DOin', 'DOout'].forEach(m => AI.push({ ref: `Line[${i}].${m}`, p: LINEPT.find(x => x[0] === m), line: l })))
LINES.forEach((l, i) => AI.push({ ref: `Line[${i}].ZT`, p: LINEPT.find(x => x[0] === 'ZT'), line: l }))
WQ.forEach(p => AI.push({ ref: p[0], p }))
AI.forEach((a, n) => { a.mod = `AI${String(Math.floor(n / 8) + 1).padStart(2, '0')}`; a.ch = n % 8 })

const ROUT = {}
ROUT.MainRoutine = `// RAS hatchery main routine. Assign this program to a PERIODIC task of 100 ms.
JSR(R01_Init, 0);
JSR(R02_Inputs, 0);
JSR(R03_Pump, 0);
JSR(R04_Control, 0);
JSR(R05_Alarms, 0);
ScanCtr := ScanCtr + 1;
IF ScanCtr >= 1000000 THEN ScanCtr := 0; END_IF;`

ROUT.R01_Init = `// Runs once after download or first scan: engineering ranges, farm standards, alarm priorities, loop settings.
IF NOT InitDone THEN
  DelayScans := 50;
${ind([...PLANT, ...WQ].map(p => initSt(p[0], p)).join('\n'))}
  FOR i := 0 TO ${LINES.length - 1} DO
${ind(LINEPT.map(p => initSt(`Line[i].${p[0]}`, p)).join('\n'), 4)}
  END_FOR;
  FOR i := 0 TO ${NJARS - 1} DO
${ind(JARPT.map(p => initSt(`Jar[i].${p[0]}`, [0, 0, 0, p[4], p[5], p[6], p[7], p[8], 0])).join('\n'), 4)}
  END_FOR;
${ind(PIDS.map(pidInit).join('\n'))}
  PID_F.OutMan := 0.0; PID_D.OutMan := 50.0; PID_T.OutMan := 0.0;
  InitDone := 1;
END_IF;`

ROUT.R02_Inputs = `// 1. MAP YOUR I/O HERE. Uncomment and adjust the lines for your modules (see RAS_Hatchery_IO_List.csv).
//    Analog input modules are assumed set to 4-20 mA with REAL data in mA (low signal 4, high signal 20, low engineering 4, high engineering 20).
//    Example for the first channels (module AI01 = first 8-channel analog input module):
${AI.map(a => `// ${a.ref}.mA := ${a.mod}:I.Ch${a.ch}Data;`).join('\n')}
// PumpRun := DI01:I.Data.0;  PumpFault := DI01:I.Data.1;  SumpLow := DI01:I.Data.2;
// DO01:O.Data.0 := PumpCmd;  DO01:O.Data.1 := Horn;
// AO01:O.Ch0Data := VFD_Spd_mA;  AO01:O.Ch1Data := AerValve_mA;  AO01:O.Ch2Data := Heater_mA;  AO01:O.Ch3Data := Chiller_mA;
// JarBus[] is filled by the jar sensor bus (RS-485 to Modbus RTU interface module, or a gateway).

// 2. Analog scaling: 4-20 mA to engineering units, with wire-break detection (below 3.8 mA or above 20.5 mA).
${staticRefs.map(scaleSt).join('\n')}
FOR i := 0 TO ${LINES.length - 1} DO
${ind(lineRefs.map(scaleSt).join('\n'))}
END_FOR;

// 3. Jar sensor bus: ${JARS_PER_LINE} jars per line, 4 registers per jar, value x 100, -32768 = sensor fault.
FOR i := 0 TO ${LINES.length - 1} DO
  FOR j := 0 TO ${JARS_PER_LINE - 1} DO
    Base := i * ${REGS_PER_LINE} + j * 4;
    k := i * ${JARS_PER_LINE} + j;
${JARPT.map(p => `    Raw := JarBus[Base + ${p[1]}];\n    IF Raw = -32768 THEN Jar[k].${p[0]}.Bad := 1; ELSE Jar[k].${p[0]}.Bad := 0; Jar[k].${p[0]}.Value := Raw / 100.0; END_IF;`).join('\n')}
  END_FOR;
END_FOR;`

ROUT.R03_Pump = `// Duty pump P-1: start / stop with interlocks (momentary HMI buttons).
IF StopPB OR PumpFault OR SumpLow THEN
  PumpCmd := 0;
ELSIF StartPB THEN
  PumpCmd := 1;
END_IF;
StartPB := 0;
StopPB := 0;
// Feedback check: commanded but not running for 10 s (100 scans)
IF PumpCmd AND NOT PumpRun THEN FbCtr := FbCtr + 1; ELSE FbCtr := 0; END_IF;
IF FbCtr > 100 THEN PumpFbFail := 1; ELSE PumpFbFail := 0; END_IF;`

ROUT.R04_Control = `// Three PI loops, executed once per second (every 10 scans of a 100 ms task).
//   PID_F pump speed -> supply pressure (bar)      PID_D aeration valve -> sump oxygen (mg/L)      PID_T heater / chiller -> water temperature (C)
// AUTO = 1, MAN = 0. Switching is bumpless. Interlocks override the loop output.
PidCtr := PidCtr + 1;
IF PidCtr >= 10 THEN
  PidCtr := 0;
${ind(pidRun('PID_F', 'PT100'))}
${ind(pidRun('PID_D', 'AT100'))}
${ind(pidRun('PID_T', 'TT100'))}
END IF_PLACEHOLDER
// Interlocks
PID_F.Interlock := 0; PID_D.Interlock := 0; PID_T.Interlock := 0;
IF SumpLow THEN
  PID_F.Out := 0.0; PID_F.Interlock := 1;
ELSIF PT100.Bad = 0 AND PT100.Value > PID_F.HiLim THEN
  PID_F.Interlock := 1;
  IF PidCtr = 0 THEN PID_F.Out := PID_F.Out - 5.0; IF PID_F.Out < PID_F.OutMin THEN PID_F.Out := PID_F.OutMin; END_IF; END_IF;
END_IF;
IF AT100.Bad = 0 AND AT100.Value < 4.0 THEN PID_D.Out := PID_D.OutMax; PID_D.Interlock := 1; END_IF;
IF TT100.Bad = 0 AND TT100.Value > 31.5 THEN PID_T.Out := PID_T.OutMin; PID_T.Interlock := 1; END_IF;
// Analog outputs, 4-20 mA
IF PumpCmd THEN VFD_Spd_mA := 4.0 + PID_F.Out / 100.0 * 16.0; ELSE VFD_Spd_mA := 4.0; END_IF;
IF VFD_Spd_mA > 20.0 THEN VFD_Spd_mA := 20.0; END_IF;
AerValve_mA := 4.0 + PID_D.Out / 100.0 * 16.0;
IF PID_T.Out >= 0.0 THEN
  Heater_mA := 4.0 + PID_T.Out / 100.0 * 16.0; Chiller_mA := 4.0;
ELSE
  Heater_mA := 4.0; Chiller_mA := 4.0 + (0.0 - PID_T.Out) / 100.0 * 16.0;
END_IF;`
ROUT.R04_Control = ROUT.R04_Control.replace('END IF_PLACEHOLDER', 'END_IF;')

ROUT.R05_Alarms = `// Evaluates every analog point against its limits (with a ${'5'} s delay), counts active and unacknowledged alarms by priority, drives the horn.
AlmCnt[1] := 0; AlmCnt[2] := 0; AlmCnt[3] := 0; AlmCnt[4] := 0;
AlmUnack := 0;
${staticRefs.map(alarmSt).join('\n')}
FOR i := 0 TO ${LINES.length - 1} DO
${ind(lineRefs.map(alarmSt).join('\n'))}
END_FOR;
FOR i := 0 TO ${NJARS - 1} DO
${ind(jarRefs.map(alarmSt).join('\n'))}
END_FOR;
// Horn: pulses while any alarm is unacknowledged, or the pump / level inputs are in fault. SilenceHorn mutes it until a NEW alarm appears.
IF AlmUnack > UnackPrev THEN HornSilenced := 0; END_IF;
IF SilenceHorn THEN HornSilenced := 1; SilenceHorn := 0; END_IF;
IF AlmUnack > 0 OR PumpFault OR SumpLow OR PumpFbFail THEN
  IF HornSilenced THEN Horn := 0; ELSE IF (ScanCtr MOD 10) < 5 THEN Horn := 1; ELSE Horn := 0; END_IF; END_IF;
ELSE
  Horn := 0;
  HornSilenced := 0;
END_IF;
UnackPrev := AlmUnack;
AckAll := 0;`

// ---- assemble L5X --------------------------------------------------------------------------------------------
const esc = s => s.replace(/]]>/g, ']]]]><![CDATA[>')
const routineXml = (name, desc, st) => `<Routine Name="${name}" Type="ST"><Description><![CDATA[${desc}]]></Description><STContent>${st.split('\n').map((l, n) => `<Line Number="${n}"><![CDATA[${esc(l)}]]></Line>`).join('')}</STContent></Routine>`
const DESC = {
  MainRoutine: 'Calls the other routines', R01_Init: 'Ranges, standards, priorities and loop settings', R02_Inputs: 'I/O mapping, scaling, jar bus decoding',
  R03_Pump: 'Pump start/stop and interlocks', R04_Control: 'PI loops, interlocks and analog outputs', R05_Alarms: 'Alarm evaluation, acknowledge and horn',
}
const now = new Date().toUTCString().replace(/^(\w+), (\d+) (\w+) (\d+) ([\d:]+).*/, '$1 $3 $2 $5 $4')
const xml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<RSLogix5000Content SchemaRevision="1.0" SoftwareRevision="${process.env.SW_REV || "33.00"}" TargetName="RAS_Hatchery" TargetType="Program" ContainsContext="true" ExportDate="${now}" ExportOptions="NoRawData L5KData DecoratedData Context Dependencies ForceProtectedEncoding AllProjDocTrans">
<Controller Use="Context" Name="RAS_Controller">
<DataTypes Use="Context">
${DATATYPES.join('\n')}
</DataTypes>
<Programs Use="Context">
<Program Use="Target" Name="RAS_Hatchery" TestEdits="false" MainRoutineName="MainRoutine" Disabled="false" UseAsFolder="false">
<Description><![CDATA[RAS catfish hatchery: ${NJARS} McDonald jars on ${LINES.length} lines. Scaling, farm-standard alarms, pump sequence, three PI loops, horn.]]></Description>
<Tags>
${TAGS.join('\n')}
</Tags>
<Routines>
${Object.keys(ROUT).map(n => routineXml(n, DESC[n], ROUT[n])).join('\n')}
</Routines>
</Program>
</Programs>
</Controller>
</RSLogix5000Content>
`
fs.writeFileSync('RAS_Hatchery.L5X', xml)
fs.mkdirSync('routines', { recursive: true })
for (const n of Object.keys(ROUT)) fs.writeFileSync(`routines/${n}.st`, ROUT[n] + '\n')

// ---- I/O list --------------------------------------------------------------------------------------------------
const csv = [['Tag', 'Description', 'Type', 'Unit', 'Range low', 'Range high', 'Alarm low', 'Alarm high', 'Priority', 'Module (suggested)', 'Channel', 'Logix tag']]
const pn = { 1: 'critical', 2: 'high', 3: 'medium', 4: 'low' }
for (const a of AI) {
  const [, d, u, lo, hi, al, ah, pr] = a.p
  csv.push([a.ref, (a.line ? `Line ${a.line} ` : '') + d, 'AI 4-20 mA', u, lo, hi, al ?? '', ah ?? '', pn[pr], a.mod, a.ch, `${a.mod}:I.Ch${a.ch}Data`])
}
;[['PumpRun', 'Pump running feedback', 'DI'], ['PumpFault', 'Pump fault', 'DI'], ['SumpLow', 'Sump low level', 'DI']].forEach(([t, d, ty], n) => csv.push([t, d, ty, '', '', '', '', '', '', 'DI01', n, `DI01:I.Data.${n}`]))
;[['PumpCmd', 'Pump start command'], ['Horn', 'Alarm horn']].forEach(([t, d], n) => csv.push([t, d, 'DO', '', '', '', '', '', '', 'DO01', n, `DO01:O.Data.${n}`]))
;[['VFD_Spd_mA', 'Pump drive speed reference'], ['AerValve_mA', 'Aeration valve'], ['Heater_mA', 'Heater'], ['Chiller_mA', 'Chiller']].forEach(([t, d], n) => csv.push([t, d, 'AO 4-20 mA', '%', 0, 100, '', '', '', 'AO01', n, `AO01:O.Ch${n}Data`]))
LINES.forEach((l, i) => csv.push([`JarBus (line ${l})`, `Jar sensor bus, ${JARS_PER_LINE} jars x 4 registers (flow, oxygen out, pressure, temperature, x100)`, 'Bus', '', '', '', '', '', '', 'Modbus RTU interface', `JarBus[${i * REGS_PER_LINE}..${i * REGS_PER_LINE + JARS_PER_LINE * 4 - 1}]`, `JarBus[${i * REGS_PER_LINE}]`]))
fs.writeFileSync('RAS_Hatchery_IO_List.csv', csv.map(r => r.map(c => (/[,"]/.test(String(c)) ? `"${String(c).replace(/"/g, '""')}"` : c)).join(',')).join('\n') + '\n')
console.log('analog inputs', AI.length, '| jar points', NJARS * 4, '| routines', Object.keys(ROUT).length, '| L5X bytes', xml.length)
