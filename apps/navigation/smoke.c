/* Real-widget script for navigation. On Home, id 4 is the Open button. On
 * Details, id 4 is a row holding 5 Back and 6 Clear, so each move between
 * screens removes and creates native widgets. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 2, "Home"},
    {AXP_SMOKE_EXPECT, 3, "Visits: 0"},
    {AXP_SMOKE_EXPECT, 4, "Open details"},
    {AXP_SMOKE_PRESS, 4, 0},
    {AXP_SMOKE_EXPECT, 2, "Details"},
    {AXP_SMOKE_EXPECT, 3, "You opened this screen. Z\xC3\xA4hler \xF0\x9F\x8E\x89"},
    {AXP_SMOKE_EXPECT, 5, "Back"},
    {AXP_SMOKE_EXPECT, 6, "Clear visits"},
    {AXP_SMOKE_PRESS, 5, 0},
    {AXP_SMOKE_EXPECT, 2, "Home"},
    {AXP_SMOKE_EXPECT, 3, "Visits: 1"},
    {AXP_SMOKE_PRESS, 4, 0},
    {AXP_SMOKE_EXPECT, 2, "Details"},
    {AXP_SMOKE_PRESS, 6, 0},
    {AXP_SMOKE_EXPECT, 2, "Details"},
    {AXP_SMOKE_PRESS, 5, 0},
    {AXP_SMOKE_EXPECT, 3, "Visits: 0"},
    {AXP_SMOKE_EXPECT, 4, "Open details"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"navigation", STEPS, 5, 0xb4754ca0c17b347aull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
