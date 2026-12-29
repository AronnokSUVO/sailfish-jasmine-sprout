#!/bin/sh
# Shows battery, Wi-Fi and Bluetooth in one style and in the colours of the ambience,
# the battery on the right of the status bar, the clock's digits as high as the icons,
# and the mobile network only while a SIM card is in the phone.
#
# A changed copy lies over Jolla's StatusArea.qml, so the file itself stays untouched.
# If an update changes the lines that are needed here, the original simply stays visible.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

folder=/usr/share/lipstick-jolla-home-qt5/statusarea
file=$folder/StatusArea.qml
new=/run/droid-status-area.qml

grep -q " $file " /proc/mounts && exit 0
for f in "$file" "$folder/AmbienceBattery.qml" "$folder/AmbienceWifi.qml" \
         "$folder/AmbienceBluetooth.qml"; do
    [ -f "$f" ] || { echo "$f is missing" >&2; exit 1; }
done

stop() {
    echo "StatusArea.qml is not the expected one ($1); the status bar stays as it is" >&2
    rm -f "$new"
    exit 1
}

battery='            BatteryStatusIndicator {'
network='                visible: Desktop.simManager.enabledModems.length > 0 || flightModeStatusIndicator.offline'
modem='                                visible: Desktop.showDualSim || Desktop.simManager.activeModem === modemPath'
bluetooth='            BluetoothStatusIndicator {'
connection='            ConnectionStatusIndicator {'
clock='                font { pixelSize: Theme.fontSizeMedium; family: Theme.fontFamilyHeading }'

for line in "$battery" "$bluetooth" "$connection" "$network" "$modem" "$clock"; do
    [ "$(grep -cxF "$line" "$file")" = 1 ] || stop "$line"
done
block=$(sed -n "/^$battery\$/,/^            }\$/p" "$file")
[ "$block" = "$battery
                id: batteryStatusIndicator

                color: statusArea.color
                usbPreparingMode: usbModeSelector.preparingMode != \"\"
            }" ] || stop "battery"

# simCount counts the SIM cards that are in the phone. It is named first in the second
# line so that the line is worked out again when a card is put in or taken out.
awk -v battery="$battery" -v network="$network" -v modem="$modem" \
    -v bluetooth="$bluetooth" -v connection="$connection" -v clock="$clock" '
    $0 == clock {
        print "                font { pixelSize: Math.round(Theme.fontSizeMedium * 0.96); family: Theme.fontFamilyHeading }"
        print "                // The middle of the digits is a little below the middle of the text"
        print "                y: -Math.round(Theme.pixelRatio)"
        next
    }
    $0 == battery { skip = 1 }
    skip { if ($0 == "            }") skip = 0; next }
    $0 == bluetooth {
        print "            AmbienceBluetooth {"
        print "                color: statusArea.color"
        next
    }
    $0 == connection {
        print "            AmbienceWifi {"
        print "                id: ambienceWifi"
        print ""
        print "                anchors.verticalCenter: parent.verticalCenter"
        print "                color: statusArea.color"
        print "                updatesEnabled: statusArea.recentlyOnDisplay"
        print "            }"
        print
        print "                visible: !ambienceWifi.shown && width > 0"
        next
    }
    $0 == network {
        print "                visible: Desktop.simManager.simCount > 0 || flightModeStatusIndicator.offline"
        right = 1; next
    }
    $0 == modem {
        print "                                visible: Desktop.simManager.simCount > 0"
        print "                                         && Desktop.simManager.modemHasPresentSim(modemPath)"
        print "                                         && (Desktop.showDualSim || Desktop.simManager.activeModem === modemPath)"
        next
    }
    right && $0 == "        }" {
        print "            AmbienceBattery {"
        print "                id: batteryStatusIndicator"
        print ""
        print "                anchors.verticalCenter: parent.verticalCenter"
        print "                color: statusArea.color"
        print "            }"
        right = 0; added = 1
    }
    { print }
    END { exit !added }
' "$file" > "$new" || stop "right side"

# 6 lines out, 2 changed into 4, 6 new ones; 1 more for Bluetooth and
# 8 more for Wi-Fi and 2 for the clock: 13 more than before
[ $(wc -l < "$new") -eq $(($(wc -l < "$file") + 13)) ] || stop "number of lines"
chmod 644 "$new"
mount --bind "$new" "$file"
