// RAS hatchery main routine. Assign this program to a PERIODIC task of 100 ms.
JSR(R01_Init, 0);
JSR(R02_Inputs, 0);
JSR(R03_Pump, 0);
JSR(R04_Control, 0);
JSR(R05_Alarms, 0);
ScanCtr := ScanCtr + 1;
IF ScanCtr >= 1000000 THEN ScanCtr := 0; END_IF;
