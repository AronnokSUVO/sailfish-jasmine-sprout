#!/bin/sh
# Runs Android's fast charging service only while a cable is plugged in.
#
# The service has nothing to do without a charger, but it listens to every change of the
# battery and so keeps interrupting the phone's sleep. Called at the start and by udev
# when the USB power changes; does nothing if the service is already as it should be.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

service=vendor.hvdcp_opti
cable=/sys/class/power_supply/usb/present

[ -r "$cable" ] || exit 0
state=$(getprop "init.svc.$service")

case "$(cat "$cable"):$state" in
    1:stopped) setprop ctl.start "$service" ;;
    0:running) setprop ctl.stop "$service" ;;
esac
