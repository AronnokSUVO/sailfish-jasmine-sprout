#!/bin/bash
# Installs Jolla's Platform SDK with the aarch64 build target on x86-64 Linux, then tests the compiler.
# Usage: install-sailfish-sdk.sh   (settings: SAILFISH_VERSION, SDK_INSTALLER, PLATFORM_SDK_ROOT)
set -euo pipefail
version=${SAILFISH_VERSION:-5.2.0.23}
root=${PLATFORM_SDK_ROOT:-/srv/sailfishos}
base=https://releases.sailfishos.org/sdk
vendor=xiaomi device=jasmine_sprout arch=aarch64

chroot_url=${SDK_INSTALLER:-}
if [ -z "$chroot_url" ]; then
  # The SDK installers sit in numbered folders, so look for the newest one that has this version.
  name=Sailfish_OS-$version-Platform_SDK_Chroot-i486.tar.bz2
  for n in $(curl -fsSL "$base/installers/" | grep -oE 'href="[0-9][0-9.]*/?"' | tr -dc '0-9.\n' | sort -Vr); do
    if curl -fsIL "$base/installers/$n/$name" >/dev/null 2>&1; then
      chroot_url=$base/installers/$n/$name
      break
    fi
  done
fi
[ -n "$chroot_url" ] || { echo "No Platform SDK found for Sailfish $version. Set SDK_INSTALLER to its address." >&2; exit 1; }
echo "Platform SDK: $chroot_url"

tooling=$base/targets/Sailfish_OS-$version-Sailfish_SDK_Tooling-i486.tar.7z
target=$base/targets/Sailfish_OS-$version-Sailfish_SDK_Target-$arch.tar.7z
for u in "$tooling" "$target"; do
  curl -fsIL "$u" >/dev/null || { echo "Not found: $u" >&2; exit 1; }
done

sudo mkdir -p "$root/sdks/sfossdk"
curl -fsSL "$chroot_url" | sudo tar --numeric-owner -p -xj -C "$root/sdks/sfossdk"

cat > ~/.mersdkuprc <<RC
export VENDOR=$vendor DEVICE=$device PORT_ARCH=$arch
RC

sdk() { "$root/sdks/sfossdk/sdk-chroot" "$@"; }
sdk sdk-assistant --non-interactive tooling create "SailfishOS-$version" "$tooling"
sdk sdk-assistant --non-interactive target create "$vendor-$device-$arch" "$target"
sdk sb2-config -l

cd ~
printf '#include <stdio.h>\nint main(void) { puts("ok"); return 0; }\n' > ~/sdk-test.c
sdk sb2 -t "$vendor-$device-$arch" gcc sdk-test.c -o sdk-test
file ~/sdk-test
file ~/sdk-test | grep -q 'ARM aarch64' || { echo "The compiler did not make an aarch64 program." >&2; exit 1; }
sdk sb2 -t "$vendor-$device-$arch" ./sdk-test
echo "The SDK works."
