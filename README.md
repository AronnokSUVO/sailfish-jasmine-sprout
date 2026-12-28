# Sailfish OS for the Xiaomi Mi A2 (jasmine_sprout)

An unfinished port of current Sailfish OS. **Nothing here has been installed on a phone yet.**

- Android base: LineageOS 18.1 (Android 11), through `mer-hybris/android` branch `hybris-18.1`
- Kernel: LineageOS `lineage-18.1`, Linux 4.4.302, plus `kernel/sailfish.config`
- Installs to slot A only, because the partition numbers in `patches/` are for slot A

## Layout

| Path | Contents |
| --- | --- |
| `manifest/` | Source code list for `repo` |
| `kernel/` | Sailfish kernel options and a standalone build script |
| `patches/` | Changes to the LineageOS device files, and partition numbers |
| `rpm/`, `hal-version/`, `droid-configs/` | Sailfish packages and Mi A2 settings |
| `scripts/prepare-tree.sh` | Applies all of this to a downloaded source tree |
| `.github/workflows/` | Hosted build |

## Status

- [x] Kernel options (compiles, not started on a phone)
- [ ] Android parts (`Build Android parts` workflow, not run yet)
- [ ] Sailfish packages and image
- [ ] First start on the phone

Based on work by [SailfishOS-MI-A2](https://github.com/SailfishOS-MI-A2),
[sailfishos-X01BD](https://github.com/ajaysinha990/sailfishos-X01BD), LineageOS and mer-hybris.
