# Change Log

## Version 1.0.0
Initial Release.

## Version 1.1.1
- Added KVM and USB hub support
- Added different mouse movement types
- Added "cosine mouse smoothing"
- Small bug fixes
- Latest version of the Pico-SDK
- Latest but modified version of TinyUSB

## Version 1.2.2

- Modified terminal code to be easier to translate.
- German language translation added to serial terminal.
- Multi-core Processing. The Pi Pico has two cores baked into it so might as well use them. The second core is currently dedicated to transmitting the serial mouse data over UART and the first core is dedicated to handing the USB mouse, plus the serial terminal. This should keep the report rate consistent while keeping lag to a minimum.
- Flash wear leveling for saving configuration. Should extend the life of the Pico 200 fold.
- Added Support for 19200 baud rate.
- Changed the Dip Switch 6 to toggle between 19200 and 1200 baud rates.
- PWR LED now flashes while the adapter is in serial terminal mode.
- While adapter is in serial terminal mode changes to the dip-switches are ignored. This was an easy way to ruin your day before!
- Changed how Coasting movement type worked. Should feel the same but work more consistently.
## Version 1.3.3-mt1 (fork sfambach)
- New main menu entry "5: Mouse Test" / "5: Maustest" in the serial terminal: shows raw USB mouse data (movement dX/dY, summed position, wheel, buttons L M R 4 5, report count), reports "no mouse detected" and returns to the menu on any key. Output only on change, max. about every 300 ms, so it stays readable at 1200 baud.
- USB host task keeps running while the test prints, so no movement is lost.
- Build: `ushort` typedef added (Linux arm-none-eabi toolchain), build type no longer forced to Debug.
- Version revision unchanged on purpose, so stored settings are not reset on update.

## Version 1.3.3-mt2 (fork sfambach)
- Mouse test: values overwrite one line via carriage return instead of scrolling; leftovers of a longer previous line are blanked.
