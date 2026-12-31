/* Real-widget script for the volume slider. Ids are node index + 1:
 * 2 label, 3 slider, 4 mute. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 2, "Volume: 30"},
    {AXP_SMOKE_EXPECT, 3, "30 0 100"},
    {AXP_SMOKE_EXPECT, 4, "Mute"},
    {AXP_SMOKE_PICK, 3, "75"},
    {AXP_SMOKE_EXPECT, 2, "Volume: 75"},
    {AXP_SMOKE_EXPECT, 3, "75 0 100"},
    {AXP_SMOKE_PICK, 3, "100"},
    {AXP_SMOKE_EXPECT, 2, "Volume: 100"},
    {AXP_SMOKE_PRESS, 4, 0},
    {AXP_SMOKE_EXPECT, 2, "Volume: 0"},
    {AXP_SMOKE_EXPECT, 3, "0 0 100"},
    {AXP_SMOKE_PICK, 3, "1"},
    {AXP_SMOKE_EXPECT, 2, "Volume: 1"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"volume", STEPS, 5, 0x3293b7c6832af3e4ull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
