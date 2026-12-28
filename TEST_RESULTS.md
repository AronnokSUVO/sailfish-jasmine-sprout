# Test results

| Date | Test | Result |
| --- | --- | --- |
| 2026-12-28 | Stock firmware checksum against its filename, and its built-in checksums for the boot and vendor images | Pass |
| 2026-12-28 | Backup script against a simulated phone, including damaged copies | Pass. Not run on the phone |
| 2026-12-28 | Kernel options against `mer_verify_kernel_config` | No errors; warnings for optional features |
| 2026-12-28 | Kernel compile, 4.4.302, with the `sdm660-mtp-jasmine` device tree | Pass. Not started on the phone |
| 2026-12-28 | `prepare-tree.sh` on a partial source tree | Pass. Upstream hybris patches were not included |
| 2026-12-28 | Phone backup with the script, TWRP 3.7.0_9-0 in memory only | Pass: 64 of 64 partition images match, checked twice. Android restarted normally |
| 2026-12-28 | Bootloader check | Unlocked, critical unlocked, rollback index 1, running slot A |
| 2026-12-28 | Port partition numbers against the phone | Every number matches, but rule order garbled `persistbak` and `mdtpsecapp`. Reordered; all slot A and shared names now resolve correctly |
| 2026-12-28 | Hosted Android build, run 52230159426 | Failed during download: a leftover submodule link in Android's pybind11 no longer exists. Fixed by not fetching every project's submodules |
| 2026-12-28 | Hosted Android build, run 52232642626 | Download passed. Failed 11 minutes in: `org.lineageos.settings.resources` was missing. Fixed by adding LineageOS's `devicesettings` project |
| 2026-12-28 | Hosted Android build, run 52236105665 | Component check passed. Failed 3 minutes into the build: Android's WebView project no longer has `Android.mk`. Fixed by leaving WebView out |
| 2026-12-28 | Hosted Android build, run 52239101353 | `hybris-boot.img` (16,330,752 bytes) built in 55 minutes. Not started on the phone. The camera and video library (droidmedia) was not built, found on the next run |
| 2026-12-28 | Hosted Android build, run 52249105623 | Boot parts passed and were saved. Stopped at the final check: the `droidmedia` target built nothing. Fixed by naming its four modules |
| 2026-12-28 | Sailfish SDK 3.14.2 with the 5.2.0.23 aarch64 target, run 52242228982 | Pass: test program compiles and runs in the SDK emulator |

Kernel output `Image.gz-dtb`, SHA-256 `f2bb46a0b16d8ec0ef900dbe089b996541edbf671fd0728155bb098007652b5f`.
