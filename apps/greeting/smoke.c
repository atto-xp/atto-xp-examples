/* Real-widget script for the greeting. Ids are node index + 1: 2 field, 3 greeting,
 * 4 Clear. Text that isn't ASCII is typed as an input method's unfinished word. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 2, ""},
    {AXP_SMOKE_EXPECT, 3, "What is your name?"},
    {AXP_SMOKE_TYPE, 2, "Ada"},
    {AXP_SMOKE_EXPECT, 3, "Hi Ada!"},
    {AXP_SMOKE_PRESS, 2, 0}, /* Enter */
    {AXP_SMOKE_EXPECT, 2, ""},
    {AXP_SMOKE_EXPECT, 3, "What is your name?"},
    {AXP_SMOKE_TYPE, 2, "B\xC3\xB8"},
    {AXP_SMOKE_EXPECT, 3, "Hi B\xC3\xB8!"},
    {AXP_SMOKE_PRESS, 4, 0}, /* Clear, in an unfinished word */
    {AXP_SMOKE_EXPECT, 2, ""},
    {AXP_SMOKE_EXPECT, 3, "What is your name?"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"greeting", STEPS, 5, 0x7ab19400602ff7e5ull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
