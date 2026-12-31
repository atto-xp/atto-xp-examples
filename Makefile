# `make regen` needs the compiler; `make test` only needs clang and the committed IR.
# ABI-link evidence from committed IR is not proof of a live UI or fresh compiler.
AXP ?= axp
.PHONY: test test-compiled-guest regen clean
test:
	mkdir -p .build
	@set -eu; for level in 0 2; do \
	  clang -O$$level -Wno-override-module -x ir guest/counter.ll -c -o .build/counter_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/navigation.ll -c -o .build/navigation_$$level.o; \
	  clang -O$$level -Wno-override-module -x ir guest/volume.ll -c -o .build/volume_$$level.o; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_COUNTER tests/guest_abi_test.c .build/counter_$$level.o -o .build/counter_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_NAVIGATION tests/guest_abi_test.c .build/navigation_$$level.o -o .build/navigation_test_$$level; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_VOLUME tests/guest_abi_test.c .build/volume_$$level.o -o .build/volume_test_$$level; \
	  .build/counter_test_$$level; \
	  .build/navigation_test_$$level; \
	  .build/volume_test_$$level; \
	done
	node --test tests/*.test.mjs
# Requires pinned compiler/checkouts; never substitutes committed guest/*.ll.
test-compiled-guest:
	bash scripts/test-compiled-guest-runtime.sh
regen:
	$(AXP) compile apps/counter --out guest
	$(AXP) compile apps/navigation --out guest
	$(AXP) compile apps/volume --out guest
clean:
	rm -rf .build
