# Studio 5000 (Logix Designer) program for the RAS hatchery

`generate.mjs` builds a Logix program from this project's own tag list, farm standards and loop settings.

| File | What it is |
|---|---|
| `RAS_Hatchery.L5X` | Program import file for Studio 5000 Logix Designer (ControlLogix / CompactLogix) |
| `RAS_Hatchery_IO_List.csv` | Suggested module / channel / tag for every point, for your panel drawings |
| `routines/*.st` | The same Structured Text as plain text, to paste in by hand if an import ever fails |

## Import steps

1. In Studio 5000 create a project for your controller (CompactLogix 5380 or ControlLogix, firmware 33 or newer).
2. Controller Organizer: right-click **MainTask** (or any periodic task), **Import Program...**, pick `RAS_Hatchery.L5X`. Accept "Create" for the four data types.
3. Make the task **Periodic, 100 ms**. The timing in the program (5 s alarm delay, 1 s loop execution, 10 s pump feedback check) assumes 100 ms.
4. Add your I/O modules, then open routine **R02_Inputs** and uncomment and adjust the mapping lines (names `AI01..AI06`, `DI01`, `DO01`, `AO01` are suggestions; see the CSV).
5. Analog input modules: 4-20 mA, REAL data in mA (low signal 4, high signal 20, low engineering 4, high engineering 20).
6. Download, go online, set `PID_F.Mode`, `PID_D.Mode`, `PID_T.Mode` (1 = AUTO, 0 = MAN) from your HMI.

For an older Studio 5000 version run `SW_REV=32.00 node generate.mjs`, then import again.

## What is in the program

- **Data types**: `UDT_Analog` (input, scaling, limits, alarm state), `UDT_Line`, `UDT_Jar`, `UDT_PID`.
- **Tags**: 12 plant analogs (pump, sump, 8 water-quality analysers), `Line[6]`, `Jar[108]`, `JarBus[480]`, pump I/O, HMI commands, `PID_F/D/T`, alarm counters.
- **R01_Init**: ranges, farm standards (ammonia ≤ 0.25, nitrite 0, nitrate 0, alkalinity ≤ 100, turbidity ≤ 15, calcium hardness ≤ 200, pH 6.8 to 8.2, temperature 26 to 31, jar flow, oxygen ≥ 5, pressure), priorities and loop settings (Kp, Ti, setpoints from the DCS page).
- **R02_Inputs**: I/O mapping template, 4-20 mA scaling with wire-break detection (below 3.8 mA or above 20.5 mA), jar bus decoding (jar registers x 100, -32768 = fault; line * 80 + jar * 4 + flow / oxygen / pressure / temperature, the same layout the gateway reads).
- **R03_Pump**: start / stop with interlocks (fault, sump low) and a running-feedback check.
- **R04_Control**: three PI loops (pump speed to pressure, aeration to sump oxygen, heater / chiller to temperature), AUTO / MAN with bumpless transfer, interlocks (low sump stops the pump, high pressure pulls speed back, low oxygen opens aeration, high temperature drives the chiller), 4-20 mA outputs.
- **R05_Alarms**: every one of the 480 analog points checked against its limits, 5 s delay, acknowledge (`AckAll`), counts by priority (`AlmCnt[1..4]` critical, high, medium, low), horn that pulses until acknowledged and can be silenced with `SilenceHorn`.

## Not done / to check

- The file has not been opened in Studio 5000 here (no Rockwell software available). It is valid XML and the Structured Text is balanced, but import it on a test project first and tell me any message it shows.
- Controller, I/O modules and the jar-bus interface hardware are not in the file, because they depend on your exact catalog numbers.
- The existing PLC gateway reads Modbus TCP. Logix controllers speak EtherNet/IP, so for live data in the app the gateway needs an EtherNet/IP (or Modbus TCP interface module) reader. That is the natural next step.
