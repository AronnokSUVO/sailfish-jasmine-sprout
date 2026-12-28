# Architecture

| Layer | Component | Source |
| --- | --- | --- |
| Apps | Native Qt/QML and RPM apps; Android apps in a Waydroid container later | Jolla, community, Waydroid |
| Interface | Lipstick, Silica (Sailfish's own) | Jolla release packages |
| Services | systemd, ConnMan, oFono, BlueZ, PulseAudio, sensorfw, MCE | Jolla release packages |
| Mi A2 adaptation | `droid-config`, `droid-hal`, `droid-hal-version` | This repository |
| Bridge | libhybris, droidmedia, binder plugins | mer-hybris, sailfishos |
| Android hardware services | LineageOS 18.1 (Android 11) `/vendor` and a minimal `/system` | Installed LineageOS 18.1 |
| Kernel | Linux 4.4.302, LineageOS `lineage-18.1`, plus `kernel/sailfish.config` | This repository |
| Firmware | Modem, bootloader, DSP from stock V11.0.28.0 | Phone, unchanged |

## Storage (planned, not tested)

- The phone has two system slots. The boot scripts use fixed partition numbers, all for **slot A**.
- LineageOS 18.1 goes in slot A. Sailfish lives in `/data/.stowaways/sailfishos`, and its boot image in `boot_a`.
- User data is not encrypted at first, because the Android file encryption is turned off for the port.

## Roadmap

1. **Android parts:** hosted build of the boot image and Android libraries.
2. **Sailfish image:** build packages with the Platform SDK, then the installable image.
3. **Boot:** verified backup, Shuvo's approval, first start, access over USB, then display and touch.
4. **Core phone:** Wi-Fi, sound, calls, SMS, mobile data, charging, suspend.
5. **Remaining hardware:** Bluetooth, camera, video, GPS, sensors, fingerprint.
6. **Daily use:** battery and heat tuning, Waydroid, updates.
7. **Design:** theme and gestures, using Sailfish's own interface.

Each stage ends with entries in TEST_RESULTS.md. The next one starts only when the previous one's essentials work.
