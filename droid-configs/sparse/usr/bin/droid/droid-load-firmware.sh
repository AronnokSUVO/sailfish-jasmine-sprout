#!/bin/sh
# Gives the kernel the firmware files it asks for. udev runs this for every request,
# see 998-droid-system.rules.
#
# Replaces the shared version, which looks only once. On this phone the speaker
# amplifier asks for tas2557_uCDSP.bin half a second before /vendor is mounted, is told
# that there is no such file, and stays silent until the next start.

FIRMWARE_FOLDERS="/system/etc/firmware /odm/firmware /vendor/firmware /firmware/image /vendor/firmware_mnt/image"

log() {
    logger -p daemon.info -t firmware "$@"
}

find_firmware() {
    for folder in $FIRMWARE_FOLDERS; do
        if [ -e "$folder/$FIRMWARE" ]; then
            file=$folder/$FIRMWARE
            return 0
        fi
    done
    return 1
}

request=/sys$DEVPATH
if [ ! -e "$request/loading" ]; then
    log "Failed to find $request/loading, could not load $FIRMWARE."
    exit 1
fi

# Wait up to 5 s, but only while /vendor is not mounted yet
tries=50
until find_firmware; do
    if grep -q ' /vendor ' /proc/mounts; then
        # It may have been mounted just after the search
        find_firmware && break
        tries=0
    fi
    if [ "$tries" -le 0 ]; then
        log "Failed to find firmware $FIRMWARE for $DEVPATH"
        echo -1 > "$request/loading"
        exit 1
    fi
    tries=$((tries - 1))
    sleep 0.1
done

log "Loading firmware $file"
echo 1 > "$request/loading"
cat "$file" > "$request/data"
echo 0 > "$request/loading"
log "Loaded firmware $FIRMWARE"
