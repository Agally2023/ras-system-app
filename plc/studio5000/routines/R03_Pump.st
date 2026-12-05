// Duty pump P-1: start / stop with interlocks (momentary HMI buttons).
IF StopPB OR PumpFault OR SumpLow THEN
  PumpCmd := 0;
ELSIF StartPB THEN
  PumpCmd := 1;
END_IF;
StartPB := 0;
StopPB := 0;
// Feedback check: commanded but not running for 10 s (100 scans)
IF PumpCmd AND NOT PumpRun THEN FbCtr := FbCtr + 1; ELSE FbCtr := 0; END_IF;
IF FbCtr > 100 THEN PumpFbFail := 1; ELSE PumpFbFail := 0; END_IF;
