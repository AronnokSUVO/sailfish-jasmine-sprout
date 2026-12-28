# Hardware status

**Sailfish 5.2.0.23 runs on the phone since 2026-12-28.** "Works" means seen in use; "Service up" means only that its services run. Parts come from the stock V11.0.28.0 `/vendor`
files and the LineageOS 18.1 kernel source. Many parts have several suppliers, so your phone has only one of each list.

| Component | Part (from firmware or kernel files) | Sailfish route | Status |
| --- | --- | --- | --- |
| Display | 1080 x 2160, one of several Novatek, Synaptics or FocalTech panels | hwcomposer 2.1 | Works (photo) |
| Touch | Novatek NT36xxx or Synaptics | kernel input | Works; Novatek |
| Graphics | Adreno 512 | libhybris | Works; speed not measured |
| Wi-Fi | Qualcomm (Android Wi-Fi service 1.3) | ConnMan | Works: connected, used for SSH |
| Bluetooth | Qualcomm, service 1.0 | bluebinder | Finds devices (photo); pairing untested |
| Calls, SMS, data | Radio service 1.4, two SIM slots | oFono binder plugin | Service up, two slots; no SIM tested |
| Calls over 4G | Qualcomm IMS services present | needs investigation | Untested |
| Rear camera | Sony IMX486 and IMX376 | droidmedia | Opens in the camera app; photos and video untested |
| Front camera | Sony IMX376 | droidmedia | Opens in the camera app; photos and video untested |
| Sound | TI TAS2557 or NXP TFA98xx speaker amplifier | PulseAudio droid modules | Ringtones and music play without gaps with the stock tuning (Shuvo, recordings); microphone, earpiece and headset untested |
| GPS | Qualcomm, service 1.0 | geoclue binder provider | Service up, no position tested |
| Fingerprint | FPC or Goodix | sailfish-fpd | Works (Shuvo, 2026-12-28) |
| Motion, light, proximity | Android sensors service 1.0 | sensorfw binder | Rotation works (Shuvo); light and proximity untested by hand |
| Battery, charging | 3000 mAh, PM660 | kernel | Level, temperature and charging are read |
| Vibration, LED | Qualcomm QPNP | ngfd, MCE | Untested |
| Infrared | Android infrared service 1.0 | none planned yet | Untested |
| Suspend, deep sleep | | | Untested |

The stock `/vendor` was read on 2026-12-28. LineageOS 18.1's versions may differ.

## Hardware test on this phone, stock Android 10, 2026-12-28
Read over USB without changing anything (Verified, except where marked). Shuvo reports that everything works in Android (Reported). The Sailfish column says what the port contains. None of it is tested under Sailfish.

| Part | Found on the phone | Seen working | In Sailfish |
| --- | --- | --- | --- |
| Screen | 1080 x 2160, 60 Hz, Adreno 512 | Yes | hwcomposer, libhybris |
| Touch | Novatek, 10 fingers | Listed | Kernel input; double tap to wake can be switched on |
| Keys | Power, volume, camera focus code | Listed | Kernel input, MCE |
| Lid sensor | hall-switch-input | Listed | Kernel input, MCE |
| Accelerometer, gyroscope | Bosch BMI120, up to 400 Hz | Yes | sensorfw |
| Compass | AKM AK09918 | Listed | sensorfw |
| Proximity | LiteOn LTR578 | Yes | sensorfw |
| Light | LiteOn LTR578 | Listed | sensorfw |
| Step counter | Qualcomm sensor service | Listed | sensorfw; was not connected, fixed |
| Vibration | qpnp-haptic | Log entries | ngfd |
| Notification light | White | Not readable | MCE, white light |
| Battery | 100%, 31 C, health good | Yes | Kernel, MCE |
| Main camera | 12 MP photos, 4K video, all focus modes | Listed | droidmedia; the port's sizes match |
| Front camera, two extra rear cameras | IDs 1, 2 and 3 | Listed | droidmedia; front sizes not yet known |
| Torch | Flash on every camera | Listed | Switch in Settings; its service was missing, added |
| Speaker | One TI TAS2557, mono | Listed | Kernel driver, PulseAudio |
| Microphones, earpiece, headset | Two microphones | Listed | PulseAudio |
| Fingerprint | FPC, service 2.1 | Yes | sailfish-fpd |
| Wi-Fi | 5 GHz 802.11ac | Yes | ConnMan |
| Bluetooth | Service 1.0 | Was off | bluebinder |
| GPS | Service 2.0 | No fix during the test | geoclue |
| Two SIM slots | Both empty, radio service 1.4 | Not testable without a SIM | oFono |
| Infrared | Service 1.0 | Not fired | Android service runs; no Sailfish app uses it yet |
| USB | Charges, host and device roles | Yes | usb-moded |
| FM radio | Service present, not offered by Android | No | Not planned |
| NFC | Not fitted | | None |

On Sailfish, `devel-su mi-a2-hardware-test` checks every part and saves a report. With `--hands` it also asks for a few actions.

## Wi-Fi, Bluetooth and GPS
Shuvo asked for these to work in the first build (2026-12-28). The path from driver to app was checked in the sources and in the LineageOS base file. None of it is tested on the phone.

| | Already there | Added on 2026-12-28 |
| --- | --- | --- |
| Wi-Fi | Driver in the kernel, starts by itself; vendor files present | Direct links to the driver's settings and address files; `wlan1` ignored; radios unblocked at start |
| Bluetooth | Kernel options, bluebinder, Android Bluetooth service 1.0 | A script that saves the Bluetooth address, because this phone has no property for it and bluebinder would keep restarting; short retries |
| GPS | Location provider supports the Android GPS service 2.0 | Current time given to the GPS when online |

All three also need the modem, Bluetooth and vendor partitions, which only mount with the slot A fix.

Checks at the first start:
1. Wi-Fi: `dmesg | grep -iE 'icnss|wlan'`, then `ip link show wlan0`. Join a 2.4 GHz and a 5 GHz network.
2. Bluetooth: `systemctl status bluebinder`, then `hciconfig hci0`. Pair a device and play sound.
3. GPS: outdoors, open a map app and wait up to two minutes.
4. Repeat all three after sleep and after a restart.

## How Android drives the hardware, 2026-12-28
Read on stock Android 10 over USB. No photos were taken. LineageOS may differ, so treat these as expectations.

| Part | Finding |
| --- | --- |
| Main camera (ID 0) | Opened in photo and video mode. Up to 4000x3000 and 4K video, autofocus |
| Front camera (ID 1) | Opened, no fault found; 5184x3880 photo size in use. Lists photos to 5184x3880 (16:9 to 5184x2916), video to 4096x2160, fixed focus |
| Rear camera IDs 2 and 3 | 3 is the portrait camera and opened. 2 was never opened |
| Camera interface | HAL3 is off on stock and on in LineageOS |
| Screen | 1080x2160 at 60 Hz, 403 dpi, no cutout, HDR or wide colour. 1 of 371 frame intervals late while scrolling |
| Graphics | OpenGL ES 3.2, Vulkan 1.1.87. Native fences and partial update present; buffer age and swap-with-damage absent |
| Backlight | 1 to 255, default 102, dim 10 |
| Sound | Internal codec, one speaker on the right channel. Mixer file `mixer_paths_mtp.xml` (inferred) |
| Heat | Android starts limiting speed at sensor temperatures of 41 to 46 °C |
| Notification light | `red` on stock. The port's kernel names it `white` (device tree), as LineageOS's light service expects |

## Touch, key and sensor test by hand, stock Android 10, 2026-12-28
| Part | Result |
| --- | --- |
| Touch | X 10 to 1070 of 1079, Y 5 to 2155 of 2159; about 76 reports a second; 5 fingers seen. The driver offers 10, not confirmed |
| Volume up | `KEY_VOLUMEUP` (115) from `gpio-keys` |
| Volume down, power | `KEY_VOLUMEDOWN` (114) and `KEY_POWER` (116) from `qpnp_pon` |
| Proximity | Switches between 0 (near) and 5 (far) |
| Compass | Follows the phone; accuracy not checked |
| Accelerometer, gyroscope | Respond |
| Light | Works: 0 to 22,670 lux over 503 readings with a torch and a hand; screen brightness followed (4 to 255). An earlier run read only 0, cause unknown |
| Processor | Cores 0-3 at 634 to 1843 MHz, 4-7 at 1114 to 2208 MHz, `interactive` |
