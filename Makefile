# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.

CC           ?= gcc
AR           ?= ar
WARN_FLAGS   := -Wpedantic -Wall -Wextra -Wconversion -Wsign-conversion -Wshadow -Wvla \
                -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition \
                -Wcast-qual -Wcast-align -Wundef -Wformat=2 \
                -fstrict-aliasing -Wstrict-aliasing=2 -Werror
CFI_FLAGS    := $(shell if $(CC) -Werror -fcf-protection=full -x c -c /dev/null -o /dev/null 2>/dev/null; then echo -fcf-protection=full; elif $(CC) -Werror -mbranch-protection=standard -x c -c /dev/null -o /dev/null 2>/dev/null; then echo -mbranch-protection=standard; fi)
CFLAGS       ?= -std=c99 $(WARN_FLAGS) -O3 -fPIC -fvisibility=hidden $(CFI_FLAGS) -I.
ASFLAGS      ?= $(CFLAGS)
LDFLAGS      ?=
OS_LIBS      := $(shell uname -s | grep -Eq '^(MINGW|MSYS|CYGWIN)' && echo "-lbcrypt")
BIN_LDFLAGS  := $(shell if [ "$$(uname -s)" = "Linux" ]; then echo "-Wl,-z,relro -Wl,-z,now -Wl,-z,noexecstack"; fi)
SO_LDFLAGS   := $(shell if [ "$$(uname -s)" = "Linux" ]; then echo "-Wl,-soname,libohqc.so.0 $(BIN_LDFLAGS)"; fi)

LIB_C_SRCS := \
	constants.c \
	cpu.c \
	cpu_amd64.c \
	cpu_arm64.c \
	cpu_other.c \
	ohqc_purec.c \
	ohqc_amd64.c \
	ohqc_arm64.c \
	ohqc_other.c

LIB_ASM_SRCS := \
	ohqc_amd64.S \
	ohqc_arm64.S

LIB_OBJS := $(LIB_C_SRCS:.c=.o) $(LIB_ASM_SRCS:.S=.S.o)

SUPERCOP_SRCS := \
	supercop/crypto_kem/ohqc1/ref/kem.c \
	supercop/crypto_kem/ohqc3/ref/kem.c \
	supercop/crypto_kem/ohqc5/ref/kem.c

PQCLEAN_SRCS := \
	pqclean/crypto_kem/ohqc-1/clean/kem.c \
	pqclean/crypto_kem/ohqc-3/clean/kem.c \
	pqclean/crypto_kem/ohqc-5/clean/kem.c

.PHONY: all test test-supercop test-pqclean bench cross-kat lint static-check test-sanitizers test-qemu test-mingw clean

all: libohqc.a libohqc.so ohqc_test ohqc_zeroize_test

%.o: %.c ohqc.h ohqc_internal.h
	$(CC) $(CFLAGS) -c $< -o $@

%.S.o: %.S asm_abi.h
	$(CC) $(ASFLAGS) -c $< -o $@

libohqc.a: $(LIB_OBJS)
	$(AR) rcs $@ $(LIB_OBJS)

libohqc.so: $(LIB_OBJS)
	$(CC) $(CFLAGS) -shared $(SO_LDFLAGS) $(LDFLAGS) -o $@ $(LIB_OBJS) $(OS_LIBS)

ohqc_test.o: ohqc_test.c ohqc.h ohqc_internal.h $(SUPERCOP_SRCS) $(PQCLEAN_SRCS)
	$(CC) $(CFLAGS) -pthread -c $< -o $@

ohqc_test: ohqc_test.o libohqc.a
	$(CC) $(CFLAGS) -pthread $(BIN_LDFLAGS) $(LDFLAGS) -o $@ ohqc_test.o libohqc.a $(OS_LIBS)

ohqc_zeroize_test.o: ohqc_zeroize_test.c ohqc.h ohqc_internal.h
	$(CC) $(CFLAGS) -c $< -o $@

ohqc_zeroize_test: ohqc_zeroize_test.o libohqc.a
	$(CC) $(CFLAGS) $(BIN_LDFLAGS) $(LDFLAGS) -o $@ ohqc_zeroize_test.o libohqc.a $(OS_LIBS)

test-supercop:
	@for src in $(SUPERCOP_SRCS); do \
		$(CC) $(CFLAGS) -c $$src -o /dev/null || exit 1; \
		$(CC) $(CFLAGS) -DSUPERCOP_HAS_RANDOMBYTES -c $$src -o /dev/null || exit 1; \
	done

test-pqclean:
	@for src in $(PQCLEAN_SRCS); do \
		$(CC) $(CFLAGS) -c $$src -o /dev/null || exit 1; \
		$(CC) $(CFLAGS) -DPQCLEAN_HAS_RANDOMBYTES -c $$src -o /dev/null || exit 1; \
	done

test: libohqc.so ohqc_test ohqc_zeroize_test test-supercop test-pqclean
	./ohqc_test
	./ohqc_zeroize_test
	@if [ -f scripts/audit_asm_epilogues.py ]; then CC="$(CC)" python3 scripts/audit_asm_epilogues.py; fi
	@if command -v readelf >/dev/null 2>&1 && [ -f libohqc.so ]; then \
		readelf -lW libohqc.so | grep -q "GNU_STACK" && ! readelf -lW libohqc.so | grep "GNU_STACK" | grep -q "RWE" || { echo "FAIL: executable stack in libohqc.so"; exit 1; }; \
		if [ "$$(uname -s)" = "Linux" ]; then \
			readelf -lW libohqc.so | grep -q "GNU_RELRO" || { echo "FAIL: missing GNU_RELRO in libohqc.so"; exit 1; }; \
			! readelf -d libohqc.so | grep -q "TEXTREL" || { echo "FAIL: TEXTREL present in libohqc.so"; exit 1; }; \
		fi; \
		if uname -m | grep -Eq '^(x86_64|amd64)$$'; then \
			readelf -n ohqc_amd64.S.o | grep -q "IBT" && readelf -n ohqc_amd64.S.o | grep -q "SHSTK" || { echo "FAIL: missing CET IBT/SHSTK in ohqc_amd64.S.o"; exit 1; }; \
		elif uname -m | grep -Eq '^(aarch64|arm64)$$'; then \
			readelf -n ohqc_arm64.S.o | grep -q "BTI" || { echo "FAIL: missing BTI in ohqc_arm64.S.o"; exit 1; }; \
		fi; \
	fi
	@if command -v nm >/dev/null 2>&1 && [ -f libohqc.so ]; then \
		if [ "$$(uname -s)" = "Darwin" ]; then \
			bad_syms=$$(nm -gU libohqc.so | awk '$$2 ~ /^[TWBDRV]$$/ {sub(/^_/, "", $$3); if ($$3 !~ /^_?ohqc[135]?_/) print $$3}'); \
		else \
			bad_syms=$$(nm -D --defined-only libohqc.so | awk '$$2 ~ /^[TWBDRV]$$/ && $$3 !~ /^_?ohqc[135]?_/ && $$3 !~ /^(_init|_fini|__bss_start|_edata|_end)$$/ {print $$3}'); \
		fi; \
		if [ -n "$$bad_syms" ]; then echo "FAIL: unexpected exported symbols in libohqc.so: $$bad_syms"; exit 1; fi; \
	fi

bench: ohqc_test
	./ohqc_test --bench

cross-kat:
	python3 scripts/verify_cross_kat.py

LINT_SRCS := $(LIB_C_SRCS) ohqc_test.c ohqc_zeroize_test.c $(SUPERCOP_SRCS) $(PQCLEAN_SRCS)
TIDY_CHECKS := -*,bugprone-*,cert-*,clang-analyzer-*,misc-*,performance-*,portability-*,security-*,-misc-include-cleaner,-bugprone-easily-swappable-parameters,-cert-msc32-c,-cert-msc51-cpp,-portability-no-assembler

lint static-check:
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -fanalyzer -fsyntax-only $(LINT_SRCS)
	clang-tidy --checks="$(TIDY_CHECKS)" --warnings-as-errors="*" $(LINT_SRCS) -- -std=c99 $(WARN_FLAGS) -I.
	cppcheck --force --enable=all --inconclusive --std=c99 --error-exitcode=1 \
		--suppress=missingIncludeSystem --suppress=unusedFunction \
		--suppress=unmatchedSuppression --suppress=normalCheckLevelMaxBranches \
		--suppress=checkLevelNormal --suppress=checkersReport -I. .
	flawfinder --error-level=4 .

ALL_SRCS := $(LIB_C_SRCS) $(LIB_ASM_SRCS)

test-sanitizers:
	@mkdir -p build/san
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) ohqc_test.c -o build/san/test_gcc_asan && ./build/san/test_gcc_asan
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) ohqc_zeroize_test.c -o build/san/zero_gcc_asan && ./build/san/zero_gcc_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) ohqc_test.c -o build/san/test_clang_asan && ./build/san/test_clang_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) ohqc_zeroize_test.c -o build/san/zero_clang_asan && ./build/san/zero_clang_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=memory -fno-omit-frame-pointer $(ALL_SRCS) ohqc_test.c -o build/san/test_clang_msan && ./build/san/test_clang_msan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=memory -fno-omit-frame-pointer $(ALL_SRCS) ohqc_zeroize_test.c -o build/san/zero_clang_msan && ./build/san/zero_clang_msan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=thread -pthread $(ALL_SRCS) ohqc_test.c -o build/san/test_clang_tsan && ./build/san/test_clang_tsan
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread $(ALL_SRCS) ohqc_test.c -o build/san/test_pthread
	valgrind --tool=helgrind --error-exitcode=1 ./build/san/test_pthread
	valgrind --tool=drd --error-exitcode=1 ./build/san/test_pthread
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread $(ALL_SRCS) ohqc_test.c -o build/san/test_vg
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 $(ALL_SRCS) ohqc_zeroize_test.c -o build/san/zero_vg
	valgrind --tool=memcheck --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./build/san/test_vg
	valgrind --tool=memcheck --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./build/san/zero_vg
	@rm -f build/san/* && rmdir build/san build 2>/dev/null || true

test-qemu:
	@mkdir -p build/qemu
	aarch64-linux-gnu-gcc -std=c99 $(WARN_FLAGS) -I. -O3 -pthread -march=armv8-a+crypto -static $(LIB_C_SRCS) ohqc_arm64.S ohqc_test.c -o build/qemu/test_aarch64 && qemu-aarch64-static -cpu max ./build/qemu/test_aarch64
	aarch64-linux-gnu-gcc -std=c99 $(WARN_FLAGS) -I. -O3 -march=armv8-a+crypto -static $(LIB_C_SRCS) ohqc_arm64.S ohqc_zeroize_test.c -o build/qemu/zero_aarch64 && qemu-aarch64-static -cpu max ./build/qemu/zero_aarch64
	zig cc -target riscv64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_riscv64 && qemu-riscv64-static ./build/qemu/test_riscv64
	zig cc -target riscv64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_riscv64 && qemu-riscv64-static ./build/qemu/zero_riscv64
	zig cc -target s390x-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_s390x && qemu-s390x-static ./build/qemu/test_s390x
	zig cc -target s390x-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_s390x && qemu-s390x-static ./build/qemu/zero_s390x
	zig cc -target powerpc64le-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_ppc64le && qemu-ppc64le-static ./build/qemu/test_ppc64le
	zig cc -target powerpc64le-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_ppc64le && qemu-ppc64le-static ./build/qemu/zero_ppc64le
	zig cc -target arm-linux-musleabihf -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_arm && qemu-arm-static ./build/qemu/test_arm
	zig cc -target arm-linux-musleabihf -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_arm && qemu-arm-static ./build/qemu/zero_arm
	zig cc -target x86-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_i386 && qemu-i386-static ./build/qemu/test_i386
	zig cc -target x86-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_i386 && qemu-i386-static ./build/qemu/zero_i386
	zig cc -target mips64-linux-muslabi64 -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_mips64 && qemu-mips64-static ./build/qemu/test_mips64
	zig cc -target mips64-linux-muslabi64 -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_mips64 && qemu-mips64-static ./build/qemu/zero_mips64
	zig cc -target mips-linux-musleabi -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_mips && qemu-mips-static ./build/qemu/test_mips
	zig cc -target mips-linux-musleabi -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_mips && qemu-mips-static ./build/qemu/zero_mips
	zig cc -target loongarch64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) ohqc_test.c -o build/qemu/test_loongarch64 && qemu-loongarch64-static ./build/qemu/test_loongarch64
	zig cc -target loongarch64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) ohqc_zeroize_test.c -o build/qemu/zero_loongarch64 && qemu-loongarch64-static ./build/qemu/zero_loongarch64
	@rm -f build/qemu/* && rmdir build/qemu build 2>/dev/null || true

test-mingw:
	@mkdir -p build/mingw
	@if command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1; then \
		x86_64-w64-mingw32-gcc -std=c99 $(WARN_FLAGS) -I. -O3 $(LIB_C_SRCS) ohqc_amd64.S ohqc_test.c -lbcrypt -o build/mingw/ohqc_test.exe; \
		x86_64-w64-mingw32-gcc -std=c99 $(WARN_FLAGS) -I. -O3 $(LIB_C_SRCS) ohqc_amd64.S ohqc_zeroize_test.c -lbcrypt -o build/mingw/ohqc_zeroize_test.exe; \
	else \
		zig cc -target x86_64-windows-gnu -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O3 $(LIB_C_SRCS) ohqc_amd64.S ohqc_test.c -lbcrypt -o build/mingw/ohqc_test.exe; \
		zig cc -target x86_64-windows-gnu -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O3 $(LIB_C_SRCS) ohqc_amd64.S ohqc_zeroize_test.c -lbcrypt -o build/mingw/ohqc_zeroize_test.exe; \
	fi
	@if command -v wine64 >/dev/null 2>&1; then \
		wine64 build/mingw/ohqc_test.exe; \
		wine64 build/mingw/ohqc_zeroize_test.exe; \
	elif command -v wine >/dev/null 2>&1; then \
		wine build/mingw/ohqc_test.exe; \
		wine build/mingw/ohqc_zeroize_test.exe; \
	fi
	@rm -f build/mingw/* && rmdir build/mingw build 2>/dev/null || true

clean:
	rm -f $(LIB_OBJS) ohqc_test.o ohqc_zeroize_test.o \
	      libohqc.a libohqc.so ohqc_test ohqc_zeroize_test \
	      *.exe *.gcda *.gcno *.gcov coverage.info
	@rm -f build/san/* build/qemu/* build/mingw/* 2>/dev/null || true
	@rmdir build/san build/qemu build/mingw build 2>/dev/null || true
