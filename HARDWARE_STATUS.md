# Hardware status

**No component has been tested on the phone under Sailfish.** Parts come from the stock V11.0.28.0 `/vendor`
files and the LineageOS 18.1 kernel source. Many parts have several suppliers, so your phone has only one of each list.

| Component | Part (from firmware or kernel files) | Sailfish route | Status |
| --- | --- | --- | --- |
| Display | 1080 x 2160, one of several Novatek, Synaptics or FocalTech panels | hwcomposer 2.1 | Untested |
| Touch | Novatek NT36xxx or Synaptics | kernel input | Untested |
| Graphics | Adreno 512 | libhybris | Untested |
| Wi-Fi | Qualcomm (Android Wi-Fi service 1.3) | ConnMan | Untested |
| Bluetooth | Qualcomm, service 1.0 | bluebinder | Untested; unreliable in the 2021 port (Reported) |
| Calls, SMS, data | Radio service 1.4, two SIM slots | oFono binder plugin | Untested |
| Calls over 4G | Qualcomm IMS services present | needs investigation | Untested |
| Rear camera | Sony IMX486 and IMX376 | droidmedia | Untested; video broke the camera in the 2021 port (Reported) |
| Front camera | Sony IMX376 | droidmedia | Untested |
| Sound | TI TAS2557 or NXP TFA98xx speaker amplifier | PulseAudio droid modules | Untested |
| GPS | Qualcomm, service 1.0 | geoclue binder provider | Untested |
| Fingerprint | FPC or Goodix | sailfish-fpd | Untested |
| Motion, light, proximity | Android sensors service 1.0 | sensorfw binder | Untested |
| Battery, charging | 3000 mAh, PM660 | kernel | Untested |
| Vibration, LED | Qualcomm QPNP | ngfd, MCE | Untested |
| Infrared | Android infrared service 1.0 | none planned yet | Untested |
| Suspend, deep sleep | | | Untested |

The stock `/vendor` was read on 2026-12-28. LineageOS 18.1's versions may differ.

## Parts in this phone
Read from the phone on 2026-12-28 under stock Android 10 (Verified). They are not tested under Sailfish.

| Part | Found |
| --- | --- |
| Touch | Novatek |
| Fingerprint | FPC, Android fingerprint service 2.1 |
| Accelerometer, gyroscope | BMI120 |
| Compass | AK09918 |
| Light, proximity | LTR578 |
| Cameras | 4 camera devices, camera service generation 1 |
| Hall switch | Present |
| Hardware version | 2.21.0 |
