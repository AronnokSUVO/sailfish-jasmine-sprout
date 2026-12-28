#!/bin/sh
# Raises the microphone level for video recordings by 18 dB.
#
# A normal voice peaked at -32 dBFS in the phone's own videos, and at -18 dBFS with this.
# Only the "camcorder-mic" path changes; calls and headsets keep their levels.
# 84 is 0 dB and one step is 1 dB.
#
# The changed copy lies over the vendor file, so nothing is written to /vendor.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

list=/vendor/etc/mixer_paths.xml
new=/run/droid-mixer-paths.xml
line='        <ctl name="DEC1 Volume" value="102" />'

grep -q " $list " /proc/mounts && exit 0
[ -f "$list" ] || { echo "$list is missing" >&2; exit 1; }

sed "/<path name=\"camcorder-mic\">/,/<\/path>/ s|<path name=\"handset-mic\" */>|&\n$line|" "$list" > "$new" || exit 1
# Exactly this one line must be new, and everything else unchanged
if [ "$(grep -cxF "$line" "$new")" != "$(($(grep -cxF "$line" "$list") + 1))" ] ||
   ! sed "/<path name=\"camcorder-mic\">/,/<\/path>/ { /\"DEC1 Volume\"/d; }" "$new" | cmp -s - "$list"; then
    echo "The list of sound paths is not the expected one; the level stays as it is" >&2
    rm -f "$new"
    exit 1
fi
chmod 644 "$new"
mount --bind "$new" "$list"
