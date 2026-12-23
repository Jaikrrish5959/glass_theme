#!/usr/bin/env python3
"""Copy the installed WhiteSur-dark desktop theme as WhiteSur-dark-clear (transparent top bar)."""
import gzip, io, shutil, xml.etree.ElementTree as ET
from pathlib import Path

themes = Path.home() / ".local/share/plasma/desktoptheme"
src, dst = themes / "WhiteSur-dark", themes / "WhiteSur-dark-clear"
if not dst.exists():
    shutil.copytree(src, dst)
    for name in ("metadata.desktop", "metadata.json"):
        f = dst / name
        if f.exists():
            f.write_text(f.read_text().replace("WhiteSur-dark", "WhiteSur-dark-clear"))
for rel in ("widgets/panel-background.svgz", "solid/widgets/panel-background.svgz"):
    raw = gzip.open(src / rel).read()
    for _, ns in ET.iterparse(io.BytesIO(raw), events=["start-ns"]):
        ET.register_namespace(*ns)
    root = ET.fromstring(raw)
    for e in root.iter():
        i = e.get("id", "")
        if i.startswith("north-") and "hint" not in i:
            # fully invisible would hide the widgets too, so keep 1%
            e.set("style", (e.get("style", "") + ";opacity:0.01").lstrip(";"))
    with gzip.open(dst / rel, "wb") as out:
        out.write(ET.tostring(root))
print("Created", dst)
