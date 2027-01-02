/* What a user does with the to-do app, on real widgets. Nodes of the list: 3 is the field
 * and 4 "Add"; each to-do takes three more, its row, switch and title; "Settings" is last.
 * A full list has one more node, 5, which says so. */
#include <stdlib.h>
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

/* After STEPS the app starts again with the same data: 40 to-dos are there. */
static const axp_screen_step SECOND_START[] = {
    {AXP_SCREEN_EXPECT, "list", 5, "The list is full. Remove a to-do to add another."},
    {AXP_SCREEN_EXPECT, "list", 125, "One too many"},
    {AXP_SCREEN_EXPECT, "list", 3, ""},
    {AXP_SCREEN_PRESS, "list", 126, NULL},
    {AXP_SCREEN_EXPECT, "settings", 3, "Remove all"},
    {AXP_SCREEN_PRESS, "settings", 3, NULL},
    {AXP_SCREEN_EXPECT, "list", 5, "Settings"},
    {AXP_SCREEN_PRESS, "settings", 4, NULL}, /* on a phone it covers the list */
    {AXP_SCREEN_GONE, "settings", 0, NULL},
    {AXP_SCREEN_TYPE, "list", 3, "Milk 牛"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "Milk 牛"},
    {AXP_SCREEN_TYPE, "list", 3, "Eggs"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 10, "Eggs"},
    {AXP_SCREEN_PRESS, "list", 6, NULL},
    {AXP_SCREEN_CLOSE, "list", 0, NULL}, /* at once after the last change */
    {AXP_SCREEN_DONE, NULL, 0, NULL},
};
/* And once more. */
static const axp_screen_step THIRD_START[] = {
    {AXP_SCREEN_EXPECT, "list", 7, "Milk 牛"},
    {AXP_SCREEN_EXPECT, "list", 6, "1"},
    {AXP_SCREEN_EXPECT, "list", 9, "0"},
    {AXP_SCREEN_EXPECT, "list", 10, "Eggs"},
    {AXP_SCREEN_EXPECT, "list", 11, "Settings"},
    {AXP_SCREEN_EXPECT_NOT, "list", 12, NULL},
    {AXP_SCREEN_CLOSE, "list", 0, NULL},
    {AXP_SCREEN_DONE, NULL, 0, NULL},
};

/* With a file that isn't a list. The app works, and leaves the file as it is. */
static const axp_screen_step UNREADABLE[] = {
    {AXP_SCREEN_EXPECT, "list", 6, "The saved to-dos can't be read. Changes are not saved."},
    {AXP_SCREEN_TYPE, "list", 3, "Tea"},
    {AXP_SCREEN_PRESS, "list", 4, NULL},
    {AXP_SCREEN_EXPECT, "list", 7, "Tea"},
    {AXP_SCREEN_EXPECT, "list", 9, "The saved to-dos can't be read. Changes are not saved."},
    {AXP_SCREEN_CLOSE, "list", 0, NULL},
    {AXP_SCREEN_DONE, NULL, 0, NULL},
};

/* AXP_SMOKE is the number of the start. */
const axp_screen_script *axp_screen_smoke_linked(void) {
  static const axp_screen_script scripts[] = {
      {"todo", STEPS}, {"todo", SECOND_START}, {"todo", THIRD_START}, {"todo", UNREADABLE}};
  const char *start = getenv("AXP_SMOKE");
  return &scripts[start && start[0] >= '2' && start[0] <= '4' ? start[0] - '1' : 0];
}
