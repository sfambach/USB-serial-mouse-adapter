#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "hardware/uart.h"
#include "tusb.h"

#include "ctypes.h"
#include "mouse_test.h"

/*---------------------------------------*/
//        Terminal Mouse Test            //
/*---------------------------------------*/
// Shows the raw USB mouse data (before invert/swap/travel settings) in the
// serial terminal. Output is limited to changed values, because the
// terminal may run at 1200 baud (~100 chars/s).

#define MT_INTERVAL_MS 300      // Minimum time between two status lines

extern volatile int64_t consoleDelay;

volatile bool mouse_test_active = false;

static int32_t  mt_dx, mt_dy;           // Movement since last line
static int32_t  mt_px, mt_py, mt_wheel; // Summed position and wheel
static uint8_t  mt_buttons;             // Current button state
static uint8_t  mt_buttons_seen;        // Buttons pressed since last line
static uint32_t mt_reports;             // Number of reports received
static bool     mt_changed;
static uint8_t  mt_line_len;            // Length of the value line on screen, 0 = none

static const char * const mt_text[2][6] = {
  { // English
    "===== Mouse Test =====\nRaw USB mouse data, settings not applied.\nPress any key to return to the menu.\n",
    "No USB mouse detected, waiting...\n",
    "Mouse detected, move it, click the buttons, turn the wheel.\n",
    "Mouse removed.\n",
    "Pos",
    "Wheel"
  },
  { // German
    "===== Maustest =====\nRohdaten der USB-Maus, ohne Einstellungen.\nBeliebige Taste: zurueck zum Menue.\n",
    "Keine USB-Maus erkannt, warte...\n",
    "Maus erkannt: bewegen, Tasten druecken, Rad drehen.\n",
    "Maus entfernt.\n",
    "Pos",
    "Rad"
  }
};

// Called from the TinyUSB report callback while the test is active
void mouse_test_feed(hid_mouse_report_t const * report) {
  mt_dx    += report->x;
  mt_dy    += report->y;
  mt_px    += report->x;
  mt_py    += report->y;
  mt_wheel += report->wheel;

  if ( report->buttons != mt_buttons ) { mt_changed = true; }
  mt_buttons       = report->buttons;
  mt_buttons_seen |= report->buttons;
  mt_reports++;

  if ( report->x || report->y || report->wheel ) { mt_changed = true; }
}

// Wait one character time while keeping the USB host alive
static void mt_wait(void) {
  absolute_time_t t = make_timeout_time_us(consoleDelay);
  while ( !time_reached(t) ) { tuh_task(); }
}

static void mt_putc(uart_inst_t * com, char c) {
  if ( c == '\n' ) { uart_putc_raw(com, '\r'); mt_wait(); }
  uart_putc_raw(com, c);
  mt_wait();
}

static void mt_puts(uart_inst_t * com, const char * s) {
  while ( *s ) { mt_putc(com, *s++); }
}

static bool mt_key_pressed(uart_inst_t * com) {
  bool pressed = false;
  while ( uart_is_readable(com) ) { uart_getc(com); pressed = true; }
  return pressed;
}

static void mt_post_line(uart_inst_t * com, uint8_t lang) {
  char line[112];
  uint8_t b = mt_buttons | mt_buttons_seen;

  snprintf(line, sizeof(line), "\rdX:%+4ld dY:%+4ld %s:%+6ld/%+6ld %s:%+4ld [%c%c%c%c%c] n:%lu",
           (long) mt_dx, (long) mt_dy,
           mt_text[lang][4], (long) mt_px, (long) mt_py,
           mt_text[lang][5], (long) mt_wheel,
           ( b & MOUSE_BUTTON_LEFT )     ? 'L' : '-',
           ( b & MOUSE_BUTTON_MIDDLE )   ? 'M' : '-',
           ( b & MOUSE_BUTTON_RIGHT )    ? 'R' : '-',
           ( b & MOUSE_BUTTON_BACKWARD ) ? '4' : '-',
           ( b & MOUSE_BUTTON_FORWARD )  ? '5' : '-',
           (unsigned long) mt_reports);

  // One more line after movement/click so dX/dY and buttons fall back to idle
  bool again = mt_dx || mt_dy || ( mt_buttons_seen != mt_buttons );

  mt_dx = 0;
  mt_dy = 0;
  mt_buttons_seen = 0;
  mt_changed = again;

  // Overwrite the same line; blank out what is left of a longer previous line
  uint8_t len = (uint8_t) strlen(line) - 1;
  uint8_t pad = mt_line_len > len ? mt_line_len - len : 0;
  mt_line_len = len;

  mt_puts(com, line);
  for ( uint8_t i = 0; i < pad; i++ ) { mt_putc(com, ' '); }
}

// Leave the value line before printing a status message
static void mt_end_line(uart_inst_t * com) {
  if ( mt_line_len ) { mt_puts(com, "\n"); mt_line_len = 0; }
}

void mouse_test(uart_inst_t * com) {
  uint8_t lang = mouse_data.persistent.language > 1 ? 0 : mouse_data.persistent.language;
  int8_t  mice_prev = -1;
  absolute_time_t next_line = get_absolute_time();

  mt_dx = mt_dy = mt_px = mt_py = mt_wheel = 0;
  mt_buttons = mt_buttons_seen = 0;
  mt_reports = 0;
  mt_changed = true;
  mt_line_len = 0;

  mt_key_pressed(com);                    // Drop the Enter of the menu input
  mt_puts(com, "\n");
  mt_puts(com, mt_text[lang][0]);
  mt_puts(com, "\n");

  mouse_test_active = true;

  while ( true ) {
    tuh_task();

    if ( mt_key_pressed(com) ) { break; }

    int8_t mice = mouse_data.mouse_count > 0 ? 1 : 0;
    if ( mice != mice_prev ) {
      mt_end_line(com);
      if      ( mice )           { mt_puts(com, mt_text[lang][2]); }
      else if ( mice_prev == 1 ) { mt_puts(com, mt_text[lang][3]); mt_puts(com, mt_text[lang][1]); }
      else                       { mt_puts(com, mt_text[lang][1]); }
      mice_prev = mice;
      mt_changed = mice;
    }

    if ( mice && mt_changed && time_reached(next_line) ) {
      mt_post_line(com, lang);
      next_line = make_timeout_time_ms(MT_INTERVAL_MS);
    }
  }

  mouse_test_active = false;
  mt_end_line(com);

  // Drop what the test collected so the mouse does not jump on return
  mouse_data.rmpkt.x = 0;
  mouse_data.rmpkt.y = 0;
  mouse_data.rmpkt.wheel = 0;

  mt_puts(com, "\n");
}
