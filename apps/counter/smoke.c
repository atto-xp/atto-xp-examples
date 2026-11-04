/* Real-widget script for the counter. Ids are node index + 1:
 * 2 title, 3 count, 5 minus, 6 plus, 7 reset. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 2, "AttoXP Counter"},
    {AXP_SMOKE_EXPECT, 3, "Count: 0"},
    {AXP_SMOKE_EXPECT, 5, "\xE2\x88\x92"},
    {AXP_SMOKE_PRESS, 6, 0},
    {AXP_SMOKE_EXPECT, 3, "Count: 1"},
    {AXP_SMOKE_PRESS, 6, 0},
    {AXP_SMOKE_EXPECT, 3, "Count: 2"},
    {AXP_SMOKE_PRESS, 5, 0},
    {AXP_SMOKE_EXPECT, 3, "Count: 1"},
    {AXP_SMOKE_PRESS, 7, 0},
    {AXP_SMOKE_EXPECT, 3, "Count: 0"},
    {AXP_SMOKE_PRESS, 5, 0},
    {AXP_SMOKE_EXPECT, 3, "Count: -1"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"counter", STEPS, 6, 0x58f1557c4d2a2656ull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
