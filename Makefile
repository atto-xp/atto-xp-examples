# `make regen` needs the compiler; `make test` only needs clang and the committed IR.
AXP ?= axp
.PHONY: test test-compiled-guest regen clean
test:
	mkdir -p .build
	clang -O2 -Wno-override-module -x ir guest/counter.ll -c -o .build/counter.o
	clang -O2 -Wno-override-module -x ir guest/navigation.ll -c -o .build/navigation.o
	clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_COUNTER tests/guest_abi_test.c .build/counter.o -o .build/counter_test
	clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_NAVIGATION tests/guest_abi_test.c .build/navigation.o -o .build/navigation_test
	.build/counter_test
	.build/navigation_test
	node --test tests/*.test.mjs
# Requires pinned compiler/checkouts; never substitutes committed guest/*.ll.
test-compiled-guest:
	bash scripts/test-compiled-guest-runtime.sh
regen:
	$(AXP) compile apps/counter --out guest
	$(AXP) compile apps/navigation --out guest
clean:
	rm -rf .build
