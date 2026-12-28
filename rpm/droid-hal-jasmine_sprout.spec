%define device jasmine_sprout
%define vendor xiaomi
%define vendor_pretty Xiaomi
%define device_pretty Mi A2

%define installable_zip 1
%define droid_target_aarch64 1

# Needed by the browser on Adreno graphics
%define android_config \
#define WANT_ADRENO_QUIRKS 1\
%{nil}

%define straggler_files \
/bt_firmware \
/bugreports \
/cache \
/d \
/dsp \
/firmware \
/persist \
/product \
/sdcard \
/system_ext \
/verity_key \
%{nil}

%define makefstab_skip_entries /dev/stune /dev/cpuset /sys/fs/pstore /dev/cpuctl

%include rpm/dhd/droid-hal-device.inc
