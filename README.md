# ArcShield: MCB Short-Circuit Digital Twin

A MATLAB App Designer digital twin for pre-validating miniature circuit breaker (MCB) short-circuit tests before any high-current physical testing. Referenced to IEC 60898-1:2015 for test-planning context.

> **Status:** Simulation only, with a working interface. No hardware prototype. This tool is not a certification tool, and formal compliance needs protected physical testing at an accredited laboratory.

**Achievement:** Smart India Hackathon 2026-27 (internal round), ranked 21st out of 69 teams. Team ARCSHIELD, six members.

## Problem
- High-current short-circuit tests expose people to electrical, thermal and arc hazards.
- Test circuit (R-L) values are often calculated by hand, which invites errors.
- High-current test setups are unavailable to small labs and students.
- Manual records reduce traceability and repeatability.

## Solution
ArcShield simulates the test digitally. It calculates the R-L circuit for a chosen test condition, simulates the fault transient, and reports whether the MCB behaviour meets the entered criteria.

## Features
- Preset scenarios (500 A to 10 kA) or custom inputs
- Automatic calculation of Z, R, X_L and L
- Time-domain R-L model with DC offset and point-on-wave fault angle
- B/C/D trip-curve magnetic-trip threshold and configurable opening delay
- 1 microsecond numerical time-stepping solver
- Peak transient current (Ip) and let-through energy (I2t)
- Live voltage and current waveforms with trip instant marked
- Dynamic PASS/FAIL test summary for HIL test planning
- CSV and PNG export

## Inputs
Supply voltage, frequency, prospective short-circuit current (Icc), power factor (lagging), MCB rating, trip curve (B/C/D), fault angle, fault time, magnetic delay.

## Outputs
Calculated R, L, Z, X_L; waveforms; Ip; I2t; trip time; PASS/FAIL summary; CSV and PNG records.

## How to run
1. Install MATLAB (add your tested release here, e.g. R20XXx) with App Designer.
2. Clone or download this repository.
3. Open `app/ArcShield.mlapp` in MATLAB (rename to match your actual file).
4. Click **Run**, enter the inputs and press the simulate button.

## Folder structure
app/          MATLAB App Designer source
docs/         Presentation, report, poster
results/      Sample CSV and PNG outputs
screenshots/  GUI and result screenshots

## Limitations
- Simplified magnetic-trip model; arc voltage, dielectric recovery and transient recovery voltage are not modelled.
- Not validated against physical tests.
- Does not claim IEC 60898-1 compliance.

## Future work
- Hardware-in-the-loop (HIL) integration with sensors and DAQ
- Validation against measured test data under supervised lab conditions
- Extended standards coverage

## Team
Team ARCSHIELD, Smart India Hackathon 2026-27
- Roshan Shahu: Team Lead, project coordination, presentation and documentation
- (Add other members)

## Licence
All rights reserved. No use, copying or distribution without written permission from the authors.
