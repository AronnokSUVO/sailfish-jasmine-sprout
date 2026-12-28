# Build

## Kernel only (works, about 10 minutes on 4 cores)

Needs x86-64 Linux with bison, flex, bc and libssl-dev, and these compilers from LineageOS on GitHub:

| Folder | Repository | Branch |
| --- | --- | --- |
| `clang` | `android_prebuilts_clang_kernel_linux-x86_clang-r416183b` | `lineage-20.0` |
| `gcc64` | `android_prebuilts_gcc_linux-x86_aarch64_aarch64-linux-android-4.9` | `lineage-17.1`, or default |
| `gcc32` | `android_prebuilts_gcc_linux-x86_arm_arm-linux-androideabi-4.9` | `lineage-17.1`, or default |

    kernel/build-kernel.sh KERNEL_SOURCE clang gcc64 gcc32 OUT

The kernel commit is in `manifest/jasmine_sprout.xml`. Add `CONFIG_ONLY=1` in front to check only the options.

## Android parts (works, about 70 minutes on GitHub)

The `Build Android parts` workflow downloads the source, runs `scripts/prepare-tree.sh` and builds `hybris-hal`.
It saves the exact source versions it used as `exact-sources.xml`.

## Sailfish SDK (works)

`scripts/install-sailfish-sdk.sh` installs the Platform SDK, tooling and aarch64 target for 5.2.0.23 on x86-64 Linux, then compiles and runs a test program.
The `Check the Sailfish SDK` workflow runs it on GitHub.

## Sailfish packages

The `Build Sailfish packages` workflow takes the newest saved Android parts, installs the SDK and runs `scripts/build-sailfish-packages.sh`. It takes about 25 minutes.
Package sources are pinned in `scripts/sailfish-sources.list`.

## Image

The `Build Sailfish image` workflow starts after a successful package build and runs `scripts/build-sailfish-image.sh`. It can also be started alone, and then uses the newest saved packages.
The result is the `sailfish-image` download: a zip for TWRP, its package list and `SHA256SUMS`. `Check the image` then looks inside it. INSTALL.md has the install steps.
