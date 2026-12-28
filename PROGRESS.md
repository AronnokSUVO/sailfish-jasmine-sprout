# Progress

Last session: 2026-12-28

## Done
- Compared existing ports and chose the Android and kernel base (DECISIONS.md)
- Read hardware and driver details from the stock firmware (HARDWARE_STATUS.md)
- Backup and restore guide, and backup script
- Kernel options written; kernel compiles
- Mi A2 packages, device patches and hosted build written
- Android parts build on GitHub; Sailfish SDK 5.2.0.23 works there
- Full check of the port before building: boot chain, packages, kernel, hardware settings (DECISIONS.md 7 to 10)
- LineageOS 18.1 base file chosen and checked
- Android base written to slot A and Sailfish installed by hand, with Shuvo's approval; stock Android stays on slot B
- Sailfish 5.2.0.23 starts from the phone's own storage (stage 1: first of ten starts)

## Waiting on Shuvo
- An OK for each restart while testing, and a new yes for every write to `boot_a`

## Next
1. Prove and fix the key storage crash (KNOWN_ISSUES.md 20), then the fingerprint bridge (21)
2. Test sound, Bluetooth, GPS, cameras and sensors by hand
3. Build a full image with every proven fix, and repair the zip installer (KNOWN_ISSUES.md 15)
4. Remove the testing-only files from the phone: `50-test.conf` (journald), `android-log-test.service`, SSH keys

## Stages to a finished system
Each stage is measured on the phone before the next one starts.
1. **Starts reliably:** installs, starts and restarts ten times without a failure; `mi-a2-hardware-test` report collected.
2. **Hardware complete:** every part in HARDWARE_STATUS.md tested by hand, also after sleep.
3. **Performance and battery:** measure start time, app launch, animation, memory, idle drain and deep sleep against the Android numbers. Then test one change at a time: disk scheduler, read-ahead, compressed memory, CPU and GPU settings, background services.
4. **Safe for daily use:** data encryption, Android security controls enforced where possible, an update path that keeps user data, one week of use without a crash.
5. **Native finish:** camera sizes and quality, display scaling, sounds, brightness curve, start-up logo, infrared app.
6. **Android apps:** Waydroid, only after the system itself is stable.

## Weak points found in the audit, 2026-12-28
- Nothing has started on the phone yet, so every hardware claim is still unproven.
- The kernel (4.4) and Qualcomm's driver files (security level 2021-07) no longer get updates.
- The first image has no data encryption, and Android's security controls only log.
- The LineageOS base comes from one unofficial builder.
- Only slot A is supported, and there is no tested system update path.
