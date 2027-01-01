#ifndef MOUSE_TEST_H_
#define MOUSE_TEST_H_

#include "tusb.h"
#include "hardware/uart.h"

// true while the terminal mouse test runs; HID reports go to mouse_test_feed()
extern volatile bool mouse_test_active;

void mouse_test_feed(hid_mouse_report_t const * report);

void mouse_test(uart_inst_t * com);

#endif // MOUSE_TEST_H_
