#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Build the CP36 application from an already patched tree. No device I/O.
# Pass a fresh absolute directory with an ASCII path and no spaces.
set -euo pipefail
if [[ $# -ne 1 || $1 != /* || $1 == *[[:space:]]* || -e $1 ]]; then
    echo "Usage: bash cp36/build.sh /absolute/new-directory" >&2
    exit 2
fi
repo="$(cd "$(dirname "$0")/.." && pwd)"
test -f "$repo/firmware/powermgmt.c"
grep -q 'cp36_meter_sample' "$repo/firmware/powermgmt.c"
for tool in tar make perl python3 arm-none-eabi-gcc arm-none-eabi-nm; do
    command -v "$tool" >/dev/null
done
mkdir "$1"
tree="$(cd "$1" && pwd)"
case "$tree/" in "$repo/"*) echo "Use a directory outside the checkout." >&2; exit 2;; esac
# Copy a clean checkout or a GitHub source tarball to an isolated build tree.
if [[ -e "$repo/.git" ]]; then
    (cd "$repo" && git archive --format=tar HEAD) | (cd "$tree" && tar -xf -)
else
    (cd "$repo" && tar --exclude=./ref -cf - .) | (cd "$tree" && tar -xf -)
fi
grep -q 'cp36_meter_sample' "$tree/firmware/powermgmt.c"
jobs="${JOBS:-4}"
pair=cp
# Optional for the isolated MSYS2 host using native Windows ARM GCC.
# Only host-side bitmap header paths and CP object list handling change.
if [[ "${JM_MSYS_HOST:-0}" == 1 ]]; then
    python3 - "$tree" "$pair" <<'PY'
from pathlib import Path
import sys
d=Path(sys.argv[1])
f=d/'tools/bmp2rb.c'
s=f.read_text()
needle='fprintf(f, "#include \\"%s\\"\\n", header_name);'
if s.count(needle)!=1:raise SystemExit('unknown bmp2rb version')
f.write_text(s.replace(needle,'fprintf(f, "#include \\"bitmaps/%s.h\\"\\n", id);'))
if sys.argv[2]=='cp':
    f=d/'tools/root.make'
    s=f.read_text()
    before='$(call PRINTS,LD $(@F))$(CC) $(GCCOPTS) -nostdlib -o $@ $(OBJ)'
    after='$(file >$(BUILDDIR)/jm-objects.rsp,$(subst $(BUILDDIR)/,,$(OBJ)))'+before.replace('$(OBJ)','@jm-objects.rsp')
    if s.count(before)!=2:raise SystemExit('unknown root.make revision')
    f.write_text(s.replace(before,after))
PY
fi
cd "$tree"
mkdir ref; cd ref
export VERSION=V1.5.0-CP36 CROSS_COMPILE=arm-none-eabi-
../tools/configure --target=ipod6g --type=n </dev/null
# Map compiler-generated __FILE__ strings to stable local paths.
build_root="$tree"
if command -v cygpath >/dev/null 2>&1; then
    build_root="$(cygpath -m "$tree")"
fi
printf '\nexport GCCOPTS += -fmacro-prefix-map=%s=.\n' "$build_root" >> Makefile
touch make.dep
make -j1 "$PWD/rbversion.h" "$PWD/apps/core_asmdefs.h" "$PWD/ram.link"
make -j"$jobs" tools
make -j"$jobs" bin
arm-none-eabi-nm -n -S rockbox.elf >ref.sym

printf 'Built %s/ref/rockbox.ipod and rockbox-info.txt\n' "$tree"
