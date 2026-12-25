#!/usr/bin/env sh
# SPDX-License-Identifier: GPL-2.0-only
#
# Strip DWARF debug sections (.debug_* and their .rela.debug_*) from built
# arm64 .ko modules while preserving .symtab, .strtab, .BTF, .modinfo,
# .note.gnu.build-id, and all runtime relocations.

set -eu
export LC_ALL=C

if [ "$#" -lt 1 ]; then
	echo "usage: $0 <module.ko>..." >&2
	exit 2
fi

if [ -n "${STRIP:-}" ]; then
	if ! command -v "$STRIP" >/dev/null 2>&1; then
		echo "strip-ko: STRIP='$STRIP' not found" >&2
		exit 1
	fi
elif command -v llvm-strip >/dev/null 2>&1; then
	STRIP=llvm-strip
elif command -v aarch64-linux-gnu-strip >/dev/null 2>&1; then
	STRIP=aarch64-linux-gnu-strip
elif command -v strip >/dev/null 2>&1; then
	STRIP=strip
else
	echo "strip-ko: no llvm-strip/strip found" >&2
	exit 1
fi

for ko in "$@"; do
	if [ ! -f "$ko" ]; then
		echo "ERROR: $ko: file not found" >&2
		exit 1
	fi
	before=$(wc -c < "$ko")
	"$STRIP" --strip-debug "$ko"
	after=$(wc -c < "$ko")
	printf 'strip-ko: %s %s -> %s bytes\n' "$ko" "$before" "$after"
done
