# `make regen` needs the compiler; `make test` only needs clang and the committed IR.
AXP ?= axp
.PHONY: test regen clean
test:
	mkdir -p .build
	@set -eu; for opt in 0 2; do \
	  clang -O$$opt -Wno-override-module -x ir guest/counter.ll -c -o .build/counter_$$opt.o; \
	  clang -O$$opt -Wno-override-module -x ir guest/navigation.ll -c -o .build/navigation_$$opt.o; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_COUNTER tests/guest_abi_test.c .build/counter_$$opt.o -o .build/counter_$$opt; \
	  clang -std=c11 -Wall -Wextra -Werror -UNDEBUG -DAPP_NAVIGATION tests/guest_abi_test.c .build/navigation_$$opt.o -o .build/navigation_$$opt; \
	  .build/counter_$$opt; \
	  .build/navigation_$$opt; \
	done
	node --test tests/*.test.mjs
regen:
	$(AXP) compile apps/counter --out guest
	$(AXP) compile apps/navigation --out guest
clean:
	rm -rf .build
