// 1. MAP YOUR I/O HERE. Uncomment and adjust the lines for your modules (see RAS_Hatchery_IO_List.csv).
//    Analog input modules are assumed set to 4-20 mA with REAL data in mA (low signal 4, high signal 20, low engineering 4, high engineering 20).
//    Example for the first channels (module AI01 = first 8-channel analog input module):
// PT100.mA := AI01:I.Ch0Data;
// FT100.mA := AI01:I.Ch1Data;
// TT100.mA := AI01:I.Ch2Data;
// AT100.mA := AI01:I.Ch3Data;
// Line[0].FT.mA := AI01:I.Ch4Data;
// Line[0].PT.mA := AI01:I.Ch5Data;
// Line[0].TT.mA := AI01:I.Ch6Data;
// Line[0].DOin.mA := AI01:I.Ch7Data;
// Line[0].DOout.mA := AI02:I.Ch0Data;
// Line[1].FT.mA := AI02:I.Ch1Data;
// Line[1].PT.mA := AI02:I.Ch2Data;
// Line[1].TT.mA := AI02:I.Ch3Data;
// Line[1].DOin.mA := AI02:I.Ch4Data;
// Line[1].DOout.mA := AI02:I.Ch5Data;
// Line[2].FT.mA := AI02:I.Ch6Data;
// Line[2].PT.mA := AI02:I.Ch7Data;
// Line[2].TT.mA := AI03:I.Ch0Data;
// Line[2].DOin.mA := AI03:I.Ch1Data;
// Line[2].DOout.mA := AI03:I.Ch2Data;
// Line[3].FT.mA := AI03:I.Ch3Data;
// Line[3].PT.mA := AI03:I.Ch4Data;
// Line[3].TT.mA := AI03:I.Ch5Data;
// Line[3].DOin.mA := AI03:I.Ch6Data;
// Line[3].DOout.mA := AI03:I.Ch7Data;
// Line[4].FT.mA := AI04:I.Ch0Data;
// Line[4].PT.mA := AI04:I.Ch1Data;
// Line[4].TT.mA := AI04:I.Ch2Data;
// Line[4].DOin.mA := AI04:I.Ch3Data;
// Line[4].DOout.mA := AI04:I.Ch4Data;
// Line[5].FT.mA := AI04:I.Ch5Data;
// Line[5].PT.mA := AI04:I.Ch6Data;
// Line[5].TT.mA := AI04:I.Ch7Data;
// Line[5].DOin.mA := AI05:I.Ch0Data;
// Line[5].DOout.mA := AI05:I.Ch1Data;
// Line[0].ZT.mA := AI05:I.Ch2Data;
// Line[1].ZT.mA := AI05:I.Ch3Data;
// Line[2].ZT.mA := AI05:I.Ch4Data;
// Line[3].ZT.mA := AI05:I.Ch5Data;
// Line[4].ZT.mA := AI05:I.Ch6Data;
// Line[5].ZT.mA := AI05:I.Ch7Data;
// WQ_NH3.mA := AI06:I.Ch0Data;
// WQ_NO2.mA := AI06:I.Ch1Data;
// WQ_NO3.mA := AI06:I.Ch2Data;
// WQ_PH.mA := AI06:I.Ch3Data;
// WQ_ALK.mA := AI06:I.Ch4Data;
// WQ_TURB.mA := AI06:I.Ch5Data;
// WQ_CAH.mA := AI06:I.Ch6Data;
// WQ_HARD.mA := AI06:I.Ch7Data;
// PumpRun := DI01:I.Data.0;  PumpFault := DI01:I.Data.1;  SumpLow := DI01:I.Data.2;
// DO01:O.Data.0 := PumpCmd;  DO01:O.Data.1 := Horn;
// AO01:O.Ch0Data := VFD_Spd_mA;  AO01:O.Ch1Data := AerValve_mA;  AO01:O.Ch2Data := Heater_mA;  AO01:O.Ch3Data := Chiller_mA;
// JarBus[] is filled by the jar sensor bus (RS-485 to Modbus RTU interface module, or a gateway).

// 2. Analog scaling: 4-20 mA to engineering units, with wire-break detection (below 3.8 mA or above 20.5 mA).
IF PT100.mA < 3.8 OR PT100.mA > 20.5 THEN
  PT100.Bad := 1;
ELSE
  PT100.Bad := 0;
  PT100.Value := PT100.EngLo + (PT100.mA - 4.0) / 16.0 * (PT100.EngHi - PT100.EngLo);
END_IF;
IF FT100.mA < 3.8 OR FT100.mA > 20.5 THEN
  FT100.Bad := 1;
ELSE
  FT100.Bad := 0;
  FT100.Value := FT100.EngLo + (FT100.mA - 4.0) / 16.0 * (FT100.EngHi - FT100.EngLo);
END_IF;
IF TT100.mA < 3.8 OR TT100.mA > 20.5 THEN
  TT100.Bad := 1;
ELSE
  TT100.Bad := 0;
  TT100.Value := TT100.EngLo + (TT100.mA - 4.0) / 16.0 * (TT100.EngHi - TT100.EngLo);
END_IF;
IF AT100.mA < 3.8 OR AT100.mA > 20.5 THEN
  AT100.Bad := 1;
ELSE
  AT100.Bad := 0;
  AT100.Value := AT100.EngLo + (AT100.mA - 4.0) / 16.0 * (AT100.EngHi - AT100.EngLo);
END_IF;
IF WQ_NH3.mA < 3.8 OR WQ_NH3.mA > 20.5 THEN
  WQ_NH3.Bad := 1;
ELSE
  WQ_NH3.Bad := 0;
  WQ_NH3.Value := WQ_NH3.EngLo + (WQ_NH3.mA - 4.0) / 16.0 * (WQ_NH3.EngHi - WQ_NH3.EngLo);
END_IF;
IF WQ_NO2.mA < 3.8 OR WQ_NO2.mA > 20.5 THEN
  WQ_NO2.Bad := 1;
ELSE
  WQ_NO2.Bad := 0;
  WQ_NO2.Value := WQ_NO2.EngLo + (WQ_NO2.mA - 4.0) / 16.0 * (WQ_NO2.EngHi - WQ_NO2.EngLo);
END_IF;
IF WQ_NO3.mA < 3.8 OR WQ_NO3.mA > 20.5 THEN
  WQ_NO3.Bad := 1;
ELSE
  WQ_NO3.Bad := 0;
  WQ_NO3.Value := WQ_NO3.EngLo + (WQ_NO3.mA - 4.0) / 16.0 * (WQ_NO3.EngHi - WQ_NO3.EngLo);
END_IF;
IF WQ_PH.mA < 3.8 OR WQ_PH.mA > 20.5 THEN
  WQ_PH.Bad := 1;
ELSE
  WQ_PH.Bad := 0;
  WQ_PH.Value := WQ_PH.EngLo + (WQ_PH.mA - 4.0) / 16.0 * (WQ_PH.EngHi - WQ_PH.EngLo);
END_IF;
IF WQ_ALK.mA < 3.8 OR WQ_ALK.mA > 20.5 THEN
  WQ_ALK.Bad := 1;
ELSE
  WQ_ALK.Bad := 0;
  WQ_ALK.Value := WQ_ALK.EngLo + (WQ_ALK.mA - 4.0) / 16.0 * (WQ_ALK.EngHi - WQ_ALK.EngLo);
END_IF;
IF WQ_TURB.mA < 3.8 OR WQ_TURB.mA > 20.5 THEN
  WQ_TURB.Bad := 1;
ELSE
  WQ_TURB.Bad := 0;
  WQ_TURB.Value := WQ_TURB.EngLo + (WQ_TURB.mA - 4.0) / 16.0 * (WQ_TURB.EngHi - WQ_TURB.EngLo);
END_IF;
IF WQ_CAH.mA < 3.8 OR WQ_CAH.mA > 20.5 THEN
  WQ_CAH.Bad := 1;
ELSE
  WQ_CAH.Bad := 0;
  WQ_CAH.Value := WQ_CAH.EngLo + (WQ_CAH.mA - 4.0) / 16.0 * (WQ_CAH.EngHi - WQ_CAH.EngLo);
END_IF;
IF WQ_HARD.mA < 3.8 OR WQ_HARD.mA > 20.5 THEN
  WQ_HARD.Bad := 1;
ELSE
  WQ_HARD.Bad := 0;
  WQ_HARD.Value := WQ_HARD.EngLo + (WQ_HARD.mA - 4.0) / 16.0 * (WQ_HARD.EngHi - WQ_HARD.EngLo);
END_IF;
FOR i := 0 TO 5 DO
  IF Line[i].FT.mA < 3.8 OR Line[i].FT.mA > 20.5 THEN
    Line[i].FT.Bad := 1;
  ELSE
    Line[i].FT.Bad := 0;
    Line[i].FT.Value := Line[i].FT.EngLo + (Line[i].FT.mA - 4.0) / 16.0 * (Line[i].FT.EngHi - Line[i].FT.EngLo);
  END_IF;
  IF Line[i].PT.mA < 3.8 OR Line[i].PT.mA > 20.5 THEN
    Line[i].PT.Bad := 1;
  ELSE
    Line[i].PT.Bad := 0;
    Line[i].PT.Value := Line[i].PT.EngLo + (Line[i].PT.mA - 4.0) / 16.0 * (Line[i].PT.EngHi - Line[i].PT.EngLo);
  END_IF;
  IF Line[i].TT.mA < 3.8 OR Line[i].TT.mA > 20.5 THEN
    Line[i].TT.Bad := 1;
  ELSE
    Line[i].TT.Bad := 0;
    Line[i].TT.Value := Line[i].TT.EngLo + (Line[i].TT.mA - 4.0) / 16.0 * (Line[i].TT.EngHi - Line[i].TT.EngLo);
  END_IF;
  IF Line[i].DOin.mA < 3.8 OR Line[i].DOin.mA > 20.5 THEN
    Line[i].DOin.Bad := 1;
  ELSE
    Line[i].DOin.Bad := 0;
    Line[i].DOin.Value := Line[i].DOin.EngLo + (Line[i].DOin.mA - 4.0) / 16.0 * (Line[i].DOin.EngHi - Line[i].DOin.EngLo);
  END_IF;
  IF Line[i].DOout.mA < 3.8 OR Line[i].DOout.mA > 20.5 THEN
    Line[i].DOout.Bad := 1;
  ELSE
    Line[i].DOout.Bad := 0;
    Line[i].DOout.Value := Line[i].DOout.EngLo + (Line[i].DOout.mA - 4.0) / 16.0 * (Line[i].DOout.EngHi - Line[i].DOout.EngLo);
  END_IF;
  IF Line[i].ZT.mA < 3.8 OR Line[i].ZT.mA > 20.5 THEN
    Line[i].ZT.Bad := 1;
  ELSE
    Line[i].ZT.Bad := 0;
    Line[i].ZT.Value := Line[i].ZT.EngLo + (Line[i].ZT.mA - 4.0) / 16.0 * (Line[i].ZT.EngHi - Line[i].ZT.EngLo);
  END_IF;
END_FOR;

// 3. Jar sensor bus: 18 jars per line, 4 registers per jar, value x 100, -32768 = sensor fault.
FOR i := 0 TO 5 DO
  FOR j := 0 TO 17 DO
    Base := i * 80 + j * 4;
    k := i * 18 + j;
    Raw := JarBus[Base + 0];
    IF Raw = -32768 THEN Jar[k].Flow.Bad := 1; ELSE Jar[k].Flow.Bad := 0; Jar[k].Flow.Value := Raw / 100.0; END_IF;
    Raw := JarBus[Base + 1];
    IF Raw = -32768 THEN Jar[k].Oxy.Bad := 1; ELSE Jar[k].Oxy.Bad := 0; Jar[k].Oxy.Value := Raw / 100.0; END_IF;
    Raw := JarBus[Base + 2];
    IF Raw = -32768 THEN Jar[k].Press.Bad := 1; ELSE Jar[k].Press.Bad := 0; Jar[k].Press.Value := Raw / 100.0; END_IF;
    Raw := JarBus[Base + 3];
    IF Raw = -32768 THEN Jar[k].Temp.Bad := 1; ELSE Jar[k].Temp.Bad := 0; Jar[k].Temp.Value := Raw / 100.0; END_IF;
  END_FOR;
END_FOR;
