#!/usr/bin/env python3
"""Check a LineageOS zip for the Mi A2 and unpack its partitions.

Usage: check-android-base.py ZIP OUT_DIR [PARTITION ...]

Prints what the zip would write to the phone, and unpacks the named partitions into OUT_DIR.
Every unpacked partition is compared with the checksum inside the zip.
"""
import bz2
import hashlib
import lzma
import os
import struct
import sys
import zipfile

# Partitions an Android system update may replace. Anything else is firmware, and older
# bootloader or modem firmware must never be flashed on this phone (rollback index 1).
SYSTEM = {"boot", "system", "vendor", "dtbo", "vbmeta", "product", "system_ext", "odm"}


def varint(data, at):
    value = shift = 0
    while True:
        byte = data[at]
        at += 1
        value |= (byte & 0x7F) << shift
        if byte < 0x80:
            return value, at
        shift += 7


def fields(data):
    """Read one protobuf message as {field number: [values]}."""
    found, at = {}, 0
    while at < len(data):
        key, at = varint(data, at)
        kind = key & 7
        if kind == 0:
            value, at = varint(data, at)
        elif kind == 2:
            size, at = varint(data, at)
            value, at = data[at:at + size], at + size
        elif kind in (1, 5):
            size = 8 if kind == 1 else 4
            value, at = data[at:at + size], at + size
        else:
            raise SystemExit(f"unexpected data in the update file (type {kind})")
        found.setdefault(key >> 3, []).append(value)
    return found


def unpack(stream, base, part, block, path):
    size, want = part["size"], part["hash"]
    with open(path, "w+b") as out:
        out.truncate(size)
        for raw in part["operations"]:
            op = fields(raw)
            kind = op.get(1, [0])[0]
            if kind == 6:  # ZERO
                continue
            stream.seek(base + op.get(2, [0])[0])
            data = stream.read(op.get(3, [0])[0])
            if kind == 1:
                data = bz2.decompress(data)
            elif kind == 8:
                data = lzma.decompress(data)
            elif kind != 0:
                raise SystemExit(f"{part['name']}: not a full update (operation {kind})")
            at = 0
            for extent in map(fields, op[6]):
                length = extent[2][0] * block
                out.seek(extent.get(1, [0])[0] * block)
                out.write(data[at:at + length])
                at += length
        out.seek(0)
        digest = hashlib.sha256()
        while chunk := out.read(1 << 22):
            digest.update(chunk)
    if digest.digest() != want:
        raise SystemExit(f"{part['name']}: checksum does not match")
    print(f"ok    {part['name']} unpacked, checksum matches")


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    path, out_dir, wanted = sys.argv[1], sys.argv[2], sys.argv[3:]
    os.makedirs(out_dir, exist_ok=True)
    failed = False
    with zipfile.ZipFile(path) as archive:
        bad = archive.testzip()
        if bad:
            raise SystemExit(f"damaged file in the zip: {bad}")
        metadata = archive.read("META-INF/com/android/metadata").decode()
        print(metadata)
        if "jasmine_sprout" not in metadata:
            print("WRONG not made for jasmine_sprout")
            failed = True
        with archive.open("payload.bin") as stream:
            magic, version, manifest_size, signature_size = struct.unpack(">4sQQI", stream.read(24))
            if magic != b"CrAU" or version != 2:
                raise SystemExit("not an Android update file")
            manifest = fields(stream.read(manifest_size))
            base = 24 + manifest_size + signature_size
            block = manifest.get(3, [4096])[0]
            parts = []
            for raw in manifest[13]:
                part = fields(raw)
                info = fields(part[7][0])
                parts.append({"name": part[1][0].decode(), "size": info[1][0],
                              "hash": info[2][0], "operations": part.get(8, [])})
            for part in parts:
                print(f"      writes {part['name']}: {part['size']} bytes")
            firmware = sorted({p["name"] for p in parts} - SYSTEM)
            if firmware:
                print("WRONG also writes firmware:", ", ".join(firmware))
                failed = True
            else:
                print("ok    writes no bootloader or modem firmware")
            for part in parts:
                if part["name"] in wanted:
                    unpack(stream, base, part, block, os.path.join(out_dir, part["name"] + ".img"))
            missing = set(wanted) - {p["name"] for p in parts}
            if missing:
                print("WRONG missing:", ", ".join(sorted(missing)))
                failed = True
    sys.exit(failed)


if __name__ == "__main__":
    main()
