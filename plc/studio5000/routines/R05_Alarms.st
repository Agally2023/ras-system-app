// Evaluates every analog point against its limits (with a 5 s delay), counts active and unacknowledged alarms by priority, drives the horn.
AlmCnt[1] := 0; AlmCnt[2] := 0; AlmCnt[3] := 0; AlmCnt[4] := 0;
AlmUnack := 0;
PT100.Low := 0;
PT100.High := 0;
IF PT100.Bad = 0 THEN
  IF PT100.UseLo = 1 AND PT100.Value < PT100.LoLim THEN PT100.Low := 1; END_IF;
  IF PT100.UseHi = 1 AND PT100.Value > PT100.HiLim + PT100.Tol THEN PT100.High := 1; END_IF;
END_IF;
IF PT100.Low = 1 OR PT100.High = 1 OR PT100.Bad = 1 THEN
  IF PT100.Cnt < DelayScans THEN PT100.Cnt := PT100.Cnt + 1; END_IF;
ELSE
  PT100.Cnt := 0;
END_IF;
IF PT100.Cnt >= DelayScans THEN PT100.Alarm := 1; ELSE PT100.Alarm := 0; END_IF;
IF PT100.Alarm = 1 AND PT100.Prev = 0 THEN PT100.Acked := 0; END_IF;
IF AckAll AND PT100.Alarm = 1 THEN PT100.Acked := 1; END_IF;
PT100.Prev := PT100.Alarm;
IF PT100.Alarm = 1 THEN
  AlmCnt[PT100.Prio] := AlmCnt[PT100.Prio] + 1;
  IF PT100.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
FT100.Low := 0;
FT100.High := 0;
IF FT100.Bad = 0 THEN
  IF FT100.UseLo = 1 AND FT100.Value < FT100.LoLim THEN FT100.Low := 1; END_IF;
  IF FT100.UseHi = 1 AND FT100.Value > FT100.HiLim + FT100.Tol THEN FT100.High := 1; END_IF;
END_IF;
IF FT100.Low = 1 OR FT100.High = 1 OR FT100.Bad = 1 THEN
  IF FT100.Cnt < DelayScans THEN FT100.Cnt := FT100.Cnt + 1; END_IF;
ELSE
  FT100.Cnt := 0;
END_IF;
IF FT100.Cnt >= DelayScans THEN FT100.Alarm := 1; ELSE FT100.Alarm := 0; END_IF;
IF FT100.Alarm = 1 AND FT100.Prev = 0 THEN FT100.Acked := 0; END_IF;
IF AckAll AND FT100.Alarm = 1 THEN FT100.Acked := 1; END_IF;
FT100.Prev := FT100.Alarm;
IF FT100.Alarm = 1 THEN
  AlmCnt[FT100.Prio] := AlmCnt[FT100.Prio] + 1;
  IF FT100.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
TT100.Low := 0;
TT100.High := 0;
IF TT100.Bad = 0 THEN
  IF TT100.UseLo = 1 AND TT100.Value < TT100.LoLim THEN TT100.Low := 1; END_IF;
  IF TT100.UseHi = 1 AND TT100.Value > TT100.HiLim + TT100.Tol THEN TT100.High := 1; END_IF;
END_IF;
IF TT100.Low = 1 OR TT100.High = 1 OR TT100.Bad = 1 THEN
  IF TT100.Cnt < DelayScans THEN TT100.Cnt := TT100.Cnt + 1; END_IF;
ELSE
  TT100.Cnt := 0;
END_IF;
IF TT100.Cnt >= DelayScans THEN TT100.Alarm := 1; ELSE TT100.Alarm := 0; END_IF;
IF TT100.Alarm = 1 AND TT100.Prev = 0 THEN TT100.Acked := 0; END_IF;
IF AckAll AND TT100.Alarm = 1 THEN TT100.Acked := 1; END_IF;
TT100.Prev := TT100.Alarm;
IF TT100.Alarm = 1 THEN
  AlmCnt[TT100.Prio] := AlmCnt[TT100.Prio] + 1;
  IF TT100.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
AT100.Low := 0;
AT100.High := 0;
IF AT100.Bad = 0 THEN
  IF AT100.UseLo = 1 AND AT100.Value < AT100.LoLim THEN AT100.Low := 1; END_IF;
  IF AT100.UseHi = 1 AND AT100.Value > AT100.HiLim + AT100.Tol THEN AT100.High := 1; END_IF;
END_IF;
IF AT100.Low = 1 OR AT100.High = 1 OR AT100.Bad = 1 THEN
  IF AT100.Cnt < DelayScans THEN AT100.Cnt := AT100.Cnt + 1; END_IF;
ELSE
  AT100.Cnt := 0;
END_IF;
IF AT100.Cnt >= DelayScans THEN AT100.Alarm := 1; ELSE AT100.Alarm := 0; END_IF;
IF AT100.Alarm = 1 AND AT100.Prev = 0 THEN AT100.Acked := 0; END_IF;
IF AckAll AND AT100.Alarm = 1 THEN AT100.Acked := 1; END_IF;
AT100.Prev := AT100.Alarm;
IF AT100.Alarm = 1 THEN
  AlmCnt[AT100.Prio] := AlmCnt[AT100.Prio] + 1;
  IF AT100.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_NH3.Low := 0;
WQ_NH3.High := 0;
IF WQ_NH3.Bad = 0 THEN
  IF WQ_NH3.UseLo = 1 AND WQ_NH3.Value < WQ_NH3.LoLim THEN WQ_NH3.Low := 1; END_IF;
  IF WQ_NH3.UseHi = 1 AND WQ_NH3.Value > WQ_NH3.HiLim + WQ_NH3.Tol THEN WQ_NH3.High := 1; END_IF;
END_IF;
IF WQ_NH3.Low = 1 OR WQ_NH3.High = 1 OR WQ_NH3.Bad = 1 THEN
  IF WQ_NH3.Cnt < DelayScans THEN WQ_NH3.Cnt := WQ_NH3.Cnt + 1; END_IF;
ELSE
  WQ_NH3.Cnt := 0;
END_IF;
IF WQ_NH3.Cnt >= DelayScans THEN WQ_NH3.Alarm := 1; ELSE WQ_NH3.Alarm := 0; END_IF;
IF WQ_NH3.Alarm = 1 AND WQ_NH3.Prev = 0 THEN WQ_NH3.Acked := 0; END_IF;
IF AckAll AND WQ_NH3.Alarm = 1 THEN WQ_NH3.Acked := 1; END_IF;
WQ_NH3.Prev := WQ_NH3.Alarm;
IF WQ_NH3.Alarm = 1 THEN
  AlmCnt[WQ_NH3.Prio] := AlmCnt[WQ_NH3.Prio] + 1;
  IF WQ_NH3.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_NO2.Low := 0;
WQ_NO2.High := 0;
IF WQ_NO2.Bad = 0 THEN
  IF WQ_NO2.UseLo = 1 AND WQ_NO2.Value < WQ_NO2.LoLim THEN WQ_NO2.Low := 1; END_IF;
  IF WQ_NO2.UseHi = 1 AND WQ_NO2.Value > WQ_NO2.HiLim + WQ_NO2.Tol THEN WQ_NO2.High := 1; END_IF;
END_IF;
IF WQ_NO2.Low = 1 OR WQ_NO2.High = 1 OR WQ_NO2.Bad = 1 THEN
  IF WQ_NO2.Cnt < DelayScans THEN WQ_NO2.Cnt := WQ_NO2.Cnt + 1; END_IF;
ELSE
  WQ_NO2.Cnt := 0;
END_IF;
IF WQ_NO2.Cnt >= DelayScans THEN WQ_NO2.Alarm := 1; ELSE WQ_NO2.Alarm := 0; END_IF;
IF WQ_NO2.Alarm = 1 AND WQ_NO2.Prev = 0 THEN WQ_NO2.Acked := 0; END_IF;
IF AckAll AND WQ_NO2.Alarm = 1 THEN WQ_NO2.Acked := 1; END_IF;
WQ_NO2.Prev := WQ_NO2.Alarm;
IF WQ_NO2.Alarm = 1 THEN
  AlmCnt[WQ_NO2.Prio] := AlmCnt[WQ_NO2.Prio] + 1;
  IF WQ_NO2.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_NO3.Low := 0;
WQ_NO3.High := 0;
IF WQ_NO3.Bad = 0 THEN
  IF WQ_NO3.UseLo = 1 AND WQ_NO3.Value < WQ_NO3.LoLim THEN WQ_NO3.Low := 1; END_IF;
  IF WQ_NO3.UseHi = 1 AND WQ_NO3.Value > WQ_NO3.HiLim + WQ_NO3.Tol THEN WQ_NO3.High := 1; END_IF;
END_IF;
IF WQ_NO3.Low = 1 OR WQ_NO3.High = 1 OR WQ_NO3.Bad = 1 THEN
  IF WQ_NO3.Cnt < DelayScans THEN WQ_NO3.Cnt := WQ_NO3.Cnt + 1; END_IF;
ELSE
  WQ_NO3.Cnt := 0;
END_IF;
IF WQ_NO3.Cnt >= DelayScans THEN WQ_NO3.Alarm := 1; ELSE WQ_NO3.Alarm := 0; END_IF;
IF WQ_NO3.Alarm = 1 AND WQ_NO3.Prev = 0 THEN WQ_NO3.Acked := 0; END_IF;
IF AckAll AND WQ_NO3.Alarm = 1 THEN WQ_NO3.Acked := 1; END_IF;
WQ_NO3.Prev := WQ_NO3.Alarm;
IF WQ_NO3.Alarm = 1 THEN
  AlmCnt[WQ_NO3.Prio] := AlmCnt[WQ_NO3.Prio] + 1;
  IF WQ_NO3.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_PH.Low := 0;
WQ_PH.High := 0;
IF WQ_PH.Bad = 0 THEN
  IF WQ_PH.UseLo = 1 AND WQ_PH.Value < WQ_PH.LoLim THEN WQ_PH.Low := 1; END_IF;
  IF WQ_PH.UseHi = 1 AND WQ_PH.Value > WQ_PH.HiLim + WQ_PH.Tol THEN WQ_PH.High := 1; END_IF;
END_IF;
IF WQ_PH.Low = 1 OR WQ_PH.High = 1 OR WQ_PH.Bad = 1 THEN
  IF WQ_PH.Cnt < DelayScans THEN WQ_PH.Cnt := WQ_PH.Cnt + 1; END_IF;
ELSE
  WQ_PH.Cnt := 0;
END_IF;
IF WQ_PH.Cnt >= DelayScans THEN WQ_PH.Alarm := 1; ELSE WQ_PH.Alarm := 0; END_IF;
IF WQ_PH.Alarm = 1 AND WQ_PH.Prev = 0 THEN WQ_PH.Acked := 0; END_IF;
IF AckAll AND WQ_PH.Alarm = 1 THEN WQ_PH.Acked := 1; END_IF;
WQ_PH.Prev := WQ_PH.Alarm;
IF WQ_PH.Alarm = 1 THEN
  AlmCnt[WQ_PH.Prio] := AlmCnt[WQ_PH.Prio] + 1;
  IF WQ_PH.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_ALK.Low := 0;
WQ_ALK.High := 0;
IF WQ_ALK.Bad = 0 THEN
  IF WQ_ALK.UseLo = 1 AND WQ_ALK.Value < WQ_ALK.LoLim THEN WQ_ALK.Low := 1; END_IF;
  IF WQ_ALK.UseHi = 1 AND WQ_ALK.Value > WQ_ALK.HiLim + WQ_ALK.Tol THEN WQ_ALK.High := 1; END_IF;
END_IF;
IF WQ_ALK.Low = 1 OR WQ_ALK.High = 1 OR WQ_ALK.Bad = 1 THEN
  IF WQ_ALK.Cnt < DelayScans THEN WQ_ALK.Cnt := WQ_ALK.Cnt + 1; END_IF;
ELSE
  WQ_ALK.Cnt := 0;
END_IF;
IF WQ_ALK.Cnt >= DelayScans THEN WQ_ALK.Alarm := 1; ELSE WQ_ALK.Alarm := 0; END_IF;
IF WQ_ALK.Alarm = 1 AND WQ_ALK.Prev = 0 THEN WQ_ALK.Acked := 0; END_IF;
IF AckAll AND WQ_ALK.Alarm = 1 THEN WQ_ALK.Acked := 1; END_IF;
WQ_ALK.Prev := WQ_ALK.Alarm;
IF WQ_ALK.Alarm = 1 THEN
  AlmCnt[WQ_ALK.Prio] := AlmCnt[WQ_ALK.Prio] + 1;
  IF WQ_ALK.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_TURB.Low := 0;
WQ_TURB.High := 0;
IF WQ_TURB.Bad = 0 THEN
  IF WQ_TURB.UseLo = 1 AND WQ_TURB.Value < WQ_TURB.LoLim THEN WQ_TURB.Low := 1; END_IF;
  IF WQ_TURB.UseHi = 1 AND WQ_TURB.Value > WQ_TURB.HiLim + WQ_TURB.Tol THEN WQ_TURB.High := 1; END_IF;
END_IF;
IF WQ_TURB.Low = 1 OR WQ_TURB.High = 1 OR WQ_TURB.Bad = 1 THEN
  IF WQ_TURB.Cnt < DelayScans THEN WQ_TURB.Cnt := WQ_TURB.Cnt + 1; END_IF;
ELSE
  WQ_TURB.Cnt := 0;
END_IF;
IF WQ_TURB.Cnt >= DelayScans THEN WQ_TURB.Alarm := 1; ELSE WQ_TURB.Alarm := 0; END_IF;
IF WQ_TURB.Alarm = 1 AND WQ_TURB.Prev = 0 THEN WQ_TURB.Acked := 0; END_IF;
IF AckAll AND WQ_TURB.Alarm = 1 THEN WQ_TURB.Acked := 1; END_IF;
WQ_TURB.Prev := WQ_TURB.Alarm;
IF WQ_TURB.Alarm = 1 THEN
  AlmCnt[WQ_TURB.Prio] := AlmCnt[WQ_TURB.Prio] + 1;
  IF WQ_TURB.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_CAH.Low := 0;
WQ_CAH.High := 0;
IF WQ_CAH.Bad = 0 THEN
  IF WQ_CAH.UseLo = 1 AND WQ_CAH.Value < WQ_CAH.LoLim THEN WQ_CAH.Low := 1; END_IF;
  IF WQ_CAH.UseHi = 1 AND WQ_CAH.Value > WQ_CAH.HiLim + WQ_CAH.Tol THEN WQ_CAH.High := 1; END_IF;
END_IF;
IF WQ_CAH.Low = 1 OR WQ_CAH.High = 1 OR WQ_CAH.Bad = 1 THEN
  IF WQ_CAH.Cnt < DelayScans THEN WQ_CAH.Cnt := WQ_CAH.Cnt + 1; END_IF;
ELSE
  WQ_CAH.Cnt := 0;
END_IF;
IF WQ_CAH.Cnt >= DelayScans THEN WQ_CAH.Alarm := 1; ELSE WQ_CAH.Alarm := 0; END_IF;
IF WQ_CAH.Alarm = 1 AND WQ_CAH.Prev = 0 THEN WQ_CAH.Acked := 0; END_IF;
IF AckAll AND WQ_CAH.Alarm = 1 THEN WQ_CAH.Acked := 1; END_IF;
WQ_CAH.Prev := WQ_CAH.Alarm;
IF WQ_CAH.Alarm = 1 THEN
  AlmCnt[WQ_CAH.Prio] := AlmCnt[WQ_CAH.Prio] + 1;
  IF WQ_CAH.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
WQ_HARD.Low := 0;
WQ_HARD.High := 0;
IF WQ_HARD.Bad = 0 THEN
  IF WQ_HARD.UseLo = 1 AND WQ_HARD.Value < WQ_HARD.LoLim THEN WQ_HARD.Low := 1; END_IF;
  IF WQ_HARD.UseHi = 1 AND WQ_HARD.Value > WQ_HARD.HiLim + WQ_HARD.Tol THEN WQ_HARD.High := 1; END_IF;
END_IF;
IF WQ_HARD.Low = 1 OR WQ_HARD.High = 1 OR WQ_HARD.Bad = 1 THEN
  IF WQ_HARD.Cnt < DelayScans THEN WQ_HARD.Cnt := WQ_HARD.Cnt + 1; END_IF;
ELSE
  WQ_HARD.Cnt := 0;
END_IF;
IF WQ_HARD.Cnt >= DelayScans THEN WQ_HARD.Alarm := 1; ELSE WQ_HARD.Alarm := 0; END_IF;
IF WQ_HARD.Alarm = 1 AND WQ_HARD.Prev = 0 THEN WQ_HARD.Acked := 0; END_IF;
IF AckAll AND WQ_HARD.Alarm = 1 THEN WQ_HARD.Acked := 1; END_IF;
WQ_HARD.Prev := WQ_HARD.Alarm;
IF WQ_HARD.Alarm = 1 THEN
  AlmCnt[WQ_HARD.Prio] := AlmCnt[WQ_HARD.Prio] + 1;
  IF WQ_HARD.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
END_IF;
FOR i := 0 TO 5 DO
  Line[i].FT.Low := 0;
  Line[i].FT.High := 0;
  IF Line[i].FT.Bad = 0 THEN
    IF Line[i].FT.UseLo = 1 AND Line[i].FT.Value < Line[i].FT.LoLim THEN Line[i].FT.Low := 1; END_IF;
    IF Line[i].FT.UseHi = 1 AND Line[i].FT.Value > Line[i].FT.HiLim + Line[i].FT.Tol THEN Line[i].FT.High := 1; END_IF;
  END_IF;
  IF Line[i].FT.Low = 1 OR Line[i].FT.High = 1 OR Line[i].FT.Bad = 1 THEN
    IF Line[i].FT.Cnt < DelayScans THEN Line[i].FT.Cnt := Line[i].FT.Cnt + 1; END_IF;
  ELSE
    Line[i].FT.Cnt := 0;
  END_IF;
  IF Line[i].FT.Cnt >= DelayScans THEN Line[i].FT.Alarm := 1; ELSE Line[i].FT.Alarm := 0; END_IF;
  IF Line[i].FT.Alarm = 1 AND Line[i].FT.Prev = 0 THEN Line[i].FT.Acked := 0; END_IF;
  IF AckAll AND Line[i].FT.Alarm = 1 THEN Line[i].FT.Acked := 1; END_IF;
  Line[i].FT.Prev := Line[i].FT.Alarm;
  IF Line[i].FT.Alarm = 1 THEN
    AlmCnt[Line[i].FT.Prio] := AlmCnt[Line[i].FT.Prio] + 1;
    IF Line[i].FT.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Line[i].PT.Low := 0;
  Line[i].PT.High := 0;
  IF Line[i].PT.Bad = 0 THEN
    IF Line[i].PT.UseLo = 1 AND Line[i].PT.Value < Line[i].PT.LoLim THEN Line[i].PT.Low := 1; END_IF;
    IF Line[i].PT.UseHi = 1 AND Line[i].PT.Value > Line[i].PT.HiLim + Line[i].PT.Tol THEN Line[i].PT.High := 1; END_IF;
  END_IF;
  IF Line[i].PT.Low = 1 OR Line[i].PT.High = 1 OR Line[i].PT.Bad = 1 THEN
    IF Line[i].PT.Cnt < DelayScans THEN Line[i].PT.Cnt := Line[i].PT.Cnt + 1; END_IF;
  ELSE
    Line[i].PT.Cnt := 0;
  END_IF;
  IF Line[i].PT.Cnt >= DelayScans THEN Line[i].PT.Alarm := 1; ELSE Line[i].PT.Alarm := 0; END_IF;
  IF Line[i].PT.Alarm = 1 AND Line[i].PT.Prev = 0 THEN Line[i].PT.Acked := 0; END_IF;
  IF AckAll AND Line[i].PT.Alarm = 1 THEN Line[i].PT.Acked := 1; END_IF;
  Line[i].PT.Prev := Line[i].PT.Alarm;
  IF Line[i].PT.Alarm = 1 THEN
    AlmCnt[Line[i].PT.Prio] := AlmCnt[Line[i].PT.Prio] + 1;
    IF Line[i].PT.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Line[i].TT.Low := 0;
  Line[i].TT.High := 0;
  IF Line[i].TT.Bad = 0 THEN
    IF Line[i].TT.UseLo = 1 AND Line[i].TT.Value < Line[i].TT.LoLim THEN Line[i].TT.Low := 1; END_IF;
    IF Line[i].TT.UseHi = 1 AND Line[i].TT.Value > Line[i].TT.HiLim + Line[i].TT.Tol THEN Line[i].TT.High := 1; END_IF;
  END_IF;
  IF Line[i].TT.Low = 1 OR Line[i].TT.High = 1 OR Line[i].TT.Bad = 1 THEN
    IF Line[i].TT.Cnt < DelayScans THEN Line[i].TT.Cnt := Line[i].TT.Cnt + 1; END_IF;
  ELSE
    Line[i].TT.Cnt := 0;
  END_IF;
  IF Line[i].TT.Cnt >= DelayScans THEN Line[i].TT.Alarm := 1; ELSE Line[i].TT.Alarm := 0; END_IF;
  IF Line[i].TT.Alarm = 1 AND Line[i].TT.Prev = 0 THEN Line[i].TT.Acked := 0; END_IF;
  IF AckAll AND Line[i].TT.Alarm = 1 THEN Line[i].TT.Acked := 1; END_IF;
  Line[i].TT.Prev := Line[i].TT.Alarm;
  IF Line[i].TT.Alarm = 1 THEN
    AlmCnt[Line[i].TT.Prio] := AlmCnt[Line[i].TT.Prio] + 1;
    IF Line[i].TT.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Line[i].DOin.Low := 0;
  Line[i].DOin.High := 0;
  IF Line[i].DOin.Bad = 0 THEN
    IF Line[i].DOin.UseLo = 1 AND Line[i].DOin.Value < Line[i].DOin.LoLim THEN Line[i].DOin.Low := 1; END_IF;
    IF Line[i].DOin.UseHi = 1 AND Line[i].DOin.Value > Line[i].DOin.HiLim + Line[i].DOin.Tol THEN Line[i].DOin.High := 1; END_IF;
  END_IF;
  IF Line[i].DOin.Low = 1 OR Line[i].DOin.High = 1 OR Line[i].DOin.Bad = 1 THEN
    IF Line[i].DOin.Cnt < DelayScans THEN Line[i].DOin.Cnt := Line[i].DOin.Cnt + 1; END_IF;
  ELSE
    Line[i].DOin.Cnt := 0;
  END_IF;
  IF Line[i].DOin.Cnt >= DelayScans THEN Line[i].DOin.Alarm := 1; ELSE Line[i].DOin.Alarm := 0; END_IF;
  IF Line[i].DOin.Alarm = 1 AND Line[i].DOin.Prev = 0 THEN Line[i].DOin.Acked := 0; END_IF;
  IF AckAll AND Line[i].DOin.Alarm = 1 THEN Line[i].DOin.Acked := 1; END_IF;
  Line[i].DOin.Prev := Line[i].DOin.Alarm;
  IF Line[i].DOin.Alarm = 1 THEN
    AlmCnt[Line[i].DOin.Prio] := AlmCnt[Line[i].DOin.Prio] + 1;
    IF Line[i].DOin.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Line[i].DOout.Low := 0;
  Line[i].DOout.High := 0;
  IF Line[i].DOout.Bad = 0 THEN
    IF Line[i].DOout.UseLo = 1 AND Line[i].DOout.Value < Line[i].DOout.LoLim THEN Line[i].DOout.Low := 1; END_IF;
    IF Line[i].DOout.UseHi = 1 AND Line[i].DOout.Value > Line[i].DOout.HiLim + Line[i].DOout.Tol THEN Line[i].DOout.High := 1; END_IF;
  END_IF;
  IF Line[i].DOout.Low = 1 OR Line[i].DOout.High = 1 OR Line[i].DOout.Bad = 1 THEN
    IF Line[i].DOout.Cnt < DelayScans THEN Line[i].DOout.Cnt := Line[i].DOout.Cnt + 1; END_IF;
  ELSE
    Line[i].DOout.Cnt := 0;
  END_IF;
  IF Line[i].DOout.Cnt >= DelayScans THEN Line[i].DOout.Alarm := 1; ELSE Line[i].DOout.Alarm := 0; END_IF;
  IF Line[i].DOout.Alarm = 1 AND Line[i].DOout.Prev = 0 THEN Line[i].DOout.Acked := 0; END_IF;
  IF AckAll AND Line[i].DOout.Alarm = 1 THEN Line[i].DOout.Acked := 1; END_IF;
  Line[i].DOout.Prev := Line[i].DOout.Alarm;
  IF Line[i].DOout.Alarm = 1 THEN
    AlmCnt[Line[i].DOout.Prio] := AlmCnt[Line[i].DOout.Prio] + 1;
    IF Line[i].DOout.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Line[i].ZT.Low := 0;
  Line[i].ZT.High := 0;
  IF Line[i].ZT.Bad = 0 THEN
    IF Line[i].ZT.UseLo = 1 AND Line[i].ZT.Value < Line[i].ZT.LoLim THEN Line[i].ZT.Low := 1; END_IF;
    IF Line[i].ZT.UseHi = 1 AND Line[i].ZT.Value > Line[i].ZT.HiLim + Line[i].ZT.Tol THEN Line[i].ZT.High := 1; END_IF;
  END_IF;
  IF Line[i].ZT.Low = 1 OR Line[i].ZT.High = 1 OR Line[i].ZT.Bad = 1 THEN
    IF Line[i].ZT.Cnt < DelayScans THEN Line[i].ZT.Cnt := Line[i].ZT.Cnt + 1; END_IF;
  ELSE
    Line[i].ZT.Cnt := 0;
  END_IF;
  IF Line[i].ZT.Cnt >= DelayScans THEN Line[i].ZT.Alarm := 1; ELSE Line[i].ZT.Alarm := 0; END_IF;
  IF Line[i].ZT.Alarm = 1 AND Line[i].ZT.Prev = 0 THEN Line[i].ZT.Acked := 0; END_IF;
  IF AckAll AND Line[i].ZT.Alarm = 1 THEN Line[i].ZT.Acked := 1; END_IF;
  Line[i].ZT.Prev := Line[i].ZT.Alarm;
  IF Line[i].ZT.Alarm = 1 THEN
    AlmCnt[Line[i].ZT.Prio] := AlmCnt[Line[i].ZT.Prio] + 1;
    IF Line[i].ZT.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
END_FOR;
FOR i := 0 TO 107 DO
  Jar[i].Flow.Low := 0;
  Jar[i].Flow.High := 0;
  IF Jar[i].Flow.Bad = 0 THEN
    IF Jar[i].Flow.UseLo = 1 AND Jar[i].Flow.Value < Jar[i].Flow.LoLim THEN Jar[i].Flow.Low := 1; END_IF;
    IF Jar[i].Flow.UseHi = 1 AND Jar[i].Flow.Value > Jar[i].Flow.HiLim + Jar[i].Flow.Tol THEN Jar[i].Flow.High := 1; END_IF;
  END_IF;
  IF Jar[i].Flow.Low = 1 OR Jar[i].Flow.High = 1 OR Jar[i].Flow.Bad = 1 THEN
    IF Jar[i].Flow.Cnt < DelayScans THEN Jar[i].Flow.Cnt := Jar[i].Flow.Cnt + 1; END_IF;
  ELSE
    Jar[i].Flow.Cnt := 0;
  END_IF;
  IF Jar[i].Flow.Cnt >= DelayScans THEN Jar[i].Flow.Alarm := 1; ELSE Jar[i].Flow.Alarm := 0; END_IF;
  IF Jar[i].Flow.Alarm = 1 AND Jar[i].Flow.Prev = 0 THEN Jar[i].Flow.Acked := 0; END_IF;
  IF AckAll AND Jar[i].Flow.Alarm = 1 THEN Jar[i].Flow.Acked := 1; END_IF;
  Jar[i].Flow.Prev := Jar[i].Flow.Alarm;
  IF Jar[i].Flow.Alarm = 1 THEN
    AlmCnt[Jar[i].Flow.Prio] := AlmCnt[Jar[i].Flow.Prio] + 1;
    IF Jar[i].Flow.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Jar[i].Oxy.Low := 0;
  Jar[i].Oxy.High := 0;
  IF Jar[i].Oxy.Bad = 0 THEN
    IF Jar[i].Oxy.UseLo = 1 AND Jar[i].Oxy.Value < Jar[i].Oxy.LoLim THEN Jar[i].Oxy.Low := 1; END_IF;
    IF Jar[i].Oxy.UseHi = 1 AND Jar[i].Oxy.Value > Jar[i].Oxy.HiLim + Jar[i].Oxy.Tol THEN Jar[i].Oxy.High := 1; END_IF;
  END_IF;
  IF Jar[i].Oxy.Low = 1 OR Jar[i].Oxy.High = 1 OR Jar[i].Oxy.Bad = 1 THEN
    IF Jar[i].Oxy.Cnt < DelayScans THEN Jar[i].Oxy.Cnt := Jar[i].Oxy.Cnt + 1; END_IF;
  ELSE
    Jar[i].Oxy.Cnt := 0;
  END_IF;
  IF Jar[i].Oxy.Cnt >= DelayScans THEN Jar[i].Oxy.Alarm := 1; ELSE Jar[i].Oxy.Alarm := 0; END_IF;
  IF Jar[i].Oxy.Alarm = 1 AND Jar[i].Oxy.Prev = 0 THEN Jar[i].Oxy.Acked := 0; END_IF;
  IF AckAll AND Jar[i].Oxy.Alarm = 1 THEN Jar[i].Oxy.Acked := 1; END_IF;
  Jar[i].Oxy.Prev := Jar[i].Oxy.Alarm;
  IF Jar[i].Oxy.Alarm = 1 THEN
    AlmCnt[Jar[i].Oxy.Prio] := AlmCnt[Jar[i].Oxy.Prio] + 1;
    IF Jar[i].Oxy.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Jar[i].Press.Low := 0;
  Jar[i].Press.High := 0;
  IF Jar[i].Press.Bad = 0 THEN
    IF Jar[i].Press.UseLo = 1 AND Jar[i].Press.Value < Jar[i].Press.LoLim THEN Jar[i].Press.Low := 1; END_IF;
    IF Jar[i].Press.UseHi = 1 AND Jar[i].Press.Value > Jar[i].Press.HiLim + Jar[i].Press.Tol THEN Jar[i].Press.High := 1; END_IF;
  END_IF;
  IF Jar[i].Press.Low = 1 OR Jar[i].Press.High = 1 OR Jar[i].Press.Bad = 1 THEN
    IF Jar[i].Press.Cnt < DelayScans THEN Jar[i].Press.Cnt := Jar[i].Press.Cnt + 1; END_IF;
  ELSE
    Jar[i].Press.Cnt := 0;
  END_IF;
  IF Jar[i].Press.Cnt >= DelayScans THEN Jar[i].Press.Alarm := 1; ELSE Jar[i].Press.Alarm := 0; END_IF;
  IF Jar[i].Press.Alarm = 1 AND Jar[i].Press.Prev = 0 THEN Jar[i].Press.Acked := 0; END_IF;
  IF AckAll AND Jar[i].Press.Alarm = 1 THEN Jar[i].Press.Acked := 1; END_IF;
  Jar[i].Press.Prev := Jar[i].Press.Alarm;
  IF Jar[i].Press.Alarm = 1 THEN
    AlmCnt[Jar[i].Press.Prio] := AlmCnt[Jar[i].Press.Prio] + 1;
    IF Jar[i].Press.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
  Jar[i].Temp.Low := 0;
  Jar[i].Temp.High := 0;
  IF Jar[i].Temp.Bad = 0 THEN
    IF Jar[i].Temp.UseLo = 1 AND Jar[i].Temp.Value < Jar[i].Temp.LoLim THEN Jar[i].Temp.Low := 1; END_IF;
    IF Jar[i].Temp.UseHi = 1 AND Jar[i].Temp.Value > Jar[i].Temp.HiLim + Jar[i].Temp.Tol THEN Jar[i].Temp.High := 1; END_IF;
  END_IF;
  IF Jar[i].Temp.Low = 1 OR Jar[i].Temp.High = 1 OR Jar[i].Temp.Bad = 1 THEN
    IF Jar[i].Temp.Cnt < DelayScans THEN Jar[i].Temp.Cnt := Jar[i].Temp.Cnt + 1; END_IF;
  ELSE
    Jar[i].Temp.Cnt := 0;
  END_IF;
  IF Jar[i].Temp.Cnt >= DelayScans THEN Jar[i].Temp.Alarm := 1; ELSE Jar[i].Temp.Alarm := 0; END_IF;
  IF Jar[i].Temp.Alarm = 1 AND Jar[i].Temp.Prev = 0 THEN Jar[i].Temp.Acked := 0; END_IF;
  IF AckAll AND Jar[i].Temp.Alarm = 1 THEN Jar[i].Temp.Acked := 1; END_IF;
  Jar[i].Temp.Prev := Jar[i].Temp.Alarm;
  IF Jar[i].Temp.Alarm = 1 THEN
    AlmCnt[Jar[i].Temp.Prio] := AlmCnt[Jar[i].Temp.Prio] + 1;
    IF Jar[i].Temp.Acked = 0 THEN AlmUnack := AlmUnack + 1; END_IF;
  END_IF;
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
AckAll := 0;
