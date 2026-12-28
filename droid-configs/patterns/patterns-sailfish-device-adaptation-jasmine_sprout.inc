%package -n patterns-sailfish-device-adaptation-jasmine_sprout
Summary: Jolla HW Adaptation jasmine_sprout
Requires: droid-hal-jasmine_sprout
Requires: droid-hal-jasmine_sprout-detritus
Requires: droid-hal-jasmine_sprout-img-boot
Requires: droid-hal-jasmine_sprout-kernel-modules
Requires: droid-config-jasmine_sprout-sailfish
Requires: droid-config-jasmine_sprout-pulseaudio-settings
Requires: droid-config-jasmine_sprout-policy-settings
Requires: droid-config-jasmine_sprout-preinit-plugin
Requires: droid-config-jasmine_sprout-flashing
Requires: droid-config-jasmine_sprout-bluez5
Requires: droid-hal-version-jasmine_sprout

# Hybris packages
Requires: libhybris-libEGL
Requires: libhybris-libGLESv2
Requires: libhybris-libwayland-egl

# Sensors
Requires: hybris-libsensorfw-qt5-binder

# Vibra
Requires: ngfd-plugin-native-vibrator
Requires: libngf-qt5-qtfeedback

# Needed for /dev/touchscreen symlink
Requires: qt5-plugin-generic-evdev

# Audio (Android 11 Qualcomm HIDL + dummy AudioFlinger passthrough)
Requires: pulseaudio-modules-droid
Requires: pulseaudio-modules-droid-hidl
Requires: audiosystem-passthrough-dummy-af

# for audio recording to work:
Requires: qt5-qtmultimedia-plugin-mediaservice-gstmediacapture

# Graphics
Requires: qt5-qtwayland-wayland_egl
Requires: qt5-qpa-hwcomposer-plugin
Requires: qtscenegraph-adaptation

# Media / Camera via droidmedia
Requires: droidmedia
Requires: gstreamer1.0-droid
Obsoletes: gmp-droid

# Notification LEDs
Requires: mce-plugin-libhybris

# Bluetooth via Android binder HAL
Requires: bluebinder

# USB mode controller
Requires: usb-moded

# RF kill
Requires: rfkill

# For GPS
Requires: geoclue-provider-hybris-binder

# Suspend with Wi-Fi on
Requires: sailfish-connman-plugin-suspend

# Calls, messages and mobile data
Requires: ofono-binder-plugin
# Stands in for Android's netd, which Qualcomm's data service expects
Requires: dummy_netd

# Torch: the switch, and the service that turns on the camera flash
Requires: droidmedia-flashlight
Requires: jolla-settings-system-flashlight

# Device lock with fingerprint (Android fingerprint service 2.1).
# It replaces jolla-devicelock-daemon-encsfa: the two conflict.
Requires: sailfish-fpd
Requires: sailfish-devicelock-fpd
Requires: sailfish-fpd-slave-binder

%description -n patterns-sailfish-device-adaptation-jasmine_sprout
Pattern with packages for jasmine_sprout HW Adaptation

%files -n patterns-sailfish-device-adaptation-jasmine_sprout
