#!/usr/bin/env python3
"""Checks the finished image before it goes near the phone.

Usage: sudo check-image.py IMAGE_ZIP ROOTFS_DIR
Unpacks the system from the zip into the empty ROOTFS_DIR, and checks that everything
this port adds arrived in it. It cannot show that the phone starts.
"""
import hashlib
import os
import re
import subprocess
import sys
import zipfile
from pathlib import Path

port = Path(__file__).resolve().parent.parent
image, root = Path(sys.argv[1]), Path(sys.argv[2])
failed = 0


def check(name, good, detail=""):
    global failed
    failed += not good
    print(f"{'ok   ' if good else 'WRONG'} {name}{': ' + str(detail) if detail else ''}")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def text(path):
    file = root / path
    return file.read_text(errors="replace") if file.is_file() else ""


def there(path):
    return os.path.lexists(root / path)


with zipfile.ZipFile(image) as z:
    names = z.namelist()
    archives = [n for n in names if n.endswith(".tar.bz2")]
    check("one system archive in the zip", len(archives) == 1, archives)
    script = z.read("META-INF/com/google/android/updater-script").decode()
    boot = z.read("hybris-boot.img")
    writes = set(re.findall(r'"(/dev/block/[^"]+)"', script))
    allowed = {f"/dev/block/bootdevice/by-name/{p}" for p in ("boot_a", "userdata")}
    check("installer only touches boot_a and userdata", writes == allowed, sorted(writes))
    check("installer unpacks the archive in the zip", archives[0] in script)
    root.mkdir(parents=True, exist_ok=True)
    with z.open(archives[0]) as source:
        unpack = subprocess.Popen(["tar", "--numeric-owner", "-x", "-I", "lbzip2", "-C", str(root)],
                                  stdin=subprocess.PIPE)
        while chunk := source.read(1 << 22):
            unpack.stdin.write(chunk)
        unpack.stdin.close()
        check("system archive unpacks", unpack.wait() == 0)

release = text("etc/os-release") or text("usr/lib/os-release")
check("Sailfish OS 5.2.0.23", "5.2.0.23" in release and "sailfishos" in release)
boots = [p for p in (root / "boot").glob("*boot*.img") if sha(p.read_bytes()) == sha(boot)]
check("boot image matches the system's own copy", bool(boots), [p.name for p in boots])
size = sum(f.stat().st_size for f in root.rglob("*") if f.is_file() and not f.is_symlink())
print(f"      system size: {size / 1e9:.2f} GB, installer {image.stat().st_size / 1e9:.2f} GB")

sparse = port / "droid-configs/sparse"
wrong = []
for f in sorted(p for p in sparse.rglob("*") if p.is_symlink() or p.is_file()):
    rel = f.relative_to(sparse)
    target = root / rel
    if f.is_symlink():
        same = target.is_symlink() and os.readlink(target) == os.readlink(f)
    else:
        same = target.is_file() and target.read_bytes() == f.read_bytes()
    if not same:
        wrong.append(str(rel) + ("" if there(rel) else " (missing)"))
check("every settings file of this port is in place", not wrong, wrong)

# "name.arch url" per line, written by the image tool
listing = next(image.parent.glob("*.packages")).read_text()
packages = {re.sub(r"\.(aarch64|noarch|armv7hl)$", "", line.split()[0]) for line in listing.splitlines() if line.split()}
print(f"      {len(packages)} packages")
for f in (port / "droid-configs/patterns").glob("*adaptation*.inc"):
    asked = [n for n in re.findall(r"^Requires:\s*(\S+)", f.read_text(), re.M) if "%" not in n]
    # A newer package can stand in for this one, so look for the tool itself
    asked = [n for n in asked if n != "rfkill"]
    check("every hardware package is installed", not set(asked) - packages,
          sorted(set(asked) - packages))

hybris = "usr/libexec/droid-hybris/system"
for name, options in {
    "screen library": [f"{hybris}/lib64/libhwc2_compat_layer.so"],
    "camera bridge": [f"{hybris}/lib64/libdroidmedia.so", f"{hybris}/lib/libdroidmedia.so"],
    "camera service": [f"{hybris}/bin/minimediaservice"],
    "Android start program": ["usr/sbin/droid-hal-init", "sbin/droid-hal-init"],
    "modem settings": ["etc/ofono/binder.conf"],
    "Android start-up service": ["usr/lib/systemd/system/graphical.target.wants/droid-hal-init.service"],
    "radio switch tool": ["usr/sbin/rfkill", "usr/bin/rfkill", "sbin/rfkill"],
    "system mount list": ["usr/lib/systemd/system/vendor.mount", "lib/systemd/system/vendor.mount"],
}.items():
    found = [p for p in options if there(p)]
    check(name, bool(found), found or options)
mounts = "\n".join(p.read_text() for d in ("usr/lib/systemd/system", "lib/systemd/system")
                   for p in (root / d).glob("*.mount") if p.is_file())
sources = set(re.findall(r"^What=(/dev/\S+)", mounts, re.M))
check("Android partitions are the slot A ones", any("vendor_a" in s for s in sources)
      and not any(s.endswith("_b") for s in sources), sorted(sources))
database = root / "etc/dconf/db/vendor"
check("camera buttons are in the settings database",
      database.is_file() and b"backCameraLabels" in database.read_bytes())
users = sorted(str(p.relative_to(root)) for d in ("etc", "usr/lib/startup", "usr/lib/oneshot.d", "usr/lib/user-managerd", "usr/lib/sailfish-setup")
               for p in (root / d).rglob("*") if p.is_file() and not p.is_symlink() and b"defaultuser" in p.read_bytes())
print("      files that name the user account:", users)
modules = [p.name for p in (root / "lib/modules").glob("*")] if there("lib/modules") else []
check("kernel modules folder", any(m.startswith("4.4.302") for m in modules), modules)
print(f"\nWrong: {failed}")
sys.exit(failed > 0)
