/* Drives one compiled guest's exports directly. Built once per guest, with
 * APP_COUNTER, APP_NAVIGATION, APP_VOLUME, APP_THEME or APP_SLIDER, from the
 * committed IR in guest/. */
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

extern int64_t axp_guest_abi_major(void);
extern int64_t axp_guest_abi_minor(void);
extern int64_t axp_guest_init(void);
extern int64_t axp_guest_update(int64_t, int64_t);
extern int64_t axp_guest_node_count(int64_t);
extern int64_t axp_guest_node_kind(int64_t, int64_t);
extern int64_t axp_guest_node_parent(int64_t, int64_t);
extern int64_t axp_guest_node_action(int64_t, int64_t);
extern int64_t axp_guest_node_text_len(int64_t, int64_t);
extern int64_t axp_guest_node_text_byte(int64_t, int64_t, int64_t);

static const char *text(int64_t state, int64_t node) {
  static char buf[600];
  const int64_t len = axp_guest_node_text_len(state, node);
  assert(len >= 0 && len < (int64_t)sizeof buf);
  for (int64_t i = 0; i < len; ++i) buf[i] = (char)axp_guest_node_text_byte(state, node, i);
  buf[len] = 0;
  return buf;
}

/* Structural rules the runtime enforces, checked against the guest's own view. */
static void check_shape(int64_t state) {
  const int64_t count = axp_guest_node_count(state);
  assert(count >= 1 && count <= 128);
  assert(axp_guest_node_parent(state, 0) == -1);
  for (int64_t n = 0; n < count; ++n) {
    const int64_t kind = axp_guest_node_kind(state, n);
    assert(kind >= 1 && kind <= 6);
    if (n) {
      const int64_t p = axp_guest_node_parent(state, n);
      assert(p >= 0 && p < n);
      const int64_t parent_kind = axp_guest_node_kind(state, p);
      assert(parent_kind == 1 || parent_kind == 2);
    }
    if (kind < 4) assert(axp_guest_node_action(state, n) == 0);
    if (kind <= 2) assert(axp_guest_node_text_len(state, n) == 0);
  }
}

#ifdef APP_COUNTER
static void app(void) {
  int64_t s = axp_guest_init();
  assert(s == 0 && !strcmp(text(s, 2), "Count: 0"));
  assert(!strcmp(text(s, 1), "AttoXP Counter"));
  assert(!strcmp(text(s, 4), "\xE2\x88\x92") && !strcmp(text(s, 5), "+") && !strcmp(text(s, 6), "Reset"));
  s = axp_guest_update(s, axp_guest_node_action(s, 5));
  assert(s == 1 && !strcmp(text(s, 2), "Count: 1"));
  s = axp_guest_update(s, axp_guest_node_action(s, 4));
  s = axp_guest_update(s, axp_guest_node_action(s, 4));
  assert(s == -1 && !strcmp(text(s, 2), "Count: -1"));
  s = axp_guest_update(s, axp_guest_node_action(s, 6));
  assert(s == 0);
  /* Bounded in both directions, and decimal text across every digit count. */
  assert(axp_guest_update(1000000, 1) == 1000000 && axp_guest_update(-1000000, 2) == -1000000);
  assert(!strcmp(text(1000000, 2), "Count: 1000000"));
  assert(!strcmp(text(-1000000, 2), "Count: -1000000"));
  assert(!strcmp(text(907, 2), "Count: 907") && !strcmp(text(10, 2), "Count: 10"));
  assert(axp_guest_update(5, 999) == 5); /* unknown action is a no-op */
  for (int64_t v = -2000; v <= 2000; ++v) {
    char want[32];
    snprintf(want, sizeof want, "Count: %lld", (long long)v);
    assert(!strcmp(text(v, 2), want));
    check_shape(v);
  }
}
#endif

#ifdef APP_NAVIGATION
static void app(void) {
  int64_t s = axp_guest_init();
  check_shape(s);
  assert(axp_guest_node_count(s) == 4 && !strcmp(text(s, 1), "Home") && !strcmp(text(s, 2), "Visits: 0"));
  s = axp_guest_update(s, axp_guest_node_action(s, 3));
  check_shape(s);
  assert(axp_guest_node_count(s) == 6 && !strcmp(text(s, 1), "Details"));
  assert(!strcmp(text(s, 2), "You opened this screen. Z\xC3\xA4hler \xF0\x9F\x8E\x89"));
  assert(!strcmp(text(s, 4), "Back") && !strcmp(text(s, 5), "Clear visits"));
  s = axp_guest_update(s, axp_guest_node_action(s, 4));
  assert(s == 1 && !strcmp(text(s, 2), "Visits: 1"));
  s = axp_guest_update(s, 1);
  s = axp_guest_update(s, 3);
  s = axp_guest_update(s, 2);
  assert(s == 0);
  /* Actions that do not belong to the current screen are ignored. */
  assert(axp_guest_update(0, 2) == 0 && axp_guest_update(1001, 1) == 1001);
  assert(axp_guest_update(999, 1) == 1999); /* visit count stays in range */
  /* Each visit crosses a screen transition; the final visit saturates.
   * Exercise the compiled guest at O0/O2, not a JS host oracle. */
  int64_t visits_state = 0;
  for (int64_t visit = 1; visit <= 999; ++visit) {
    visits_state = axp_guest_update(visits_state, 1);
    assert(visits_state == 1000 + visit);
    check_shape(visits_state);
    visits_state = axp_guest_update(visits_state, 2);
    assert(visits_state == visit);
    check_shape(visits_state);
  }
  assert(!strcmp(text(visits_state, 2), "Visits: 999"));
  assert(axp_guest_update(visits_state, 1) == 1999);
  assert(axp_guest_update(1999, 1) == 1999);
  assert(axp_guest_update(1999, 3) == 1000);
  assert(axp_guest_update(1000, 2) == 0);
}
#endif

#ifdef APP_VOLUME
static void app(void) {
  assert(axp_guest_init() == 30 && axp_guest_node_count(30) == 4);
  assert(axp_guest_node_kind(30, 2) == 6 && !strcmp(text(30, 3), "Mute"));
  const int64_t first = axp_guest_node_action(30, 2);
  for (int64_t v = 0; v <= 100; ++v) {
    char want[32];
    /* The host sends action + (value - min), and min is 0. */
    assert(axp_guest_update(30, first + v) == v);
    snprintf(want, sizeof want, "Volume: %lld", (long long)v);
    assert(!strcmp(text(v, 1), want));
    snprintf(want, sizeof want, "%lld 0 100", (long long)v);
    assert(!strcmp(text(v, 2), want));
    assert(axp_guest_update(v, axp_guest_node_action(v, 3)) == 0);
    /* Actions just outside the slider's block change nothing. */
    assert(axp_guest_update(v, first - 1) == v && axp_guest_update(v, first + 101) == v);
    check_shape(v);
  }
}
#endif

#ifdef APP_THEME
static void app(void) {
  assert(axp_guest_init() == 0);
  for (int64_t s = 0; s < 4; ++s) {
    const int dark = s % 2 == 1, locked = s >= 2;
    assert(axp_guest_node_count(s) == 6 && axp_guest_node_kind(s, 3) == 5);
    assert(!strcmp(text(s, 2), "Dark mode"));
    assert(!strcmp(text(s, 3), dark ? "1" : "0"));
    assert(!strcmp(text(s, 4), dark ? "Theme: dark" : "Theme: light"));
    assert(!strcmp(text(s, 5), locked ? "Unlock" : "Lock"));
    /* While locked, the app refuses the switch. */
    assert(axp_guest_update(s, axp_guest_node_action(s, 3)) == (locked ? s : 1 - s));
    assert(axp_guest_update(s, axp_guest_node_action(s, 5)) == (s + 2) % 4);
    assert(axp_guest_update(s, 999) == s); /* unknown action is a no-op */
    check_shape(s);
  }
}
#endif

#ifdef APP_SLIDER
static void app(void) {
  const int64_t big_min = 9007199254740993; /* 2^53 + 1 */
  assert(axp_guest_init() == 20 && axp_guest_node_count(20) == 4);
  assert(axp_guest_node_kind(20, 2) == 6 && axp_guest_node_kind(20, 3) == 6);
  const int64_t first = axp_guest_node_action(20, 2), big_first = axp_guest_node_action(20, 3);
  for (int64_t big = 0; big <= 10; ++big) {
    for (int64_t volume = -20; volume <= 60; ++volume) {
      const int64_t s = (volume + 20) + 1000 * big;
      char want[80];
      snprintf(want, sizeof want, "Volume: %lld", (long long)volume);
      assert(!strcmp(text(s, 1), want));
      snprintf(want, sizeof want, "%lld -20 80", (long long)volume);
      assert(!strcmp(text(s, 2), want));
      snprintf(want, sizeof want, "%lld 9007199254740993 9007199254741003", (long long)(big_min + big));
      assert(!strcmp(text(s, 3), want));
      /* The host sends action + (value - min). Above 60 the app refuses. */
      for (int64_t v = -20; v <= 80; ++v)
        assert(axp_guest_update(s, first + v + 20) == (v > 60 ? s : (v + 20) + 1000 * big));
      for (int64_t v = 0; v <= 10; ++v)
        assert(axp_guest_update(s, big_first + v) == (volume + 20) + 1000 * v);
      /* Actions just outside either slider's block change nothing. */
      assert(axp_guest_update(s, first - 1) == s && axp_guest_update(s, first + 101) == s);
      assert(axp_guest_update(s, big_first - 1) == s && axp_guest_update(s, big_first + 11) == s);
      check_shape(s);
    }
  }
}
#endif

int main(void) {
  assert(axp_guest_abi_major() == 1 && axp_guest_abi_minor() == 0);
  check_shape(axp_guest_init());
  app();
  puts("guest ABI test: PASS");
  return 0;
}
