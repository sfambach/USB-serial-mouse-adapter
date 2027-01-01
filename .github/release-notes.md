USB to serial mouse adapter firmware (fork of LimeProgramming/USB-serial-mouse-adapter).

- New: serial terminal main menu 5 "Mouse Test" / "Maustest": raw USB mouse data (dX/dY, summed position, wheel, buttons L M R 4 5, report count) on one line via carriage return; any key returns to the menu.
- Stored settings are kept on update.
- DE / EN: default terminal language; it can be changed in the menu.

Flash: hold BOOTSEL, plug in USB, copy the .uf2 to the RPI-RP2 drive.

See ChangeLog.md for details.
