#!/bin/bash
# Applies this port to a synced hybris-18.1 tree.
# Usage: prepare-tree.sh ANDROID_ROOT
set -euo pipefail
port=$(cd "$(dirname "$0")/.." && pwd)
cd "$1"
[ -d kernel/xiaomi/sdm660 ] && [ -d hybris/hybris-boot ] || { echo "Not a synced tree: $1" >&2; exit 1; }
[ ! -e .sailfish-port-applied ] || { echo "The port is already applied to this tree." >&2; exit 1; }

hybris-patches/apply-patches.sh --mb
git -C device/xiaomi/sdm660-common apply "$port/patches/device-xiaomi-sdm660-common.patch"
git -C device/xiaomi/jasmine_sprout apply "$port/patches/device-xiaomi-jasmine_sprout.patch"

# Later lines win in a defconfig, so the Sailfish options override LineageOS's.
cat "$port/kernel/sailfish.config" >> kernel/xiaomi/sdm660/arch/arm64/configs/wayne_defconfig

# The bootloader passes "skip_initramfs", which would start Android from the system
# partition instead of Sailfish's start image. Rename the option so it is ignored.
f=kernel/xiaomi/sdm660/init/initramfs.c
grep -q '__setup("skip_initramfs"' "$f" || { echo "skip_initramfs not found in $f" >&2; exit 1; }
sed -i 's/__setup("skip_initramfs"/__setup("want_initramfs"/' "$f"

# The touch driver rewrites the touch controller's flash 14 s after a start when its
# checksum differs from the built-in file. Never write firmware at start.
f=kernel/xiaomi/sdm660/drivers/input/touchscreen/nvt_touch_d2s/nt36xxx.h
grep -q '^#define BOOT_UPDATE_FIRMWARE 1' "$f" || { echo "Touch update setting not found in $f" >&2; exit 1; }
sed -i 's/^#define BOOT_UPDATE_FIRMWARE 1/#define BOOT_UPDATE_FIRMWARE 0/' "$f"

# This kernel starts a thread for the first text console before threads can be
# started, and crashes at once when CONFIG_VT is on, which Sailfish expects.
git -C kernel/xiaomi/sdm660 apply "$port/patches/kernel-tty-worker.patch"

# A debug file of the DSP driver releases a lock that it never took, so reading it
# crashes the phone.
git -C kernel/xiaomi/sdm660 apply "$port/patches/kernel-adsprpc-debugfs-lock.patch"
git -C kernel/xiaomi/sdm660 apply "$port/patches/kernel-wifi-empty-fragment.patch"

# The media bridge closed the picture queue before the video decoder had stopped, which
# makes Android 11 abort the player at the end of a video.
git -C external/droidmedia apply "$port/patches/droidmedia-stop-order.patch"

# The bootloader hands the start image's patch date to the phone's key storage, which
# stops when it differs from the date of the installed LineageOS (2023-12-25 build).
f=build/make/core/version_defaults.mk
grep -q '^ *PLATFORM_SECURITY_PATCH := ' "$f" || { echo "Patch date not found in $f" >&2; exit 1; }
sed -i 's/^\( *PLATFORM_SECURITY_PATCH := \).*/\12023-12-05/' "$f"

# Insert the phone's partition numbers before the catch-all case.
f=hybris/hybris-boot/fixup-mountpoints
n=$(grep -n '^    \*)' "$f" | tail -1 | cut -d: -f1)
[ -n "$n" ] || { echo "Could not find where to add the partitions in $f" >&2; exit 1; }
sed -i "$((n - 1))r $port/patches/fixup-mountpoints.jasmine_sprout" "$f"
bash -n "$f"

# The phone gets its closed-source drivers from the installed LineageOS 18.1,
# so the build only needs these makefiles to exist.
for d in jasmine_sprout wayne-common sdm660-common; do
  mkdir -p "vendor/xiaomi/$d"
  touch "vendor/xiaomi/$d/BoardConfigVendor.mk" "vendor/xiaomi/$d/$d-vendor.mk"
done

cp "$port/rpm/droid-hal-jasmine_sprout.spec" rpm/
touch .sailfish-port-applied
echo "Port applied."
