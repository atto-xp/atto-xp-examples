/* Real-widget script for the theme switch. Ids are node index + 1:
 * 4 switch, 5 theme text, 6 lock button. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 4, "0"},
    {AXP_SMOKE_PRESS, 4, 0},
    {AXP_SMOKE_EXPECT, 4, "1"},
    {AXP_SMOKE_EXPECT, 5, "Theme: dark"},
    {AXP_SMOKE_PRESS, 6, 0},
    {AXP_SMOKE_EXPECT, 6, "Unlock"},
    {AXP_SMOKE_PRESS, 4, 0}, /* the locked app refuses this one */
    {AXP_SMOKE_EXPECT, 4, "1"},
    {AXP_SMOKE_EXPECT, 5, "Theme: dark"},
    {AXP_SMOKE_PRESS, 6, 0},
    {AXP_SMOKE_PRESS, 4, 0},
    {AXP_SMOKE_EXPECT, 4, "0"},
    {AXP_SMOKE_EXPECT, 5, "Theme: light"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"theme", STEPS, 5, 0x18bee7ff2560da3full};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
