#!/bin/sh
# Lets the phone sleep when it was started without a USB cable.
#
# The USB controller comes up as if a cable were plugged in and only notices the truth
# when one is really unplugged. Until then it stays switched on and keeps the whole phone
# out of deep sleep. Plugging in a cable later sets it to work as usual.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

mode=/sys/devices/soc/a800000.ssusb/mode
cable=/sys/class/power_supply/usb/present

[ -w "$mode" ] && [ -r "$cable" ] || exit 0

# The charger chip needs a moment after the start; twice the same answer counts
sleep 5
[ "$(cat "$cable")" = 0 ] || exit 0
sleep 2
if [ "$(cat "$cable")" = 0 ] && [ "$(cat "$mode")" = peripheral ]; then
    echo none > "$mode"
    echo "No cable: USB controller released"
fi
exit 0
