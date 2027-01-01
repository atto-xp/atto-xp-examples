/* Real-widget script for the text field. Ids are node index + 1: 3 field, 4 Send,
 * 5 greeting, 6 status; one more each while the field holds three bytes or more.
 * TYPE goes on from where the last one stopped, so it also checks that a rebuilt
 * field still has the focus and the cursor. */
#include "attoxp_smoke.h"

static const axp_smoke_step STEPS[] = {
    {AXP_SMOKE_EXPECT, 3, ""},
    {AXP_SMOKE_TYPE, 3, "Al"},
    {AXP_SMOKE_EXPECT, 5, "Hi Al!"},
    {AXP_SMOKE_EXPECT, 3, "Al"},
    {AXP_SMOKE_TYPE, 3, "Al\xE3\x81\x82"}, /* rebuilt as node 4, in an unfinished word */
    {AXP_SMOKE_EXPECT, 4, "Al\xE3\x81\x82"},
    {AXP_SMOKE_EXPECT, 6, "Hi Al\xE3\x81\x82!"},
    {AXP_SMOKE_TYPE, 4, "Al\xE3\x81\x82ma"},
    {AXP_SMOKE_EXPECT, 7, "len=7 sent=0"},
    {AXP_SMOKE_TYPE, 4, "A"}, /* and back as node 3 */
    {AXP_SMOKE_EXPECT, 5, "Hi A!"},
    {AXP_SMOKE_TYPE, 3, "Ada"},
    {AXP_SMOKE_EXPECT, 4, "Ada"},
    {AXP_SMOKE_PRESS, 4, 0}, /* Enter; the guest clears the field */
    {AXP_SMOKE_EXPECT, 3, ""},
    {AXP_SMOKE_EXPECT, 5, "Hi !"},
    {AXP_SMOKE_EXPECT, 6, "len=0 sent=1"},
    {AXP_SMOKE_TYPE, 3, "B\xC3\xB8"},
    {AXP_SMOKE_PRESS, 5, 0}, /* Send, in an unfinished word */
    {AXP_SMOKE_EXPECT, 3, ""},
    {AXP_SMOKE_EXPECT, 6, "len=0 sent=2"},
    {AXP_SMOKE_END, 0, 0},
};

static const axp_smoke_script SCRIPT = {"field", STEPS, 9, 0x0e53541a92de6872ull};

const axp_smoke_script *axp_smoke_linked(void) { return &SCRIPT; }
