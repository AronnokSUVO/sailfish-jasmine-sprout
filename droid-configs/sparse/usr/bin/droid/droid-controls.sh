#!/bin/sh
# Solid switches and sliders, like those in the top menu, instead of glowing ones.
#
# Changed copies lie over Jolla's files, so the files themselves stay untouched. Only the
# name of the drawn part changes. If an update changes the lines that are needed here,
# the original simply stays visible.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

folder=/usr/lib64/qt5/qml/Sailfish/Silica

for f in AmbienceSwitch AmbienceSliderLine AmbienceSliderKnob; do
    [ -f "$folder/private/$f.qml" ] || { echo "$f.qml is missing" >&2; exit 1; }
done

result=0

# file, then the pairs "id=part" that must each be found exactly once
change() {
    file=$folder/$1
    new=/run/droid-controls-$1
    shift
    grep -q " $file " /proc/mounts && return
    if [ "$(grep -cE '^ *GlassItem \{$' "$file")" = $# ] && awk -v pairs="$*" '
        BEGIN { n = split(pairs, p, " "); for (i = 1; i <= n; i++) { split(p[i], q, "="); part[q[1]] = q[2] } }
        # The files of this folder need the import to find the new parts
        !body && /^import "private"$/ { private = 1 }
        !body && /^[A-Za-z.]+ \{$/ { if (!private) print "import \"private\"\n"; body = 1 }
        held != "" {
            if ($1 != "id:" || !($2 in part)) exit 1
            sub(/GlassItem/, part[$2], held); print held
            delete part[$2]; held = ""; done++
        }
        /^ *GlassItem \{$/ { held = $0; next }
        { print }
        END { exit done != n || held != "" }
    ' "$file" > "$new"; then
        chmod 644 "$new"
        mount --bind "$new" "$file" || result=1
    else
        echo "$file is not the expected one; it stays as it is" >&2
        rm -f "$new"
        result=1
    fi
}

change TextSwitch.qml indicator=AmbienceSwitch
change Switch.qml indicator=AmbienceSwitch
change Slider.qml background=AmbienceSliderLine progressBar=AmbienceSliderLine highlight=AmbienceSliderKnob
exit $result
