#!/bin/sh
# Copies Qualcomm's 64-bit sound tuning libraries from the phone's own stock Android.
#
# PulseAudio loads the 64-bit audio driver, which needs libacdbloader.so for the tuning
# of the speaker, headset and microphones. LineageOS 18.1 has it in 32 bit only. Stock
# V11.0.28.0 in slot B has the matching 64-bit version. The files can't be part of this
# port, because they belong to Qualcomm.
#
# Slot B is only read. Without these files sound still works, but untuned.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

partition=/dev/mmcblk0p68
target=/usr/libexec/droid-hybris/system/lib64
stock=/run/droid-stock-vendor
new=$target/.speaker-tuning
sums="e73e30784df2a4be40c9cb580b957df6f4668f9ce710569d6a7646c12a17a816  libacdbloader.so
00c07d2ed641caf30c28c1da0cc8ba68f50f40ad51ac9c4944ad79d9ddf9990e  libacdb-fts.so
32714c1379bb6c0a45f5db80536e2cc43346b5500f808e80e2c3ebecd6d26ecf  libacdbrtac.so
090dbcf03c87e75af24c5de3a4757a22173e3ad55d3bcfaf4faac71da23702e5  libadiertac.so
32853b05dbd2b872b736e95247ec3d2a5312523d06411095e9434315985f5ee1  libaudcal.so"

all_there() {
    ( cd "$1" 2>/dev/null && echo "$sums" | sha256sum -c >/dev/null 2>&1 )
}

all_there "$target" && exit 0

loop=
cleanup() {
    umount "$stock" 2>/dev/null
    [ -z "$loop" ] || losetup -d "$loop" 2>/dev/null
    rmdir "$stock" 2>/dev/null
    rm -rf "$new"
}
trap cleanup EXIT

# A read-only loop device and "noload" make sure that nothing is written to slot B,
# not even by the file system's journal.
mkdir -p "$stock"
loop=$(losetup -r -f --show "$partition") || { loop=; echo "Could not open $partition"; exit 0; }
mount -t ext4 -o ro,noload "$loop" "$stock" || { echo "Slot B has no readable driver partition"; exit 0; }

if ! all_there "$stock/lib64"; then
    echo "Slot B does not hold the expected stock Android; sound stays untuned"
    exit 0
fi

mkdir -p "$new"
for file in $(echo "$sums" | sed 's/.* //'); do
    cp "$stock/lib64/$file" "$new/" || exit 1
done
all_there "$new" || { echo "The copies do not match" >&2; exit 1; }
chmod 644 "$new"/*.so
sync
mv -f "$new"/*.so "$target/"
echo "Sound tuning libraries copied from slot B"
