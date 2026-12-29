#!/bin/sh
# Raises the microphone level for video recordings by 18 dB.
#
# A normal voice peaked at -32 dBFS in the phone's own videos, and at -18 dBFS with this.
# Recordings use both microphones ("speaker-stereo-dmic-ef"). "camcorder-mic" is the way
# with one microphone. Calls and headsets keep their levels.
# 84 is 0 dB and one step is 1 dB.
#
# The changed copy lies over the vendor file, so nothing is written to /vendor.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

list=/vendor/etc/mixer_paths.xml
new=/run/droid-mixer-paths.xml
one='        <ctl name="DEC1 Volume" value="102" />'
two='        <ctl name="DEC2 Volume" value="102" />'

grep -q " $list " /proc/mounts && exit 0
[ -f "$list" ] || { echo "$list is missing" >&2; exit 1; }

# In each of the two paths the new lines follow the line that switches the microphones on
awk -v one="$one" -v two="$two" '
    { print }
    /<path name="camcorder-mic">/ { path = 1 }
    /<path name="speaker-stereo-dmic-ef">/ { path = 2 }
    path == 1 && /<path name="handset-mic" *\/>/ { print one; done1++ }
    path == 2 && /<path name="speaker-dmic-endfire" *\/>/ { print one; print two; done2++ }
    /<\/path>/ { path = 0 }
    END { exit !(done1 == 1 && done2 == 1) }
' "$list" > "$new" ||
{
    echo "The list of sound paths is not the expected one; the level stays as it is" >&2
    rm -f "$new"
    exit 1
}
chmod 644 "$new"
mount --bind "$new" "$list"
