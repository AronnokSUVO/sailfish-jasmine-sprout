#!/usr/bin/env python3
"""Checks that every package the Mi A2 patterns ask for exists.

Usage: check-package-names.py VERSION [EXTRA_NAME...]
Looks in Jolla's package lists for that Sailfish version and in the packages this
port builds (LOCAL below). Extra names are only looked up and reported.
"""
import glob
import gzip
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

version, extras = sys.argv[1], sys.argv[2:]
root = Path(__file__).resolve().parent.parent
device = "jasmine_sprout"
base = "https://releases.jolla.com"
repos = {
    "jolla": f"{base}/releases/{version}/jolla/aarch64/",
    "hotfixes": f"{base}/releases/{version}/hotfixes/aarch64/",
    "adaptation-common": f"{base}/releases/{version}/jolla-hw/adaptation-common/aarch64/",
    "jolla-apps": f"{base}/jolla-apps/{version}/aarch64/",
    "customer-jolla": f"{base}/features/{version}/customers/jolla/aarch64/",
}
# Built by scripts/build-sailfish-packages.sh
LOCAL = {
    "bluebinder", "audiosystem-passthrough", "audiosystem-passthrough-dummy-af", "droidmedia",
    "geoclue-provider-hybris-binder", "gstreamer1.0-droid", "hybris-libsensorfw-qt5-binder",
    "libhybris-libEGL", "libhybris-libGLESv2", "libhybris-libwayland-egl", "mce-plugin-libhybris",
    "pulseaudio-modules-droid", "pulseaudio-modules-droid-hidl", "qt5-qpa-hwcomposer-plugin",
}
ns = {"r": "http://linux.duke.edu/metadata/repo", "c": "http://linux.duke.edu/metadata/common",
      "rpm": "http://linux.duke.edu/metadata/rpm"}


def fetch(url):
    with urllib.request.urlopen(url, timeout=120) as f:
        return f.read()


provides = {}
for name, url in repos.items():
    try:
        md = ET.fromstring(fetch(url + "repodata/repomd.xml"))
        href = md.find("r:data[@type='primary']/r:location", ns).get("href")
        data = fetch(url + href)
        primary = ET.fromstring(gzip.decompress(data) if href.endswith(".gz") else data)
    except Exception as e:
        print(f"repository {name}: not available ({e})")
        continue
    pkgs = primary.findall("c:package", ns)
    print(f"repository {name}: {len(pkgs)} packages")
    for p in pkgs:
        pname = p.find("c:name", ns).text
        ver = p.find("c:version", ns).get("ver")
        for e in [None, *p.findall("c:format/rpm:provides/rpm:entry", ns)]:
            provides.setdefault(pname if e is None else e.get("name"), []).append((name, pname, ver))

icon = "1.75"  # from pixel_ratio in the droid-config spec
wanted = {}
for f in glob.glob(str(root / "droid-configs/patterns/*.inc")):
    for m in re.finditer(r"^Requires:\s*(\S+)", Path(f).read_text(), re.M):
        wanted[m[1].replace("%{icon_res}", icon)] = Path(f).name

missing = []
for name in sorted(wanted):
    if name in provides:
        r, p, v = provides[name][0]
        print(f"  ok       {name}  ({p} {v}, {r})")
    elif name in LOCAL or device in name:
        print(f"  local    {name}")
    else:
        print(f"  MISSING  {name}")
        missing.append(name)
print("Lookups:")
for pattern in extras:
    hits = sorted({(p, v, r) for n, l in provides.items() if re.search(pattern, n) for r, p, v in l})
    print(f"  {pattern}: " + (", ".join(f"{p} {v} [{r}]" for p, v, r in hits[:25]) or "nothing"))
sys.exit(1 if missing else 0)
