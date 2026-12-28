#!/bin/sh
# Called by bluebinder after it connects to Android's Bluetooth service. It saves the phone's
# Bluetooth address for BlueZ. This phone has no Android property that names the address, and
# bluebinder stops if no address file exists.
sys=${1:-/sys/class/bluetooth/hci0/address}
file=${2:-/var/lib/bluetooth/board-address}
valid() { echo "$1" | grep -qiE '^([0-9a-f]{2}:){5}[0-9a-f]{2}$' && [ "$1" != 00:00:00:00:00:00 ]; }

mkdir -p "$(dirname "$file")"

# The real address, which Android's service gives the Bluetooth chip.
# It is only there once the chip has started, so wait a little.
for i in 1 2 3 4; do
    address=$(cat "$sys" 2>/dev/null)
    if valid "$address"; then
        echo "$address" > "$file"
        chmod 644 "$file"
        exit 0
    fi
    [ "$i" = 4 ] || sleep 1
done

# Bluetooth may be switched off. Keep the address from an earlier start.
valid "$(cat "$file" 2>/dev/null)" && exit 0

# First start with Bluetooth off: use a private address that stays the same on this phone.
# The real one replaces it at a later start with Bluetooth on.
id=$(cat "${3:-/etc/machine-id}" | md5sum | cut -c1-10)
echo "02:$(echo "$id" | sed 's/../&:/g; s/:$//')" | tr a-f A-F > "$file"
chmod 644 "$file"
