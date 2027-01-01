/* The press app is driven by tests/real_keyboard_test.sh, with a real keyboard. A smoke
 * script can't show what it tests, because it stands in for the keyboard itself. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {{AXP_SMOKE_END, 0, 0}};
static const axp_smoke_script SCRIPT = {"press", STEPS, 1, 0};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
