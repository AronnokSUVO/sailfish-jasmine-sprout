#!/bin/bash
# Usage: build-kernel.sh KERNEL_SOURCE CLANG_DIR GCC64_DIR GCC32_DIR OUT_DIR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=$(realpath "$1"); out=$(realpath -m "$5"); mkdir -p "$out"
export PATH="$(realpath "$2")/bin:$(realpath "$3")/bin:$(realpath "$4")/bin:$PATH"
m() { make -C "$src" O="$out" ARCH=arm64 CC=clang CLANG_TRIPLE=aarch64-linux-gnu- \
  CROSS_COMPILE=aarch64-linux-android- CROSS_COMPILE_ARM32=arm-linux-androideabi- "$@"; }
m wayne_defconfig
"$src/scripts/kconfig/merge_config.sh" -m -O "$out" "$out/.config" "$here/sailfish.config"
m olddefconfig
missing=0
while read -r line; do
  case "$line" in
    CONFIG_*=*) grep -qxF "$line" "$out/.config" || { echo "NOT APPLIED: $line"; missing=1; } ;;
    "# CONFIG_"*) n=${line#\# }; n=${n%% *}; if grep -q "^$n=" "$out/.config"; then echo "STILL ON: $n"; missing=1; fi ;;
  esac
done < "$here/sailfish.config"
[ "${CONFIG_ONLY:-}" ] && exit $missing
m -j"$(nproc)" Image.gz-dtb
