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

# file, the number of measures that differ for light ambiences because a glow is wider
# there (a solid line would stick out behind the knob), then the pairs "id=part" that must each be found exactly once
change() {
    file=$folder/$1
    new=/run/droid-controls-$1
    glow=$2
    shift 2
    grep -q " $file " /proc/mounts && return
    if [ "$(grep -cE '^ *GlassItem \{$' "$file")" = $# ] && awk -v pairs="$*" -v glow="$glow" '
        BEGIN { n = split(pairs, p, " "); for (i = 1; i <= n; i++) { split(p[i], q, "="); part[q[1]] = q[2] } }
        # The files of this folder need the import to find the new parts
        !body && /^import "private"$/ { private = 1 }
        !body && /^[A-Za-z.]+ \{$/ { if (!private) print "import \"private\"\n"; body = 1 }
        held != "" {
            if ($1 != "id:" || !($2 in part)) exit 1
            sub(/GlassItem/, part[$2], held); print held
            delete part[$2]; held = ""; done++
        }
        glow {
            edited += sub(/\(slider\.colorScheme === Theme\.LightOnDark \? 1 : 2\) \* /, "")
            edited += sub(/\(slider\.colorScheme === Theme\.DarkOnLight \? 1\.0 : 0\.5\)/, "0.5")
        }
        /^ *GlassItem \{$/ { held = $0; next }
        { print }
        END { exit done != n || held != "" || edited + 0 != glow }
    ' "$file" > "$new"; then
        chmod 644 "$new"
        mount --bind "$new" "$file" || result=1
    else
        echo "$file is not the expected one; it stays as it is" >&2
        rm -f "$new"
        result=1
    fi
}

change TextSwitch.qml 0 indicator=AmbienceSwitch
change Switch.qml 0 indicator=AmbienceSwitch
change Slider.qml 2 background=AmbienceSliderLine progressBar=AmbienceSliderLine highlight=AmbienceSliderKnob
exit $result
