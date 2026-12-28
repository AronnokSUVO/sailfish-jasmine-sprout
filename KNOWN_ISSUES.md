# Known issues and risks

1. **Only slot A is supported.** All partition numbers in the port match the phone (checked 2026-12-28), but they point to slot A. The phone currently runs from slot A.
2. **Do not flash older bootloader or modem firmware.** The phone reports rollback index 1 (`anti: 1`). The index of older Android 9 packages is unknown, and flashing a lower one can permanently damage the phone.
3. **The LineageOS 18.1 base file is not chosen.** An unofficial build dated 2022-10-30 is listed on SourceForge. It has not been downloaded or checked.
4. **Data encryption is off** in the planned first image.
5. **Android security controls are permissive** in the planned first image, as in the 2021 port.
6. **Memory control groups are off** in the kernel, following the Asus port. Waydroid may want them later.
7. **Empty vendor makefiles** may stop the Android build. See decision 4.
