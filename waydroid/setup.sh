#!/bin/sh
# Android apps in Sailfish OS on the Mi A2 (jasmine_sprout), with Waydroid. See waydroid/README.md.
#   devel-su sh setup.sh check      only look, change nothing
#   devel-su sh setup.sh install    packages, Android 11 files, settings
#   devel-su sh setup.sh remove     take it all out again; Android apps and their data stay
# Does not touch the kernel or any partition.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
IMAGES=/etc/waydroid-extra/images     # Waydroid prefers this folder and then never downloads other versions
STATE=/var/lib/droid-waydroid
FIXUP=/usr/libexec/droid-waydroid-fixup
SESSION=/usr/libexec/droid-waydroid-session
NETWORK=/usr/libexec/droid-waydroid-network
OPEN=/usr/libexec/droid-android-open
TOPMENU=/usr/libexec/droid-android-topmenu
SWITCH=/usr/share/jolla-settings/pages/droid-android/EnableSwitch.qml
ENTRY=/usr/share/jolla-settings/entries/droid-android.json
VIBRATOR=/etc/systemd/system/droid-waydroid-vibrator.service
DROPIN=/etc/systemd/system/waydroid-container.service.d/10-jasmine_sprout.conf
PACKAGES="waydroid waydroid-settings waydroid-gbinder-config-hybris"
REPO=sailfishos-chum
SF=https://downloads.sourceforge.net/project/waydroid/images
# With Google Play: Shuvo uses Chrome, Gmail, Photos and Drive.
# Android 11 to match the phone's Android 11 drivers. Android 13 images expect a newer kernel than 4.4.
SYSTEM_URL=$SF/system/lineage/waydroid_arm64/lineage-18.1-20250628-GAPPS-waydroid_arm64-system.zip
SYSTEM_SHA=7bd5894ffe8a0c20fe6cfdf139d2b0da9ee462ece2b92ede58d67a31725bdc83
VENDOR_URL=$SF/vendor/waydroid_arm64/lineage-18.1-20260402-HALIUM_11-waydroid_arm64-vendor.zip
VENDOR_SHA=5b48a2771e77ff9085862f58b5c9d852d439d5e57dd38ea33b58381c2b14ca48

die() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run as root (devel-su)"

topmenu() {  # topmenu add|remove, as the phone's user
    su defaultuser -c "XDG_RUNTIME_DIR=/run/user/100000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/100000/dbus/user_bus_socket $TOPMENU $1"
}

check() {
    for n in puddlejumper vndpuddlejumper hwpuddlejumper hwbinder ashmem ion; do
        [ -e "/dev/$n" ] || die "/dev/$n is missing"
    done
    command -v python3 >/dev/null && command -v nsenter >/dev/null || die "python3 or nsenter is missing"
    [ "$(getprop ro.vndk.version)" = 30 ] || die "the Android base is not Android 11"
    free=$(df -Pk /etc | awk 'NR==2 {print $4}')
    [ "$free" -gt 6000000 ] || die "less than 6 GB free"
    release=$(ssu re | sed -n 's/.*: *//p' | cut -d. -f1,2)
    REPO_URL="https://repo.sailfishos.org/obs/sailfishos:/chum/${release}_aarch64/"
    curl -fsSL -o /dev/null "${REPO_URL}repodata/repomd.xml" || die "no community packages for Sailfish $release at $REPO_URL"
    echo "OK: binder, Android 11 base, $((free / 1048576)) GB free, packages for Sailfish $release"
}

get() {  # get URL SHA256 FILE_INSIDE
    [ -f "$IMAGES/$3" ] && return 0
    part=$IMAGES/$3.zip.part
    echo "Downloading ${1##*/}"
    curl -fL -C - --retry 3 -o "$part" "$1"
    echo "$2  $part" | sha256sum -c - >/dev/null || { rm -f "$part"; die "wrong checksum: ${1##*/}"; }
    python3 - "$part" "$3" "$IMAGES" <<'P'
import os, shutil, sys, zipfile
part, name, folder = sys.argv[1:]
tmp = os.path.join(folder, name + ".new")
with zipfile.ZipFile(part) as z, z.open(name) as src, open(tmp, "wb") as dst:
    shutil.copyfileobj(src, dst, 1 << 20)
os.rename(tmp, os.path.join(folder, name))
P
    rm -f "$part"
}

install_all() {
    check
    mkdir -p "$STATE" "$IMAGES"
    [ -f "$STATE/packages.before" ] || rpm -qa | sort > "$STATE/packages.before"
    get "$SYSTEM_URL" "$SYSTEM_SHA" system.img
    get "$VENDOR_URL" "$VENDOR_SHA" vendor.img
    if ! ssu lr | grep -q "$REPO"; then
        ssu ar "$REPO" "$REPO_URL"
        touch "$STATE/repo.added"
    fi
    command -v zypper >/dev/null || pkcon -y install zypper
    zypper -n --gpg-auto-import-keys refresh "$REPO"
    # shellcheck disable=SC2086
    zypper -n install $PACKAGES
    # These packages switch on their own services. Waydroid starts what it needs itself, and a running
    # dnsmasq holds the port that Android's network needs.
    for p in dnsmasq lxc; do
        grep -q "^$p-[0-9]" "$STATE/packages.before" && continue
        case $p in
            dnsmasq) systemctl disable --now dnsmasq ;;
            lxc) systemctl disable --now lxc lxc-net lxc-monitord ;;
        esac
    done
    # The community repository also has newer copies of system packages: leave it off for updates.
    ssu dr "$REPO"
    rpm -qa | sort > "$STATE/packages.after"
    install -D -m755 "$HERE/droid-waydroid-fixup" "$FIXUP"
    install -D -m755 "$HERE/droid-waydroid-session" "$SESSION"
    install -D -m755 "$HERE/droid-waydroid-network" "$NETWORK"
    install -D -m755 "$HERE/droid-android-open" "$OPEN"
    install -D -m755 "$HERE/droid-android-topmenu" "$TOPMENU"
    install -D -m644 "$HERE/topmenu/EnableSwitch.qml" "$SWITCH"
    install -D -m644 "$HERE/topmenu/droid-android.json" "$ENTRY"
    topmenu add || echo "Android's button was not added to the top menu"
    for size in 86 108 128 172 256; do
        install -D -m644 "$HERE/icons/waydroid-$size.png" "/usr/share/icons/hicolor/${size}x$size/apps/waydroid.png"
    done
    install -D -m644 "$HERE/droid-waydroid-vibrator.service" "$VIBRATOR"
    mkdir -p "${DROPIN%/*}"
    printf '[Service]\nExecStartPre=%s\n' "$FIXUP" > "$DROPIN"
    systemctl daemon-reload
    "$FIXUP"
    waydroid init -f
    # Sailfish sends touch only to a window's main surface, so Android must draw there and not on a second one.
    python3 - <<'P'
import configparser
path = "/var/lib/waydroid/waydroid.cfg"
cfg = configparser.ConfigParser(interpolation=None)
cfg.optionxform = str
cfg.read(path)
if not cfg.has_section("properties"):
    cfg.add_section("properties")
cfg["properties"]["persist.waydroid.no_background_subsurface"] = "true"
with open(path, "w") as f:
    cfg.write(f)
P
    waydroid upgrade --offline
    grep -qx 'persist.waydroid.no_background_subsurface=true' /var/lib/waydroid/waydroid_base.prop || die "the touch setting is missing"
    "$FIXUP"
    grep -q '^vendor_type = HALIUM_11$' /var/lib/waydroid/waydroid.cfg || die "Waydroid did not choose the Android 11 drivers"
    grep -q '^lxc.mount.entry = /sys/kernel/debug ' /var/lib/waydroid/lxc/waydroid/config_nodes && die "debugfs is still shared"
    systemctl restart waydroid-container
    systemctl is-active waydroid-container
    echo "Installed. New or changed packages:"
    comm -13 "$STATE/packages.before" "$STATE/packages.after"
}

remove_all() {
    systemctl disable --now waydroid-container 2>/dev/null || true
    [ -f "$STATE/packages.before" ] || die "no record of an installation"
    [ ! -x "$TOPMENU" ] || topmenu remove || echo "Android's button is still in the top menu"
    # Remove only packages that this installation added, never ones that were only updated.
    rpm -qa --qf '%{NAME}\n' | sort -u > "$STATE/names.now"
    sed 's/-[^-]*-[^-]*$//' "$STATE/packages.before" | sort -u > "$STATE/names.before"
    sed 's/-[^-]*-[^-]*$//' "$STATE/packages.after" 2>/dev/null | sort -u > "$STATE/names.after"
    added=$(comm -13 "$STATE/names.before" "$STATE/names.after" | comm -12 - "$STATE/names.now")
    # shellcheck disable=SC2086
    [ -z "$added" ] || rpm -e $added
    [ ! -f "$STATE/repo.added" ] || ssu rr "$REPO"
    rm -f "$DROPIN" "$FIXUP" "$SESSION" "$NETWORK" "$OPEN" "$TOPMENU" "$SWITCH" "$ENTRY" "$VIBRATOR" "$IMAGES/system.img" "$IMAGES/vendor.img"
    for size in 86 108 128 172 256; do rm -f "/usr/share/icons/hicolor/${size}x$size/apps/waydroid.png"; done
    rmdir "${SWITCH%/*}" "${DROPIN%/*}" "$IMAGES" "${IMAGES%/*}" 2>/dev/null || true
    systemctl daemon-reload
    rm -rf "$STATE"
    echo "Removed. Android apps' data is still in /home/defaultuser/.local/share/waydroid"
}

case "${1:-}" in
    check) check ;;
    install) install_all ;;
    remove) remove_all ;;
    *) die "use: setup.sh check | install | remove" ;;
esac
