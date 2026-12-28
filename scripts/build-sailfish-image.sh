#!/bin/bash
# Makes the installable image: Jolla's packages and the Mi A2 ones, in one zip for TWRP.
# Runs inside the Platform SDK, on the unpacked image-input.tar from build-sailfish-packages.sh.
# Usage: build-sailfish-image.sh ANDROID_ROOT
# The finished image ends up in ANDROID_ROOT/image.
set -euo pipefail
port=$(dirname "$(readlink -f "$0")")/..
export ANDROID_ROOT=$(readlink -f "$1")
export VENDOR=xiaomi DEVICE=jasmine_sprout HABUILD_DEVICE=jasmine_sprout PORT_ARCH=aarch64
export RELEASE=${SAILFISH_VERSION:-5.2.0.23} EXTRA_NAME=
cd "$ANDROID_ROOT"

rpm/dhd/helpers/build_packages.sh --mic
zip=$(ls -t SailfishOS*-$DEVICE/*.zip | head -1)
unzip -tq "$zip"
unzip -p "$zip" META-INF/com/google/android/updater-script > /tmp/updater-script
grep -q 'jasmine_sprout' /tmp/updater-script && ! grep -q '%[A-Z_]*%' /tmp/updater-script ||
  { echo "The installer script is not complete." >&2; exit 1; }
# Android's installer program crashes in TWRP on this phone, so use our own script.
mkdir -p /tmp/installer/META-INF/com/google/android
cp "$port/installer/update-binary" /tmp/installer/META-INF/com/google/android/
zip=$(readlink -f "$zip")
(cd /tmp/installer && zip "$zip" META-INF/com/google/android/update-binary)
zip -d "$zip" META-INF/com/google/android/updater-script updater-unpack.sh
unzip -tq "$zip"
# The image tool runs as root
sudo chown -R "$(id -u):$(id -g)" SailfishOS*-$DEVICE
mkdir -p image
mv "$zip" SailfishOS*-$DEVICE/*.packages image/
cd image && sha256sum *.zip | tee SHA256SUMS && ls -lh
