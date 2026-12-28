#!/usr/bin/env python3
"""Checks the built boot image and Android parts without a phone. Usage: check-boot-image.py ANDROID_ROOT"""
import gzip
import re
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

root = Path(sys.argv[1])
out = root / "out/target/product/jasmine_sprout"
failed = []


def check(ok, what):
    print(("ok    " if ok else "WRONG ") + what)
    if not ok:
        failed.append(what)


img = (out / "hybris-boot.img").read_bytes()
ksize, _, rsize, _, _, _, _, page, version = struct.unpack("<9I", img[8:44])
cmdline = img[64:576].split(b"\0")[0].decode() + img[608:1632].split(b"\0")[0].decode()
check(img[:8] == b"ANDROID!", f"Android boot image, header {version}, page size {page}")
os_version = struct.unpack("<I", img[44:48])[0]
patch = f"{(os_version >> 4 & 0x7f) + 2000}-{os_version & 0xf:02}"
check(os_version >> 25 == 11 and patch == "2023-12",
      f"Android {os_version >> 25}, patch level {patch}; must match the installed LineageOS or key storage fails")
check(len(img) <= 64 * 1024 * 1024, f"fits the 64 MiB boot partition ({len(img)} bytes)")
print("      command line:", cmdline)
check("androidboot.selinux=permissive" in cmdline, "Android security set to permissive")
check("androidboot.usbcontroller=a800000.dwc3" in cmdline, "USB controller named, for access over USB")

unpack = zlib.decompressobj(31)
kernel = unpack.decompress(img[page:page + ksize])
check(b"Linux version 4.4.302" in kernel, "kernel is Linux 4.4.302")
check(b"skip_initramfs\0" not in kernel, "kernel ignores the bootloader's skip_initramfs")
check(unpack.unused_data[:4] == b"\xd0\x0d\xfe\xed", "device tree follows the kernel")
check(b"jasmine" in unpack.unused_data.lower() or b"MTP" in unpack.unused_data, "device tree names the board")
for model in sorted(set(re.findall(rb"Qualcomm Technologies, Inc[^\0]{0,80}", unpack.unused_data))):
    print("      board:", model.decode(errors="replace"))

start = page + (ksize + page - 1) // page * page
with tempfile.TemporaryDirectory() as tmp:
    subprocess.run(["cpio", "-idm", "--quiet", "--no-absolute-filenames"], cwd=tmp, check=False,
                   input=gzip.decompress(img[start:start + rsize]), stderr=subprocess.DEVNULL)
    init = (Path(tmp) / "init").read_text()
    busybox = (Path(tmp) / "bin/busybox").read_bytes()
data = re.search(r"^DATA_PARTITION=(.*)$", init, re.M)[1]
check(data == "/dev/mmcblk0p69", f"start script opens user data on {data}")
check("%" not in "".join(re.findall(r"^(?:BOOTLOGO|DATA_PARTITION|DEFAULT_OS|ALWAYSDEBUG)=(.*)$", init, re.M)),
      "start script has no unfilled settings")
check(busybox[:4] == b"\x7fELF", "busybox is in the start image")

config = (out / "obj/KERNEL_OBJ/.config").read_text()
for line in (root / "../sailfish.config").resolve().read_text().splitlines() if (root / "../sailfish.config").exists() else []:
    if line.startswith("CONFIG_"):
        check(line in config, "kernel option " + line)

updater = (out / "hybris-updater-script").read_text()
print("--- installer script\n" + updater)
check("jasmine_sprout" in updater, "installer only accepts jasmine_sprout")
check("by-name/boot_a" in updater or "mmcblk0p62" in updater, "installer writes the boot image to slot A by name")

fstab = "".join(p.read_text() for p in root.glob("device/xiaomi/jasmine_sprout/rootdir/etc/fstab.qcom"))
for name in ("system", "vendor", "modem", "bluetooth", "dsp"):
    check(re.search(rf"by-name/{name}_a\s", fstab) is not None, f"mount list names slot A for {name}")

print("--- top folder of the Android parts")
print("\n".join(sorted(f"{p.name} -> {p.readlink()}" if p.is_symlink() else p.name for p in (out / "root").iterdir())))
for lib in ("libEGL.so", "libhwc2_compat_layer.so", "libselinux_stubs.so", "libsurfaceflinger.so"):
    check((out / "system/lib64" / lib).exists(), f"library {lib}")
print("linker config:", [str(p.relative_to(out)) for p in out.rglob("linkerconfig*")][:5])
print("Android runtime:", [str(p.relative_to(out)) for p in out.rglob("bionic/libc.so")][:5])
if failed:
    sys.exit(f"{len(failed)} checks failed")
