// Three PI loops, executed once per second (every 10 scans of a 100 ms task).
//   PID_F pump speed -> supply pressure (bar)      PID_D aeration valve -> sump oxygen (mg/L)      PID_T heater / chiller -> water temperature (C)
// AUTO = 1, MAN = 0. Switching is bumpless. Interlocks override the loop output.
PidCtr := PidCtr + 1;
IF PidCtr >= 10 THEN
  PidCtr := 0;
  PID_F.PV := PT100.Value;
  IF PID_F.Mode = 1 THEN
    IF PID_F.ModePrev = 0 THEN PID_F.ErrPrev := PID_F.SP - PID_F.PV; END_IF;
    PidErr := PID_F.SP - PID_F.PV;
    IF PID_F.Ti > 0.0 AND PT100.Bad = 0 THEN
      PID_F.Out := PID_F.Out + PID_F.Kp * (PidErr - PID_F.ErrPrev) + PID_F.Kp * 1.0 / PID_F.Ti * PidErr;
    END_IF;
    PID_F.ErrPrev := PidErr;
  ELSE
    IF PID_F.ModePrev = 1 THEN PID_F.OutMan := PID_F.Out; END_IF;
    PID_F.Out := PID_F.OutMan;
    PID_F.ErrPrev := PID_F.SP - PID_F.PV;
  END_IF;
  PID_F.ModePrev := PID_F.Mode;
  IF PID_F.Out > PID_F.OutMax THEN PID_F.Out := PID_F.OutMax; END_IF;
  IF PID_F.Out < PID_F.OutMin THEN PID_F.Out := PID_F.OutMin; END_IF;
  IF PID_F.Mode = 1 AND PT100.Bad = 0 AND ABS(PID_F.SP - PID_F.PV) > PID_F.DevBand THEN PID_F.DevAlarm := 1; ELSE PID_F.DevAlarm := 0; END_IF;
  PID_D.PV := AT100.Value;
  IF PID_D.Mode = 1 THEN
    IF PID_D.ModePrev = 0 THEN PID_D.ErrPrev := PID_D.SP - PID_D.PV; END_IF;
    PidErr := PID_D.SP - PID_D.PV;
    IF PID_D.Ti > 0.0 AND AT100.Bad = 0 THEN
      PID_D.Out := PID_D.Out + PID_D.Kp * (PidErr - PID_D.ErrPrev) + PID_D.Kp * 1.0 / PID_D.Ti * PidErr;
    END_IF;
    PID_D.ErrPrev := PidErr;
  ELSE
    IF PID_D.ModePrev = 1 THEN PID_D.OutMan := PID_D.Out; END_IF;
    PID_D.Out := PID_D.OutMan;
    PID_D.ErrPrev := PID_D.SP - PID_D.PV;
  END_IF;
  PID_D.ModePrev := PID_D.Mode;
  IF PID_D.Out > PID_D.OutMax THEN PID_D.Out := PID_D.OutMax; END_IF;
  IF PID_D.Out < PID_D.OutMin THEN PID_D.Out := PID_D.OutMin; END_IF;
  IF PID_D.Mode = 1 AND AT100.Bad = 0 AND ABS(PID_D.SP - PID_D.PV) > PID_D.DevBand THEN PID_D.DevAlarm := 1; ELSE PID_D.DevAlarm := 0; END_IF;
  PID_T.PV := TT100.Value;
  IF PID_T.Mode = 1 THEN
    IF PID_T.ModePrev = 0 THEN PID_T.ErrPrev := PID_T.SP - PID_T.PV; END_IF;
    PidErr := PID_T.SP - PID_T.PV;
    IF PID_T.Ti > 0.0 AND TT100.Bad = 0 THEN
      PID_T.Out := PID_T.Out + PID_T.Kp * (PidErr - PID_T.ErrPrev) + PID_T.Kp * 1.0 / PID_T.Ti * PidErr;
    END_IF;
    PID_T.ErrPrev := PidErr;
  ELSE
    IF PID_T.ModePrev = 1 THEN PID_T.OutMan := PID_T.Out; END_IF;
    PID_T.Out := PID_T.OutMan;
    PID_T.ErrPrev := PID_T.SP - PID_T.PV;
  END_IF;
  PID_T.ModePrev := PID_T.Mode;
  IF PID_T.Out > PID_T.OutMax THEN PID_T.Out := PID_T.OutMax; END_IF;
  IF PID_T.Out < PID_T.OutMin THEN PID_T.Out := PID_T.OutMin; END_IF;
  IF PID_T.Mode = 1 AND TT100.Bad = 0 AND ABS(PID_T.SP - PID_T.PV) > PID_T.DevBand THEN PID_T.DevAlarm := 1; ELSE PID_T.DevAlarm := 0; END_IF;
END_IF;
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
END_IF;
