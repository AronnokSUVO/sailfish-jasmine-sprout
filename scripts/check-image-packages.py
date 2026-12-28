#!/usr/bin/env python3
"""Works out in about a minute whether the image's packages can be installed together.

Usage: check-image-packages.py ANDROID_ROOT VERSION
ANDROID_ROOT holds the unpacked image-input.tar. Needs python3-solv and createrepo-c.
Prints every reason the solver finds when they can't. The image build itself only names the last one.
"""
import re
import subprocess
import sys
import urllib.request
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import solv

root, version = Path(sys.argv[1]), sys.argv[2]
device = "jasmine_sprout"
base = "https://releases.jolla.com"
urls = {
    "jolla": f"{base}/releases/{version}/jolla/aarch64/",
    "hotfixes": f"{base}/releases/{version}/hotfixes/aarch64/",
    "adaptation-common": f"{base}/releases/{version}/jolla-hw/adaptation-common/aarch64/",
    "jolla-apps": f"{base}/jolla-apps/{version}/aarch64/",
    "customer-jolla": f"{base}/features/{version}/customers/jolla/aarch64/",
}
local = root / "droid-local-repo" / device
subprocess.run(["createrepo_c", "-q", str(local)], check=True)
urls["this port"] = local.resolve().as_uri() + "/"
work = Path("/tmp/image-packages")
work.mkdir(exist_ok=True)


def fetch(item):
    name, url = item
    ns = {"r": "http://linux.duke.edu/metadata/repo"}
    with urllib.request.urlopen(url + "repodata/repomd.xml", timeout=60) as f:
        href = ET.fromstring(f.read()).find("r:data[@type='primary']/r:location", ns).get("href")
    file = work / f"{name.replace(' ', '-')}-{Path(href).name}"
    with urllib.request.urlopen(url + href, timeout=60) as f:
        file.write_bytes(f.read())
    return name, file


pool = solv.Pool()
pool.setdisttype(solv.Pool.DISTTYPE_RPM)
pool.setarch("aarch64")
with ThreadPoolExecutor() as jobs:
    for name, file in jobs.map(fetch, urls.items()):
        repo = pool.add_repo(name)
        f = solv.xfopen(str(file))
        repo.add_rpmmd(f, None)
        f.close()
        print(f"{name}: {repo.nsolvables} packages")
pool.createwhatprovides()

kickstart = next((root / "hybris/droid-configs/installroot/usr/share/kickstarts").glob(f"*{device}*.ks"))
section = re.search(r"^%packages.*?\n(.*?)^%end", kickstart.read_text(), re.M | re.S)[1]
names = [n for n in section.split() if not n.startswith(("#", "-"))]
print(f"{kickstart.name} asks for: {' '.join(names)}")

wanted = []
for name in names:
    found = pool.select(name, solv.Selection.SELECTION_NAME | solv.Selection.SELECTION_PROVIDES)
    if found.isempty():
        sys.exit(f"Not found: {name}")
    wanted += found.jobs(solv.Job.SOLVER_INSTALL)
solver = pool.Solver()
solver.set_flag(solv.Solver.SOLVER_FLAG_IGNORE_RECOMMENDED, 1)
problems = solver.solve(wanted)
for problem in problems:
    print(f"\nProblem: {problem}")
    for rule in problem.findallproblemrules():
        for info in rule.allinfos():
            print(f"  {info.problemstr()}")
if problems:
    sys.exit(1)
new = solver.transaction().newsolvables()
print(f"\nAll fit: {len(new)} packages")
