#!/bin/bash
# Runs the installer against a pretend phone in a temporary folder, with busybox's tools
# but without bzip2, which TWRP lacks. Covers fresh and repeated installs and failures.
set -euo pipefail
port=$(dirname "$(readlink -f "$0")")/..
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cd "$work"; mkdir bin system zip
for tool in unzip tar df awk sed grep head cmp cat mv rm mkdir touch sync wc ls; do ln -s "$(command -v busybox)" "bin/$tool"; done
cat > bin/getprop <<'P'
#!/bin/sh
case $1 in ro.product.device) echo ${DEVICE:-jasmine_sprout};; ro.boot.slot_suffix) echo ${SLOT:-_a};; esac
P
chmod 755 bin/getprop

make_zip() { # version
    rm -rf system zip/*; mkdir -p system/etc
    echo "ID=sailfishos VERSION=$1" > system/etc/os-release
    head -c 300000 /dev/urandom > system/big
    tar -cjf "zip/Sailfish-$1.tar.bz2" -C system .
    head -c 50000 /dev/urandom > zip/hybris-boot.img
    (cd zip && zip -q "../jolla.zip" *)
    python3 "$port/scripts/repack-image.py" jolla.zip "$1.zip" > /dev/null; rm jolla.zip
    cp zip/hybris-boot.img "$1.boot"; rm zip/*
}
phone() {
    rm -rf phone; mkdir -p phone/data phone/proc phone/dev/block/bootdevice/by-name
    echo "x $work/phone/data ext4 rw" > phone/proc/mounts
    head -c 64000 /dev/zero > phone/dev/block/bootdevice/by-name/boot_a
}
run() { ROOT=$work/phone PATH=$work/bin $(command -v busybox) sh "$port/installer/update-binary" 3 1 "$work/$1" > log 2>&1; }
has() { grep -q "VERSION=$2" "phone/data/.stowaways/$1/etc/os-release"; }
boots() { cmp -s -n 50000 "$1.boot" phone/dev/block/bootdevice/by-name/boot_a; }
ok() { echo "ok   $1"; }

make_zip one; make_zip two
phone
run one.zip; has sailfishos one; boots one; ok "fresh install"
run two.zip; has sailfishos two; has sailfishos.previous one; boots two
cmp -s -n 50000 one.boot phone/data/.stowaways/boot.previous; ok "second install keeps the first"
mkdir -p phone/data/.stowaways/sailfishos.previous/home/user
run one.zip; has sailfishos one; has sailfishos.previous two
[ -d phone/data/.stowaways/home.saved1/user ]; ok "third install keeps the oldest home folder"

phone; run one.zip
head -c 200000 two.zip > cut.zip
! run cut.zip; has sailfishos one; boots one; ok "damaged file changes nothing"
! DEVICE=daisy run two.zip; has sailfishos one; boots one; ok "other phone is refused"
! SLOT=_b run two.zip; has sailfishos one; boots one; ok "slot B is refused"
[ ! -e phone/data/.stowaways/sailfishos.new ]; ok "no leftovers"
