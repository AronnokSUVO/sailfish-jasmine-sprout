# Known issues and risks

1. **Partition numbers are unconfirmed.** `patches/fixup-mountpoints.jasmine_sprout` comes from the 2021 port. Wrong numbers could damage data. Compare with `partition-list.txt` from the phone's backup before any flash.
2. **Going back to Android 9 firmware may be unsafe.** Whether this phone has rollback protection is unknown. Check `fastboot getvar anti`.
3. **The LineageOS 18.1 base file is not chosen.** An unofficial build dated 2022-10-30 is listed on SourceForge. It has not been downloaded or checked.
4. **Data encryption is off** in the planned first image.
5. **Android security controls are permissive** in the planned first image, as in the 2021 port.
6. **Memory control groups are off** in the kernel, following the Asus port. Waydroid may want them later.
7. **Empty vendor makefiles** may stop the Android build. See decision 4.
