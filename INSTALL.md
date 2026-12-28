# Install Sailfish OS on the Mi A2

Not run yet. **This erases the phone.** Only for Xiaomi Mi A2 (`jasmine_sprout`), bootloader unlocked, slot A active. Flash nothing without Shuvo's explicit approval.

## Files
| File | From |
| --- | --- |
| `system.img`, `vendor.img` | The LineageOS zip in DECISIONS.md 10, unpacked with `scripts/check-android-base.py ZIP OUT system vendor` |
| `sailfishos-jasmine_sprout-release-5.2.0.23.zip` | The `sailfish-image` download of a `Build Sailfish image` run whose `Check the image` run passed. Compare it with `SHA256SUMS` |
| TWRP image | Only started, never flashed |

Do not install the LineageOS zip itself in TWRP: phones with two slots install it to the slot that is not in use, and this port needs it in slot A.

## Before
1. The way back is ready: the partition backup matches its checksums, and stock `system` and `vendor` (V11.0.28.0) are unpacked from the stock firmware and checked. The partition backup does not contain those two.
2. Android (`adb shell getprop ro.product.device`) says `jasmine_sprout`. The bootloader (`fastboot getvar product`) says `jasmine`, `current-slot` says `a` and `unlocked` says `yes`. Only one phone is attached.
3. `system_a` is at least 3,221,225,472 bytes and `vendor_a` at least 2,147,483,648 bytes.

## Steps
1. `fastboot flash system_a system.img`
2. `fastboot flash vendor_a vendor.img`
3. `fastboot boot twrp.img`
4. `adb shell twrp format data`, then check that `/data` is mounted as ext4.
5. `adb shell twrp sideload`, then `adb sideload sailfishos-jasmine_sprout-release-5.2.0.23.zip`. It writes `boot_a` and unpacks Sailfish to `/data/.stowaways/sailfishos`. **In TWRP 3.7.0_9-0 the installer crashes although sideload reports success (KNOWN_ISSUES.md 15). Until that is fixed, unpack the root file system by hand and check every entry.**
6. Before restarting, compare `boot_a` with `hybris-boot.img` from the zip, and check that `/data/.stowaways/sailfishos/etc/os-release` says 5.2.0.23.
7. Restart. Watch for the USB network connection on the Mac. If the start stops early, `telnet 192.168.2.15 2323` (or port 23) gives the log.
8. When Sailfish is running: `devel-su mi-a2-hardware-test`, then `--hands`.

No bootloader or modem partition is written. Slot B is not touched.

## Way back to stock Android
1. Hold power and volume down until fastboot appears.
2. Flash `boot_a` from the backup, and `system_a` and `vendor_a` from the unpacked stock firmware.
3. `fastboot boot twrp.img`, then `adb shell twrp format data`, and restart.

Android then starts as a new phone. The photos and files that were copied to the Mac can be copied back. Never flash older bootloader or modem firmware (rollback index 1).
