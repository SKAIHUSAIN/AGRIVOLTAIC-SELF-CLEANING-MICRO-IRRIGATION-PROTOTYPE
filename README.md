# Agrivoltaic Self-Cleaning & Micro-Irrigation Prototype (Research PV G7-4)

Source code, experimental benchmark data, and documentation for **ECET 303 — Photovoltaic Installation Design and Maintenance**: *Design and Prototyping of a Diorama Scaled Agrivoltaic Mounting System with an Integrated Dual-Purpose Mist Cleaning and Crop Canopy Irrigation Mechanism* (Polytechnic University of the Philippines – Institute of Technology, December 2026).

**Recognition:** Top 1 in Class (ECET 303 Final Defense) — **99.66%** simulated $P_{\max}$ restored and **21.07%** wash-water runoff delivered directly to the crop bed.

## Overview

Farming-induced dust accumulation can sharply degrade elevated agrivoltaic arrays, while manual washing at 2.0–2.5 m heights risks worker safety and crop damage. This **1:12 scale physical diorama** pairs an Arduino-controlled low-pressure atomizing mist system with a tilted miniature PV panel so gravitational wash-water runoff doubles as supplemental crop-canopy micro-irrigation.

Outdoor direct-sunlight electrical measurements ($n = 5$ trials per condition, logged via an **OWON HDS2202S** multimeter) were used to calibrate a 100-point single-diode PV model in **MATLAB Online** to quantify soiling loss and post-mist power recovery.

## Repository Structure

```text
agrivoltaic-mist-cleaning/
├── AgrivoltaicMistCleaningController/
│   └── AgrivoltaicMistCleaningController.ino   # Arduino timer, MOSFET drive & serial control sketch
├── ScaledAgrivoltaicMiniaturePVPanel.m         # MATLAB 100-point single-diode I-V & P-V script
└── README.md                                   # Project documentation
```

## Hardware & Prototype Specifications (1:12 Scale)

| Subsystem | Specification | Role / Equivalent |
| :--- | :--- | :--- |
| Scale Ratio | `1:12` linear scale | Models `2.28 m` full-scale elevation at `19.0 cm` clearance |
| Solar PV Module | `26.6 cm × 17.6 cm × 1.2 cm` (`0.0468 m²`) | Mounted via inbuilt `26 cm × 10.5 cm` U-bracket |
| Tilt & Clearance | `20°` south-facing (`15°` baseline); `19.0 cm` lowest edge | Balances solar capture and gravitational runoff slope |
| Planting Box | Repurposed plastic container (`19.3 cm × 16.0 cm × 7.0 cm`) | Holds live soil/vegetation beneath the lower drip edge |
| Fluid Delivery | `FL-2202` 12 V DC diaphragm pump (`2.0 L/min`, `0.48 MPa`) + `10,000 mL` graduated reservoir | Feeds upper-ridge atomizing mist nozzles via micro-piping |
| Controller | Arduino + `IRLZ44N` logic-level N-channel MOSFET | Cyclic interval timer, manual override & Serial Monitor control |
| Instrumentation | `OWON HDS2202S` handheld multimeter | Outdoor $V_{oc}$ and $I_{sc}$ logging (10:00 AM–2:00 PM clear sky) |

## Arduino Controller Wiring & Commands

### Pin Mapping (`AgrivoltaicMistCleaningController.ino`)

| Arduino Pin | Connection | Notes |
| :--- | :--- | :--- |
| `D7` | `220 Ω` resistor → `IRLZ44N` Gate (`10 kΩ` Gate → `GND`) | Switches the 12 V `FL-2202` pump (low-side) |
| `D2` | Tactile push-button → `GND` | Uses internal pull-up (`INPUT_PULLUP`); 50 ms debounce; ignored if held at power-up |
| `A0` | Potentiometer wiper (outer pins to `5 V` and `GND`) | 8-sample averaged reading sets auto interval from `1–60 min` |
| `GND` | Common ground | Ties Arduino `GND`, MOSFET Source, and 12 V DC supply `-` |

> **Hardware note:** If your `FL-2202` pump does not include an internal suppression diode, place a flyback diode across the inductive pump terminals to protect the `IRLZ44N` MOSFET during turn-off.

### Serial Monitor Controls (`9600 baud`, line ending: `Newline`)

| Command | Action |
| :--- | :--- |
| `s` | Start a misting cycle immediately |
| `x` | Stop the active misting cycle |
| `a` | Toggle automatic interval mode `ON` / `OFF` (defaults to `ON`) |
| `d20` | Set spray duration in seconds (`d1` to `d120`; defaults to `20 s`) |
| `?` | Print current status, spray duration, interval, cycle count, and help |

## Experimental Results & MATLAB Calibration ($n = 5$ Trials/Condition)

Measured empirical means were fitted into a 100-point single-diode model (`kv = 0.80`, `ki = 0.90`, constant fill factor `FF ≈ 0.720`) in `ScaledAgrivoltaicMiniaturePVPanel.m`.

| Operating Condition | Tilt | Mean $V_{oc}$ (SD) | Mean $I_{sc}$ (SD) | Simulated $V_{mp}$ / $I_{mp}$ | Simulated $P_{\max}$ (% vs. Clean 20°) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Clean Baseline | `15°` | `7.748 V` (`0.064 V`) | `0.640 A` (`0.003 A`) | `6.198 V` / `0.576 A` | `3.570 W` (`94.72%`) |
| Clean Baseline (Ref.) | `20°` | `7.654 V` (`0.020 V`) | `0.684 A` (`0.001 A`) | `6.123 V` / `0.616 A` | `3.769 W` (`100.00%`) |
| Heavy Dry Dirt (~25–30 g) | `20°` | `6.224 V` (`0.096 V`) | `0.033 A` (`0.001 A`) | `4.979 V` / `0.030 A` | `0.148 W` (`3.92%`, `-96.08%`) |
| Post-Mist Cleaned (`20.00 s`) | `20°` | `7.718 V` (`0.019 V`) | `0.676 A` (`0.003 A`) | `6.174 V` / `0.608 A` | `3.757 W` (`99.66%`, `+2,440.20%` vs. dirt) |

*Note: Within the separate 5-trial mist recovery sequence, pre-mist soiled means were `6.222 V` (`SD 0.046 V`) and `0.034 A` (`SD 0.002 A`). Post-mist $V_{oc}$ reached `100.83%` of the dry clean `20°` baseline (`+0.064 V`), attributed to brief surface evaporative cooling.*

### Water Consumption & Runoff Distribution (`20.00 s` Fixed Cycle, $n = 5$)

| Parameter | Mean | Std. Dev. | Share (%) | Role |
| :--- | :---: | :---: | :---: | :--- |
| Total Water Consumed ($V_{\text{consumed}}$) | `340.00 mL` | `0.00 mL` | `100.00%` | `~7.26 L/m²` equivalent dispensed per cycle |
| Captured Crop-Bed Runoff | `71.65 mL` | `1.88 mL` | `21.07%` | Range `68.83–73.93 mL`; supplemental micro-irrigation |
| Evaporation, Film & Wind Drift | `268.35 mL` | `1.88 mL` | `78.93%` | Surface wetting, latent heat removal & ambient drift |

## Preventive Maintenance Summary (Mini-FMEA)

| Component | Interval | Preventive Action |
| :--- | :--- | :--- |
| Atomizing Mist Nozzles | Pre-run & every 5 cycles | Use sediment-free water; flush and clear orifices gently |
| Micro-Piping Manifold | Pre-run | Inspect tubing kinks and reseat push-fit/barb fittings |
| `FL-2202` DC Pump | Pre-run | Keep reservoir above `500 mL` to avoid dry-running |
| Graduated Water Reservoir | Post-run | Drain, rinse, refill with fresh water, and keep capped |
| Timer & Manual Switch | Post-run & weekly | Shield from mist drift, wipe dry, and check insulation |
| DC Power Supply & Wiring | Pre-run & monthly | Verify supply continuity and tighten terminal screws |

## How to Run

### 1. Arduino Sketch
1. Clone or download this repository:
   ```bash
   git clone [https://github.com/SKAIHUSAIN/agrivoltaic-mist-cleaning.git](https://github.com/SKAIHUSAIN/agrivoltaic-mist-cleaning.git)
   ```
2. Open `AgrivoltaicMistCleaningController/AgrivoltaicMistCleaningController.ino` in the **Arduino IDE** (keep it inside its identically named folder).
3. Select your Arduino board and COM port, click **Upload**, and open **Serial Monitor** at `9600 baud` with **Newline** line ending.

### 2. MATLAB I–V & P–V Simulation
1. Open `ScaledAgrivoltaicMiniaturePVPanel.m` in **MATLAB Online** or desktop **MATLAB** (uses standard `table`, `subplot`, and hex color strings introduced in recent releases).
2. Click **Run** to print the calibrated summary table in the Command Window and generate overlaid I–V and P–V plots marking each maximum power point (MPP).

## Limitations & Planned Improvements

- **Extreme dry soiling scope:** Tested with loose, dry sifted soil (`~534–641 g/m²`) rather than cemented grime, clay, or bird droppings.
- **No direct irradiance/temperature logging:** Curves use empirical $V_{oc}$/$I_{sc}$ inputs and fixed `kv`/`ki` ratios rather than live pyranometer, thermocouple, or MPPT logger telemetry.
- **Continuous spray water use:** A `20.00 s` continuous spray uses more water per square meter than pulsed methods; future iterations should adopt **pulsed duty-cycle spraying** and a **lower-edge collection gutter** to boost runoff capture above `21.07%`.
- **Short-term sun window:** The `20°` vs. `15°` comparison reflects the test period rather than a year-round annual optimum.

## Code Authorship & Contributions

| File | Primary Author | Description |
| :--- | :--- | :--- |
| `AgrivoltaicMistCleaningController/AgrivoltaicMistCleaningController.ino` | **Mark Josef M. Gulferic** | Arduino interval timer, `IRLZ44N` MOSFET pump driver, manual push-button override & Serial Monitor control logic |
| `ScaledAgrivoltaicMiniaturePVPanel.m` | **Mikhylan E. Husain** | 100-point MATLAB Online single-diode PV simulation & I–V / P–V curve plots calibrated from empirical `Voc`/`Isc` trials (developed without a module datasheet) |

## Research Team (ECET 303 — Group 7)

- **John Marcus Kaine S. Amaquin**
- **John Rayver P. Dosabas**
- **Marienella D. Federizo**
- **Mark Josef M. Gulferic** — Arduino controller firmware
- **Mikhylan E. Husain** — Datasheet-free MATLAB single-diode PV simulation
- **R-jhay P. Umayam**

**Course Adviser:** Engr. Paulo E. Tindogan — Department of Electronics and Computer Engineering Technology, Polytechnic University of the Philippines – Institute of Technology (PUP ITECH).