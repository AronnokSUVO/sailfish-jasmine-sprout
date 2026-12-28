#!/usr/bin/env python3
"""Turns Jolla's installable zip into one that TWRP on the Mi A2 can install.

Usage: repack-image.py ZIP NEW_ZIP
TWRP there has no bzip2 and only a small tar, so the system becomes a plain tar with
numbers only as owners; the zip compresses it. The installer is this port's own script.
"""
import sys
import tarfile
import zipfile
from pathlib import Path

port = Path(__file__).resolve().parent.parent
old, new = sys.argv[1:]


def packed(name, mode=0o644):
    info = zipfile.ZipInfo(name)
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = mode << 16
    return info


with zipfile.ZipFile(old) as z, zipfile.ZipFile(new, "w", zipfile.ZIP_DEFLATED) as out:
    archive, = [n for n in z.namelist() if n.endswith(".tar.bz2")]
    out.writestr(packed("META-INF/com/google/android/update-binary", 0o755),
                 (port / "installer/update-binary").read_bytes())
    out.writestr(packed("hybris-boot.img"), z.read("hybris-boot.img"))
    count = 0
    with z.open(archive) as source, tarfile.open(fileobj=source, mode="r|bz2") as system, \
            out.open(packed(archive.removesuffix(".bz2")), "w", force_zip64=True) as target, \
            tarfile.open(fileobj=target, mode="w|", format=tarfile.GNU_FORMAT) as plain:
        for entry in system:
            if entry.pax_headers.keys() - {"mtime", "atime", "ctime", "path", "linkpath", "size"}:
                sys.exit(f"{entry.name} has properties that would be lost: {entry.pax_headers}")
            entry.pax_headers = {}
            entry.mtime = int(entry.mtime)
            entry.uname = entry.gname = ""
            plain.addfile(entry, system.extractfile(entry) if entry.isreg() else None)
            count += 1
    if zipfile.ZipFile.getinfo(out, archive.removesuffix(".bz2")).file_size >= 1 << 32:
        sys.exit("The system is too large for TWRP's unzip")
print(f"{count} entries repacked")
