# `make regen` needs the compiler; `make test` only needs clang and the committed IR.
# ABI-link evidence from committed IR is not proof of a live UI or fresh compiler.
AXP ?= axp
# Apps `make regen` rebuilds. counter and navigation stay on their old build until
# issue #7 is settled; to rebuild one anyway: make regen APPS=counter
APPS ?= volume theme slider greeting field press
.PHONY: test test-compiled-guest regen clean
test:
	mkdir -p .build
	@set -eu; for level in 0 2; do \
	  clang -O$$level -Wno-override-module -x ir guest/counter.ll -c -o .build/counter_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/navigation.ll -c -o .build/navigation_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/volume.ll -c -o .build/volume_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/theme.ll -c -o .build/theme_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/slider.ll -c -o .build/slider_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/greeting.ll -c -o .build/greeting_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/field.ll -c -o .build/field_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/press.ll -c -o .build/press_$$level.o; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_COUNTER tests/guest_abi_test.c .build/counter_$$level.o -o .build/counter_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_NAVIGATION tests/guest_abi_test.c .build/navigation_$$level.o -o .build/navigation_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_VOLUME tests/guest_abi_test.c .build/volume_$$level.o -o .build/volume_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_THEME tests/guest_abi_test.c .build/theme_$$level.o -o .build/theme_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_SLIDER tests/guest_abi_test.c .build/slider_$$level.o -o .build/slider_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_GREETING tests/guest_abi_test.c .build/greeting_$$level.o -o .build/greeting_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_FIELD tests/guest_abi_test.c .build/field_$$level.o -o .build/field_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_PRESS tests/guest_abi_test.c .build/press_$$level.o -o .build/press_test_$$level; \
	  .build/counter_test_$$level; \
	  .build/navigation_test_$$level; \
	  .build/volume_test_$$level; \
	  .build/theme_test_$$level; \
	  .build/slider_test_$$level; \
	  .build/greeting_test_$$level; \
	  .build/field_test_$$level; \
	  .build/press_test_$$level; \
	done
	node --test tests/*.test.mjs
# Requires pinned compiler/checkouts; never substitutes committed guest/*.ll.
test-compiled-guest:
	bash scripts/test-compiled-guest-runtime.sh
regen:
	AXP='$(AXP)' bash scripts/regen-guests.sh $(APPS)
clean:
	rm -rf .build
