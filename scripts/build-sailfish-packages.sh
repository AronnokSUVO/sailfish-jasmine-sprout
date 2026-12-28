#!/bin/bash
# Builds the Mi A2 packages. Runs inside the Platform SDK, on unpacked Android parts.
# Usage: build-sailfish-packages.sh ANDROID_ROOT
# Finished packages end up in ANDROID_ROOT/droid-local-repo/jasmine_sprout.
set -euo pipefail
port=$(cd "$(dirname "$0")/.." && pwd)
export ANDROID_ROOT=$(readlink -f "$1")
export VENDOR=xiaomi DEVICE=jasmine_sprout HABUILD_DEVICE=jasmine_sprout PORT_ARCH=aarch64
export RELEASE=${SAILFISH_VERSION:-5.2.0.23}
target=$VENDOR-$DEVICE-$PORT_ARCH
cd "$ANDROID_ROOT"

# clone NAME URL COMMIT FOLDER: full history, because package versions come from tags
clone() {
  [ -d "$4/.git" ] && return
  rm -rf "$4"
  git clone -q "$2" "$4"
  git -C "$4" checkout -q "$3"
  git -C "$4" submodule -q update --init --recursive
  echo "$1 $(git -C "$4" describe --tags --always)"
}
build() { echo "== build_packages.sh $*"; rpm/dhd/helpers/build_packages.sh "$@"; }

mkdir -p hybris/mw hybris/droid-configs hybris/droid-hal-version-$DEVICE
cp "$port/rpm/droid-hal-$DEVICE.spec" rpm/
cp -r "$port"/droid-configs/. hybris/droid-configs/
cp -r "$port"/hal-version/. hybris/droid-hal-version-$DEVICE/
while read -r name url commit folder _; do
  case $name in ''|'#'*) continue ;; esac
  clone "$name" "$url" "$commit" "$folder"
done < "$port/scripts/sailfish-sources.list"

sdk-assistant --non-interactive maintain "$target" zypper -n ref

build --offline --droid-hal
build --offline --configs
while read -r -u 3 name url commit folder specs; do
  case $folder in hybris/mw/*|external/libhybris) ;; *) continue ;; esac
  # Built by the --configs step, and after droidmedia, respectively
  case $name in community-adaptation|gst-droid) continue ;; esac
  build --offline --mw="$url" ${specs:+--spec "$specs"}
done 3< <(grep -v '^#' "$port/scripts/sailfish-sources.list")
build --offline --gg
build --offline --mw=https://github.com/sailfishos/gst-droid
build --offline --version

ls -1 droid-local-repo/$DEVICE/*.rpm
