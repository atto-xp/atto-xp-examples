/* What a user does with the to-do app, on real widgets. Nodes of the list: 3 is the field
 * and 4 "Add"; each to-do takes three more, its row, switch and title; "Settings" is last.
 * A full list has one more node, 5, which says so. */
#include "attoxp_screen_smoke.h"

#define ADD {AXP_SCREEN_TYPE, "list", 3, "More"}, {AXP_SCREEN_PRESS, "list", 4, NULL}, {AXP_SCREEN_EXPECT, "list", 3, ""}
#define ADD_13 ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD, ADD

static const axp_screen_step STEPS[] = {
    {AXP_SCREEN_EXPECT, "list", 4, "Add"},
    {AXP_SCREEN_EXPECT, "list", 5, "Settings"},
    /* Letters go in one by one, and the Japanese word as an input method does it. */
    {AXP_SCREEN_TYPE, "list", 3, "Milk 100%"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "Milk 100%"},
    {AXP_SCREEN_EXPECT, "list", 3, ""},
    {AXP_SCREEN_TYPE, "list", 3, "\xe7\x89\x9b"}, /* milk in Japanese, still unfinished */
    {AXP_SCREEN_TYPE, "list", 3, "\xe7\x89\x9b\xe4\xb9\xb3"},
    {AXP_SCREEN_PRESS, "list", 3, NULL}, /* Enter only ends the word */
    {AXP_SCREEN_EXPECT, "list", 3, "\xe7\x89\x9b\xe4\xb9\xb3"},
    {AXP_SCREEN_PRESS, "list", 3, NULL}, /* and now it adds */
    {AXP_SCREEN_EXPECT, "list", 10, "\xe7\x89\x9b\xe4\xb9\xb3"},
    {AXP_SCREEN_TYPE, "list", 3, "Bread"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 13, "Bread"},
    /* Tick the second one. */
    {AXP_SCREEN_EXPECT, "list", 9, "0"},
    {AXP_SCREEN_PRESS, "list", 9, NULL},
    {AXP_SCREEN_EXPECT, "list", 9, "1"},
    {AXP_SCREEN_EXPECT, "list", 6, "0"},
    /* The second screen removes it, while the first one stays open. */
    {AXP_SCREEN_TYPE, "list", 3, "half a thou"},
    {AXP_SCREEN_PRESS, "list", 14, NULL},
    {AXP_SCREEN_EXPECT, "settings", 2, "Remove the done ones"},
    {AXP_SCREEN_PRESS, "settings", 2, NULL},
    {AXP_SCREEN_EXPECT, "list", 10, "Bread"},
    {AXP_SCREEN_EXPECT, "list", 11, "Settings"},
    {AXP_SCREEN_EXPECT, "list", 7, "Milk 100%"},
    {AXP_SCREEN_EXPECT, "list", 3, "half a thou"},
    {AXP_SCREEN_PRESS, "settings", 4, NULL}, /* Back */
    {AXP_SCREEN_GONE, "settings", 0, NULL},
    /* It opens again, and the user closes it with the window's button. */
    {AXP_SCREEN_PRESS, "list", 11, NULL},
    {AXP_SCREEN_EXPECT, "settings", 3, "Remove all"},
    {AXP_SCREEN_PRESS, "settings", 3, NULL},
    {AXP_SCREEN_EXPECT, "list", 5, "Settings"},
    {AXP_SCREEN_EXPECT_NOT, "list", 6, NULL},
    {AXP_SCREEN_CLOSE, "settings", 0, NULL},
    {AXP_SCREEN_GONE, "settings", 0, NULL},
    {AXP_SCREEN_TYPE, "list", 3, "Last"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "Last"},
    /* With 40 the list is full. One more stays in the field, and everything still works. */
    ADD_13, ADD_13, ADD_13,
    {AXP_SCREEN_EXPECT, "list", 5, "The list is full. Remove a to-do to add another."},
    {AXP_SCREEN_EXPECT, "list", 8, "Last"},
    {AXP_SCREEN_EXPECT, "list", 126, "Settings"},
    {AXP_SCREEN_TYPE, "list", 3, "One too many"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_PRESS, "list", 7, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "1"}, /* so the app has seen the press before it */
    {AXP_SCREEN_EXPECT, "list", 3, "One too many"},
    {AXP_SCREEN_EXPECT, "list", 126, "Settings"},
    {AXP_SCREEN_PRESS, "list", 126, NULL},
    {AXP_SCREEN_EXPECT, "settings", 2, "Remove the done ones"},
    {AXP_SCREEN_PRESS, "settings", 2, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "More"}, /* room again */
    {AXP_SCREEN_PRESS, "settings", 4, NULL}, /* on a phone it covers the list */
    {AXP_SCREEN_GONE, "settings", 0, NULL},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 125, "One too many"},
    {AXP_SCREEN_EXPECT, "list", 3, ""},
    {AXP_SCREEN_CLOSE, "list", 0, NULL}, /* then the app ends by itself */
    {AXP_SCREEN_DONE, NULL, 0, NULL},
};

static const axp_screen_script SCRIPT = {"todo", STEPS};
const axp_screen_script *axp_screen_smoke_linked(void) { return &SCRIPT; }
