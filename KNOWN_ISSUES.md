# Known issues and risks

1. **Only slot A is supported.** All partition numbers in the port match the phone (checked 2026-12-28), but they point to slot A. The phone currently runs from slot A. The installer writes to slot A by name.
2. **Do not flash older bootloader or modem firmware.** The phone reports rollback index 1 (`anti: 1`). The index of older Android 9 packages is unknown, and flashing a lower one can permanently damage the phone.
3. **The LineageOS 18.1 base file is unofficial**, built by one person (SourceForge user emgi2). Its contents were checked (TEST_RESULTS.md), but it has not been started on the phone. LineageOS's own 18.1 builds were not found.
4. **Installing erases all storage on the phone.** Stock Android encrypts `/data`, so it must be formatted first. Data encryption is off in the planned first image.
5. **Android security controls are permissive** in the planned first image, as in the 2021 port.
6. **Kernel settings not taken from the Asus port:** BFQ disk scheduling, larger read-ahead, power-saving work queues and skipping disk sync on suspend. They are tuning choices to test after the phone starts.
7. **Empty vendor makefiles** may stop the Android build. See decision 4.
8. **Fixes the Asus port needed that are not copied yet.** Check these first if the matching part fails:
   - Audio: `HYBRIS_USE_VENDOR_NAMESPACE=yes` and `AUDIOSYSTEM_PASSTHROUGH_TYPE=qti` in `/etc/sysconfig/pulseaudio`.
   - Camera: a script that adds `/usr/libexec/droid-hybris/system/bin/` to Android's linker settings.
   - Mobile data: its own `hybris_netd` service. This port uses Jolla's `dummy_netd`, as the 2021 port did.
   - SELinux: loading the vendor policy early, and hiding SELinux from systemd services.
9. **Infrared has no Sailfish app.** Android's infrared service runs, but nothing in Sailfish uses it yet. **Front camera size may start at 2 MP.** The current Sailfish camera app source takes sizes from the phone and ignores this port's older size list. Check on the first start which one 5.2.0.23 does.
10. **GPS may need up to a minute outdoors for the first fix.** LineageOS's GPS service accepts the time but has no way to take satellite data files from Sailfish. Its own downloader needs Android's network service, which is off.
11. **The processor starts at full speed.** The kernel's default governor is `performance`. Android switches to `interactive` with `qcom-post-boot` once `sys.boot_completed` is set, which Sailfish never does. `droid-power-tuning.timer` now starts that service. Untested on the phone; the hardware test checks it.
12. **The light sensor once read 0 lux in all 41 readings on stock Android**, then worked in a retest minutes later. It may have been covered, or stuck until the screen was switched off and on. If Sailfish stays dim in a lit room, check this first.
13. **The second back camera needs checking on the first start.** The camera app shows one button per back camera, in Android's order, and only those with a label. The port labels the first two (`1` and `2`, expected to be Android's IDs 0 and 2). The portrait entry (ID 3) has no label, but switching cameras by gesture may still reach it. Shuvo needs this camera. On stock Android, portrait mode streams from the second sensor (IMX376, about 16 times a second in the log), and the ArcSoft blur runs in the camera service, not in the app. So portrait blur is possible in Sailfish, but the app needs a way to switch it on, and LineageOS's HAL3 mode may behave differently. Order: main and front, second camera, portrait blur.

14. **Start image skipped (fixed in source, first image corrected by script).** The bootloader passes `skip_initramfs` (read from `/proc/cmdline` on the phone, 2026-12-28), and the 4.4 kernel obeys it, so image 52289869613 would start the Android base instead of Sailfish. `scripts/prepare-tree.sh` now renames the option in the kernel source. `scripts/keep-start-image.py` corrects an existing boot image. Not yet proven by a start.
15. **The installer in the zip crashes in TWRP 3.7.0_9-0 (open).** The arm64 `update-binary` dies with an alignment fault before its first line, also when run alone; the cause is unknown. `adb sideload` still reports success, so always check the result. Until this is fixed the root file system is unpacked by hand with numeric owners and every entry is compared.
