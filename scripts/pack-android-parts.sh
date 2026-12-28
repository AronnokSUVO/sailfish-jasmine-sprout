#!/bin/bash
# Packs the parts of a finished Android build that the Sailfish packages need.
# Usage: pack-android-parts.sh ANDROID_ROOT OUTPUT.tar.zst
set -euo pipefail
out=$(readlink -f "$(dirname "$2")")/$(basename "$2")
cd "$1"
product=out/target/product/jasmine_sprout

paths=()
want() {
  local p
  for p in "$@"; do
    if [ -e "$p" ] || [ -L "$p" ]; then paths+=("$p"); else echo "Not in this build: $p"; fi
  done
}

# Sources: headers, small tools and the packaging files
want build device/xiaomi hybris rpm .sailfish-port-applied \
  bionic/libc/include bionic/libc/kernel bionic/libc/private \
  external/droidmedia external/libhybris external/libnfc-nxp external/kernel-headers \
  frameworks/native/libs frameworks/opt/net/wifi/libwifi_hal/include \
  hardware/libhardware hardware/libhardware_legacy \
  system/core system/libbase system/logging system/media system/tools/mkbootimg

# Build results, without the debug symbols and most intermediate files
for p in "$product"/*; do
  case ${p##*/} in obj|obj_arm|symbols|gen|test|testcases|data) ;; *) want "$p" ;; esac
done
want "$product/obj/include" "$product/obj/ROOT" "$product/obj/KERNEL_OBJ/.config" "$product/obj/KERNEL_OBJ/include/config/kernel.release" \
  out/soong/.intermediates/art/build/apex/com.android.runtime.release/android_common_com.android.runtime.release/image.apex

tar --exclude=.git -cf - "${paths[@]}" | zstd -q -T0 -10 -f -o "$out"
ls -lh "$out"

# Fail now, not in the next stage, if something essential is missing.
missing=0
for p in "$product/hybris-boot.img" "$product/kernel" "$product/system/bin/init" "$product/system/bin/updater" \
  "$product/hybris-updater-script" "$product/hybris-updater-unpack.sh" "$product/system/lib64/libdroidmedia.so" \
  "$product/system/lib64/libminisf.so" "$product/system/bin/minimediaservice" "$product/system/bin/minisfservice" \
  "$product/obj/KERNEL_OBJ/.config" "$product/obj/KERNEL_OBJ/include/config/kernel.release"; do
  [ -e "$p" ] || { echo "Missing: $p" >&2; missing=1; }
done
exit $missing
