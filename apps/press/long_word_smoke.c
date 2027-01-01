/* Real-widget script for a word that makes the text longer than the 256 bytes a field
 * holds. The runtime refuses that text, and the field cuts it once the word ends. Ids are
 * node index + 1: 2 field, 4 greeting. */
#include "attoxp_smoke.h"

#define A32 "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
#define A254 A32 A32 A32 A32 A32 A32 A32 "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
#define E "\xC3\xA9"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_TYPE, 2, A254},
    {AXP_SMOKE_EXPECT, 4, "Hi " A254 "!"},
    {AXP_SMOKE_TYPE, 2, A254 E E}, /* 258 bytes; the last character is an unfinished word */
    {AXP_SMOKE_EXPECT, 2, A254 E E},
    {AXP_SMOKE_EXPECT, 4, "Hi " A254 E "!"},
    {AXP_SMOKE_TYPE, 2, A254 E E}, /* only ends the word */
    {AXP_SMOKE_EXPECT, 2, A254 E},
    {AXP_SMOKE_EXPECT, 4, "Hi " A254 E "!"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"long-word", STEPS, 3, 0x850c093adad6ff29ull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
