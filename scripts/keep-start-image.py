#!/usr/bin/env python3
"""Makes the kernel in a boot image ignore the bootloader's "skip_initramfs".

Usage: keep-start-image.py hybris-boot.img NEW.img

Two-slot phones start Android from the system partition, so the bootloader tells
the kernel to skip the start image. Sailfish needs its start image. The option is
renamed inside the kernel; everything else in the boot image stays the same.
"""
import gzip
import hashlib
import struct
import sys
import zlib
from pathlib import Path


def pages(size, page):
    return (size + page - 1) // page * page


def split(img):
    if img[:8] != b"ANDROID!":
        sys.exit("Not an Android boot image")
    ksize, _, rsize, _, ssize, _, _, page, version = struct.unpack("<9I", img[8:44])
    if version > 1 or ssize:
        sys.exit(f"Boot image layout not supported (header {version}, second part {ssize} bytes)")
    if version == 1 and struct.unpack("<I", img[1632:1636])[0]:
        sys.exit("Boot images with a recovery dtbo are not supported")
    ramdisk_at = page + pages(ksize, page)
    end = ramdisk_at + pages(rsize, page)
    if any(img[end:]):
        sys.exit("Unexpected data after the start image")
    return version, page, img[page:page + ksize], img[ramdisk_at:ramdisk_at + rsize]


def unpack_kernel(blob):
    unpack = zlib.decompressobj(31)
    return unpack.decompress(blob), unpack.unused_data


def main(source, target):
    img = Path(source).read_bytes()
    version, page, kernel, ramdisk = split(img)
    plain, dtb = unpack_kernel(kernel)
    if plain.count(b"skip_initramfs\0") != 1 or dtb[:4] != b"\xd0\x0d\xfe\xed":
        sys.exit("Kernel is not the expected one, or was already changed")
    fixed = plain.replace(b"skip_initramfs\0", b"want_initramfs\0")
    kernel = gzip.compress(fixed, 9, mtime=0) + dtb

    header = bytearray(img[:page])
    header[8:12] = struct.pack("<I", len(kernel))
    digest = hashlib.sha1()
    for part in (kernel, ramdisk, b""):
        digest.update(part + struct.pack("<I", len(part)))
    if version == 1:
        digest.update(struct.pack("<I", 0))
    header[576:608] = digest.digest().ljust(32, b"\0")

    new = bytes(header)
    for part in (kernel, ramdisk):
        new += part.ljust(pages(len(part), page), b"\0")
    Path(target).write_bytes(new)

    # Read the result back and compare every part with the original.
    _, _, kernel2, ramdisk2 = split(Path(target).read_bytes())
    plain2, dtb2 = unpack_kernel(kernel2)
    changed = [i for i in range(len(plain)) if plain[i] != plain2[i]] if len(plain) == len(plain2) else None
    if ramdisk2 != ramdisk or dtb2 != dtb or changed is None or len(changed) != 4:
        sys.exit("Check failed: more than the option name changed")
    print(f"Changed {len(changed)} bytes in the kernel; start image and device tree are identical")
    print(f"{hashlib.sha256(new).hexdigest()}  {target}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
