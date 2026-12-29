# Decisions

## 1. Android 11 base (`hybris-18.1`), 2026-12-28
- Alternatives: Android 10 (`hybris-17.1`), Android 15 (`hybris-22.2`).
- Why: a port for the same chip (Asus X01BD) reports Sailfish 5.1.0.11 working on this base with a 4.4 kernel.
  The 2021 Mi A2 work on Android 10 64-bit says "Not booting yet!" in its build notes, and its last release (2021-07-26) is
  labelled non-booting (Reported). The last one not labelled that way is Sailfish 4.0.1.48 from 2021-03-23. A Mi 6X port on Android 15 has not booted either.
- Cost: needs LineageOS 18.1 installed under Sailfish, instead of stock Android's drivers.
- Revisit if: LineageOS 18.1 does not start on this phone.

## 2. Linux 4.4 kernel from `lineage-18.1`, 2026-12-28
- Why: it matches the Android 11 drivers and the reference port. Moving to 4.19 would change two things at once.
- Risk: 4.4 no longer gets upstream fixes, and future Sailfish or Waydroid versions may need newer features.

## 3. Virtual terminals stay on (`CONFIG_VT=y`), 2026-12-28
- Why: the Sailfish kernel checker requires it, and the 2021 Mi A2 port used it.
  The Asus port turned it off and then needed several service workarounds.

## 4. Closed-source driver files are not stored here, 2026-12-28
- The build uses empty vendor makefiles. The phone gets the real files from its LineageOS installation.
- Assumed to be enough for the build. The first hosted build tests this.

## 5. Sailfish 5.2.0.23 first, 2026-12-28
- Shuvo asked to start with the newest version. It was released to all devices on 2026-10-26 (Reported, for 5.2.0.22).
- Jolla publishes build tools for 5.2.0.23, not 5.2.0.22, and phone packages for both. The port uses 5.2.0.23 throughout.
- Risk: the reference port reports 5.1.0.11 working, not 5.2. If 5.2 fails to start, 5.1.0.11 is the comparison build.

## 6. Full builds run on GitHub Actions, 2026-12-28
- Shuvo created the public repository for this.
- Why not the Mac: Android 11's build tools are for x86-64 Linux, and Sailfish's Platform SDK is 32-bit x86.
  Apple's Rosetta does not run 32-bit x86, so that part would need slow emulation.
  The Mac's disk also showed 31 GB free on 2026-12-28, not 100 GB.
- Why not the Claude cloud machine: it cannot reach the Sailfish and Android source servers, and has 60 GB free.
- The Mac is still used for backup, installing and testing.

## 7. Prebuilt hardware packages where Jolla has them, 2026-12-28
- Jolla publishes bluebinder, sensorfw, the location provider, gst-droid and the audio passthrough for 5.2.0.23 in `adaptation-common`.
- Why: fewer things to build, and they match the release. Packages tied to this phone's Android build are still built here.

## 8. Calls and data use `ofono-binder-plugin` with `dummy_netd`, 2026-12-28
- Why: Jolla's shared settings that this port includes (`/etc/ofono/binder.conf`, two SIM slots) are written for this plugin. The Asus port on the same chip uses it with working calls, and so do Jolla's newer Sony ports.
- This replaces an earlier choice of `ofono-ril-binder-plugin`. That was a mistake: it reads `ril_subscription.conf`, which this port does not contain. A file conflict in package run 52274683738 showed it.
- The Asus port also has its own network service in place of `dummy_netd`. That is the fallback for mobile data.

## 9. Overlay files and memory control groups are on in the kernel, 2026-12-28
- Why: Waydroid needs overlay files, systemd recommends memory groups, and the Asus port has both on.

## 10. Base file: LineageOS 18.1 unofficial, 2023-12-25
- `lineage-18.1-20231225-UNOFFICIAL-jasmine_sprout.zip` from https://sourceforge.net/projects/lineageos-jasmine-sprout/files/
- SHA-256 `268a68be988e624078be2dd32fc806d285a1862725bced6d8a238a7eb27128c3`
- Why: the newest 18.1 build found. It contains only `boot`, `system` and `vendor`, so it cannot lower the bootloader or modem version.

## 11. Android's own power tuning script runs under Sailfish, 2026-12-28
- `droid-power-tuning.timer` starts the vendor service `qcom-post-boot` after start-up. It sets processor scaling, core control, idle states, memory bandwidth, read-ahead and compressed swap.
- Why: these are the values Android uses on this phone. Setting `sys.boot_completed` instead would also trigger unrelated Android actions. The kernel command line also starts with deep idle off (`lpm_levels.sleep_disabled=1`), and this script turns it on.
- Later, after measuring: change the kernel's default governor too, so a failed service cannot leave the processor at full speed.

## 12. Device lock with fingerprint: `sailfish-devicelock-fpd`, 2026-12-28
- It cannot be installed next to `jolla-devicelock-daemon-encsfa`. Jolla's Sony ports with a fingerprint reader and the 2021 Mi A2 port use the fingerprint one alone, so this port does too.

## 13. Two microphones for recordings, 2026-12-29
- `primary input` in our sound list offers stereo again, so the driver takes the two-microphone path (`speaker-stereo-dmic-ef`), and `droid-microphone-level.sh` raises both by 18 dB.
- Why: compared with one microphone, speech is about 9 dB louder without clipping, 100 to 500 Hz no longer stands out by 9 to 12 dB, and there is more above 6 kHz. One recording each; Shuvo: "sound looks good". Not checked: other recordings that use the same path, such as voice notes.

## 14. Status bar: battery on the right, no empty SIM icon, 2026-12-29
- Shuvo's wish. `AmbienceBattery.qml` is our own drawing; it takes its colours from the ambience and has no running animation, to save power.
- `droid-status-bar.sh` lays a changed copy over Jolla's `StatusArea.qml` at start. Jolla's file is proprietary and stays out of this repository and untouched on the phone. If an update changes the lines the script needs, the original shows.
- Since 05:06 on 2026-12-29 Wi-Fi and Bluetooth are drawn in the same style (`AmbienceWifi.qml`, `AmbienceBluetooth.qml`). Mobile data and a shared connection keep Sailfish's own icons. Not tested: a connected Bluetooth device, weak signal, a shared connection.

## 15. Going back: left edge, 2026-12-29 (in work)
- Shuvo's wish: a modern way back that stays Sailfish. Findings: an edge swipe on either side opens the home screen, though the same movement means "back" on iOS and Android; back needs 11 mm inside the page and ignores speed; only the dot in the top corner shows it.
- Choice: left edge goes back while there is a page to go back to (Cancel in dialogs), else home; right edge always home; quick flicks count. Nothing is drawn at the edge (Shuvo turned down an arrow and a light that were tried first). Top, bottom and pulley menus stay.
- Way: the app sets one window bit (`Qt.BypassWindowManagerHint`, used by nothing else here); the compositor then leaves the left edge to the app, whose page stack already follows the finger.

## 16. Switches and sliders without the glow, 2026-12-29
- Shuvo's wish: something modern and mature that suits the other icons. From three drawings Shuvo chose the round button with a thin tick, like the round buttons of the top menu; pill and small slider were turned down. Sliders take the solid line and knob of the top menu.
- Way: `AmbienceSwitch`, `AmbienceSliderLine` and `AmbienceSliderKnob` have the size and properties of a GlassItem, so `droid-controls.sh` changes only the type names in copies of TextSwitch, Switch and Slider. Logic, sizes and all apps' code stay the same.
- Loading bars get the same line (`AmbienceProgressLine`). While the length is unknown a short piece glides to and fro, moved by the drawing thread instead of a timer every 16 ms. Drawn and checked on the computer on 2026-12-29 (dark and light); on the phone since 09:20 without errors. The gliding itself has not been seen on the phone yet.
