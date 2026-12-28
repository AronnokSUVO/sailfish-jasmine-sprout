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

## Android parts (not run yet)

The `Build Android parts` workflow downloads the source, runs `scripts/prepare-tree.sh` and builds `hybris-hal`.
It saves the exact source versions it used as `exact-sources.xml`.

## Sailfish packages and image (not written yet)

Needs the output of the step above and the Sailfish Platform SDK.
