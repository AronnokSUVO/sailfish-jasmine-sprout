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
| 2026-12-28 | Boot image and Android parts check on run 52249105623 | Image fits, kernel 4.4.302, right data partition, installer only accepts this phone. **Failed: system, vendor, modem, bluetooth and dsp were named without their slot, so Sailfish would not have mounted them.** Fixed in the device patch; needs a rebuild to confirm |
| 2026-12-28 | Every requested package against Jolla's 5.2.0.23 lists | Pass. Packages for calls, data, suspend, torch and fingerprint unlock were missing from the request, now added |
| 2026-12-28 | Kernel options with overlay files and memory groups | All settings apply. Not compiled yet |
| 2026-12-28 | LineageOS 18.1 base file, 2023-12-25 | Pass: made for `jasmine_sprout`, partition checksums match, writes only boot, system and vendor. Android 11, with FPC fingerprint, Novatek panel and speaker amplifier files. Not started on the phone |
| 2026-12-28 | Hosted package build, run 52258609427 | Failed: the droid-hal package needs Python 2. Fixed by running that script before the SDK |
| 2026-12-28 | Hosted package build, run 52259270289 | Failed: droid-hal looked for Android's C library in the wrong folder. Fixed with a link |
| 2026-12-28 | Wi-Fi, Bluetooth and GPS traced through sources and the base file | Four gaps found and fixed (HARDWARE_STATUS.md). Not started on the phone |
| 2026-12-28 | Bluetooth address script with a real, an empty and a missing address | Pass on the build machine |
| 2026-12-28 | Hardware and sensor test on the phone, stock Android 10, over USB | No faults found. Several parts were only listed, not exercised (HARDWARE_STATUS.md) |
| 2026-12-28 | Sailfish hardware test script with made-up device files | Pass: reports present and missing parts correctly. Not run on Sailfish |
| 2026-12-28 | Hosted package build, run 52261271226 | droid-hal, settings, libhybris, sound, light and display packages all built. Stopped at the camera library, as expected: the older Android parts do not contain it |
| 2026-12-28 | Android parts, run 52260221051 | Built in about 1 h 30 min |
| 2026-12-28 | Port check on those parts, run 52274848114 | Pass: boot image, packages, and slot A names for system, vendor, modem, bluetooth and dsp |
| 2026-12-28 | Hosted package build, run 52274683738 | Every package built, including the camera library. Stopped at the version package: two packages contained `/etc/ofono/binder.conf`. Fixed |
| 2026-12-28 | Hosted package build, run 52279348309 | Pass, all packages, 7 minutes |
| 2026-12-28 | Hosted image build, run 52280449855 | Failed: two device lock packages conflict. Fixed, and `check-image-packages.py` now finds such conflicts in under a minute |
| 2026-12-28 | Hosted image build, run 52287037746 | Image built and its zip is intact, but it could not be saved: the files belonged to root. Fixed |
| 2026-12-28 | Hosted image build, run 52289869613 | Pass, 7 minutes. Sailfish OS 5.2.0.23, installer 0.66 GB, system 1.58 GB, 788 packages |
| 2026-12-28 | Image contents check, run 52292726295 | Every port file, hardware package and Android link in place; installer writes only `boot_a` and `userdata`. One false alarm (`rfkill` comes in another package). Not started on the phone |
| 2026-12-28 | First start with a picture, start image from memory | Pass. Ran 12 minutes until restarted on purpose |
| 2026-12-28 | Fixed start image written to `boot_a`, read back | Pass: identical, SHA-256 starts `90c7da13` |
| 2026-12-28 | Start from the phone's own storage | Pass: Settings, touch and Wi-Fi in Shuvo's photo |
| 2026-12-28 | `minisfservice` and `minimediaservice` with the added linker folder | Pass: link test 62 programs, both stay up. Not yet checked after a restart |
| 2026-12-28 | `mi-a2-hardware-test`, automatic part | 43 of 44; the fingerprint bridge fails |
| 2026-12-28 | Start image with patch date 2023-12, from memory (SHA-256 starts `f823bc65`) | Pass: keymaster, fingerprint, `minisfservice` and `minimediaservice` start once and stay up; hardware check 44 of 44; processor 97.4% idle over 28 s; 2752 MB available |
| 2026-12-28 | That image written to `boot_a`, read back, normal start | Pass: identical; keymaster, fingerprint and both helpers start once; hardware check 44 of 44; home screen process after about 17 s |
| 2026-12-28 | Hand test by Shuvo, 21:06 to 21:27 | Works: rotation (after switching off the portrait lock), fingerprint, ringtones, both cameras open, Bluetooth search. Open: photos, video, pairing, vibration for notifications |

Kernel output `Image.gz-dtb`, SHA-256 `f2bb46a0b16d8ec0ef900dbe089b996541edbf671fd0728155bb098007652b5f`.

## Android performance on this phone, 2026-12-28
Stock Android 10, over USB while charging. Sailfish is compared with these numbers.

| Measurement | Android |
| --- | --- |
| Settings, cold start | 447 ms median (416 to 471), 3 runs from the system log |
| Calculator, cold start | 643 ms median (599 to 862), 5 runs |
| Clock, cold start | 626 ms median (623 to 835), 5 runs |
| Settings, Calculator, Clock already in memory | 64, 93 and 48 ms median, 5 runs each |
| Scrolling in Settings | 628 frames, none janky; 50th and 90th percentile 5 ms, 99th 8 ms |
| Processor load, idle with screen on | about 1% over 10 seconds |
| Processor speed limits | 4 cores to 1.84 GHz, 4 to 2.21 GHz, `interactive` governor |
| Memory | 3.65 GB total, 1.71 GB available |
| Compressed swap | 0.69 of 2 GB used |
| Storage write, 256 MB with sync | 183 MB/s median (71 to 183), 3 runs |
| Temperatures | battery 35 °C, processor 38 to 44 °C |
| Battery capacity (Android's estimate) | 2,760 of 3,010 mAh |

Not measured: start-up time, battery drain and deep sleep, storage read speed, graphics speeds, storage scheduler, charging current.

## Sailfish on this phone, first numbers, 2026-12-28
| Measurement | Sailfish |
| --- | --- |
| Home screen process reports its size after | 16.8 s from kernel start |
| Processor, idle | about 88% idle over 28 s, with keymaster restarting every 5 s |
| Memory | 3731 MB total, 2466 MB available |
| Compressed swap | 2 GB, unused |
| Battery temperature | 35 °C, charging |
| Governor | `interactive` on both clusters |

## Speaker with and without the stock tuning, 2026-12-28
Test sound from `scripts/make-sound-test.py` at 79% volume, recorded with an iPhone at the same spot. Two plays each. The loud sweep is 12 dB above the quiet one, so 12 dB means no compression.

| Loud minus quiet | Tuning on | Tuning off |
| --- | --- | --- |
| 1.27 kHz | 8.4 / 8.1 dB | 8.2 / 8.3 dB |
| 2 kHz | 4.7 / 4.2 dB | 2.6 / 2.9 dB |
| 2.5 kHz | 4.3 / 3.9 dB | 1.6 / 1.5 dB |
| 3.2 kHz | 4.8 / 5.1 dB | 4.0 / 3.6 dB |
| 10 kHz | 5.8 / 5.0 dB | 5.4 / 5.4 dB |

Verified: the compression is there without the tuning too. Harmonics at 1.27 kHz are about 6% with the tuning and 20% without. The iPhone's own level control caused much of the compression above 2.5 kHz, as the Mac recordings below show.

## Gaps in playback, recorded with the Mac, 2026-12-28
Same test sound and volume, recorded with Voice Memos on the Mac, two plays each. The screen went off during each play, which switches the proximity sensor on for about 7.5 s. The loud sweep should start 13.8000 s after the quiet one.

| | Tuning off | Tuning on |
| --- | --- | --- |
| Quiet to loud start | 13.877 / 13.827 s | 13.800 / 13.800 s |
| Time lost by the end of the loud sweep | 77 / 27 ms | 0 / 0 ms |
| Noise bursts in the loud sweep | 25 / 10 | 2 single clicks / 0 |
| Loud minus quiet, 500 to 2500 Hz (12 = no compression) | about 7 to 9 dB | about 7 to 9 dB |
| Harmonics, 1.27 to 2 kHz, loud | about 9 to 10% | about 9 to 10% |

Shuvo, by ear: "fer fer" with the tuning off, gone with it on. The two single clicks came just before the screen went off, without lost time.

## Wi-Fi, video and image checks on the phone, 2026-12-29
| Test | Result |
| --- | --- |
| Forced joins to 5560 MHz at 80 MHz width, no sleep | 15 of 18 lost the router after 3.1 to 4.0 s (power saving off: 9 of 9, on: 6 of 9) |
| The same at 20 MHz | 4 of 4 held; the test stopped early |
| Moves from 5560 to 2437 MHz, driver roaming on and off | 16 of 16 failed after 4.1 s |
| Last 4K video decoded with droidmedia 8b82f5e and the stop-order patch, no screen or sound | 6 full runs and 2 stopped midway without an abort. The old library was not run in the same test |
| Processor deep idle | `sleep_disabled` is N after `qcom-post-boot`; deepest state used about 95% of 30 minutes |
| Rehearsal image against the first image | 35,708 entries, no difference in kind, mode, owner or link over the 35,688 common ones |
| New start image against the working one | Same header, command line, kernel options and start files; other compiler, so it still needs its own start test |

## Clean build 6fe7b43 on the phone, 2026-12-29
| Test | Result |
| --- | --- |
| Start image from memory, then the install with TWRP | Started in 29 s without a crash. Install took 34 s; 35,709 of 35,709 entries equal to the image, `boot_a` equal |
| First start and first setup | Works from the phone's own storage |
| On a fresh system | Speaker tuning copied, microphone script and mount active, Vidhance property 0, port 2323 closed, deep sleep with the screen off |
| Failed units | Only `dev-binderfs.mount` (known) |
| Crashes | At a shutdown: `sensorfwd` signal 11 and PulseAudio signal 6. None while running so far |

Wi-Fi settings, one restart each, 3000 UDP packets and two downloads on the phone (one run each):

| Setting | UDP | Download |
| --- | --- | --- |
| 20 MHz with 11ac (`gChannelBondingMode5GHz=0`) | 3.0 to 3.4 Mbit/s | not measured apart |
| The same with `gVhtChannelWidth=0` | 1.6 to 3.0 Mbit/s | 210 to 377 kB/s |
| 802.11n, 40 MHz | 2896 of 3000 in under 2 s | 2.6 and 2.0 MB/s |
| LineageOS's own file, 80 MHz | 2448 of 3000 in under 1 s, sent at 60 Mbit/s | 5.5 and 6.0 MB/s |

With LineageOS's own Wi-Fi file (80 MHz), kept: 14 of 14 joins held (6 forced from 2.4 to 5 GHz, 8 normal), 109 MB in 27 s without a disconnect, answer after 1 s following 10 minutes with the screen off (50 suspends). After a restart Wi-Fi was back in 38 s.

Respond after that restart, not yet tried by hand: 10 sensors listed, Bluetooth controller, fingerprint service, GNSS service, both SIM slots (no card seen), the clock service's capability.

## Going back, 2026-12-29
- Shuvo by hand (first version, 05:26): the swipe from the left edge works and "looks good"; wanted it faster, smoother and without an arrow. Second version on the phone since 05:41, not judged yet.
- Test app, first version (Sailfish's timing) against second, time until the page rests: quick flick 398 to 299 ms, long slow swipe 354 to 302, long and held 301 to 318 (no gain), sliding back 355 to 280. The test itself adds 40 to 60 ms.
- 12 of 12 simulated drags as planned (first version). Not tested: landscape, open keyboard, taps at the very edge, pages whose content scrolls sideways.
- Not measured: frame times and input rate. The kernel raises no clock on touch (`input_boost_freq` 0), a possible cause of remaining stutter.

## Restart, swipes and sleep, 2026-12-29 06:13 to 06:27
- Restart: 30 s to the home screen (kernel 5.4, userspace 24.6). All five own services and seven overlays active without anyone's help.
- Lock screen swipes, 4 settings x 3 rounds: 58 to 60 frames per second with every setting. A touch boost to 1.4 GHz raised the clocks (small cores 709 to about 980 to 1160 MHz on average) without a measurable gain, so it stays off. Single late frames and apps were not measured.
- Screen off, no cable, Wi-Fi on: 458 of 539 s asleep (85 %), before the USB fix 0 %. 9.7 mAh in 604 s, about 58 mA.
- Cable: charges at 1.1 to 1.3 A, the Mac sees the phone, the USB controller goes back to sleep after unplugging.
