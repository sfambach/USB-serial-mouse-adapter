# Slot bracket for the Phat board (DB9 + USB-A)

3D-printable PC slot bracket for the Phat board. The soldered DB9 (rs232_1) goes straight through the bracket, a USB-A panel socket sits below it. The USB socket is a panel-mount extension with a 5-pin header plugged onto **J3**. The board slides into two grooved guide rails and is fixed with the DB9 jack screws.

> **Status:** designed from the KiCad files, **not printed and test-fitted yet**. The screw spacing of the USB panel socket is **not measured** (assumed like the original internal case).

![3D view](Slot-Bracket-DB9-USB-3d.png)

## Dimensions (mm)

| Item | Value |
|:--|:--|
| Bracket | 120.02 × 18.4, 1.2 thick (ISA/PCI full height) |
| DB9 opening | 17.6 × 9.4, centre 30.0 below bracket top, 8.85 from PCB-side edge |
| DB9 jack screws | Ø3.3, 25.0 apart (4-40 UNC) |
| USB-A opening | 17.2 × 8.5, centre 66.0 below bracket top, centred in width |
| USB screws | slots Ø3.4, 28.5 – 31.0 apart (assumed 29.5 as in the original internal case) |
| Guide rails | 81.6 long, 0.8 ledge under the board, 0.6 lip on top |

Drawing: [Slot-Bracket-DB9-USB-drawing.pdf](Slot-Bracket-DB9-USB-drawing.pdf)

## Assumptions
- DB9 axis 6.25 above the component side (flange 12.55 sits on the board). The opening is rectangular, so the D orientation does not matter.
- Lip on the Pico side stops 28 mm from the bracket (the Pico courtyard reaches 0.17 mm to the board edge).

## Printing and assembly
- Print lying on the PCB-side edge, no supports needed.
- Remove the DB9 hex jack screws, slide the board into the rails from the open end until the DB9 flange touches the bracket, screw the jack screws back in from outside.
- Fit the USB panel socket with two M3 screws and plug its header onto J3 (check the pinout: J3 = 5V, D−, D+, GND, GND).

## Files
- `Slot-Bracket-DB9-USB.scad` – OpenSCAD source, all sizes as parameters
- `Slot-Bracket-DB9-USB.stl` – print file
- `Slot-Bracket-DB9-USB-drawing.pdf/.png` – dimension drawing

## License
Derived from `ISA_Bracket_Eth.scad` by Sergey Kiselev ([skiselev/isa8_eth](https://github.com/skiselev/isa8_eth)), CERN-OHL-S v2. This bracket is released under CERN-OHL-S v2 as well.

Authors: Stefan Fambach (idea, review), Claude (AI, design and files).
