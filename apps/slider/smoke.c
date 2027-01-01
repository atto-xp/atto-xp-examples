/* Real-widget script for the slider test app. Ids are node index + 1:
 * 2 volume text, 3 volume slider, 4 slider with values above 2^53. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 3, "0 -20 80"},
    {AXP_SMOKE_PICK, 3, "42"},
    {AXP_SMOKE_EXPECT, 3, "42 -20 80"},
    {AXP_SMOKE_EXPECT, 2, "Volume: 42"},
    {AXP_SMOKE_PICK, 3, "43"}, /* a real arrow key on macOS, a wheel notch on Windows */
    {AXP_SMOKE_EXPECT, 3, "43 -20 80"},
    {AXP_SMOKE_PICK, 3, "75"}, /* the guest refuses anything above 60 */
    {AXP_SMOKE_EXPECT, 3, "43 -20 80"},
    {AXP_SMOKE_PICK, 3, "-20"},
    {AXP_SMOKE_EXPECT, 2, "Volume: -20"},
    {AXP_SMOKE_EXPECT, 4, "9007199254740993 9007199254740993 9007199254741003"},
    {AXP_SMOKE_PICK, 4, "9007199254740998"},
    {AXP_SMOKE_EXPECT, 4, "9007199254740998 9007199254740993 9007199254741003"},
    {AXP_SMOKE_PICK, 4, "9007199254740997"}, /* VoiceOver's action on macOS, an arrow key on Windows */
    {AXP_SMOKE_EXPECT, 4, "9007199254740997 9007199254740993 9007199254741003"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"slider", STEPS, 6, 0xd809efd4715b48acull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
