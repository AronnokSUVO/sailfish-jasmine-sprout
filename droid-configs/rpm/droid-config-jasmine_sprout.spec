%define device jasmine_sprout
%define vendor xiaomi
%define vendor_pretty Xiaomi
%define device_pretty Mi A2

%define community_adaptation 1
%define android_version_major 11

# 1080x2160 at about 403 ppi
%define pixel_ratio 1.75

# The modem settings in /etc/ofono come from this package
Provides: ofono-configs
Obsoletes: ofono-configs-mer
Obsoletes: ofono-configs-binder

%include droid-configs-device/droid-configs.inc
%include patterns/patterns-sailfish-device-adaptation-jasmine_sprout.inc
%include patterns/patterns-sailfish-device-configuration-jasmine_sprout.inc
