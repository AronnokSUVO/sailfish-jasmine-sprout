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

## Waiting on Shuvo
- Nothing now. The partition backup and all 600 shared files from the phone are on the Mac, checked. Contacts, messages and app data are not copied; confirm with Shuvo before the first install

## Next
1. Rebuild the Android parts with the slot A fix, and get the Sailfish package build through
2. Get the image build through (written, not run yet)
3. Before the first install: Shuvo's explicit approval. It erases all storage on the phone
