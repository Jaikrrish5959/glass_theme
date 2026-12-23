#!/usr/bin/env python3
"""Copy the last-picked wallpaper (desktop or lock screen) to every other screen."""
import json, os, subprocess, sys, time
from pathlib import Path
from urllib.parse import unquote

HOME = Path.home()
STATE = HOME / ".local/share/wallsync/state.json"
SPLASH = HOME / ".local/share/plasma/look-and-feel/local.wallsplash/contents/splash"
LOGIN = Path("/var/lib/forest-glass")          # exists once enable-login.sh has run
LOCK = ["--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper",
        "--group", "org.kde.image", "--group", "General", "--key", "Image"]

def run(*cmd):
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.strip()

def resolve(value):
    """Turn a Plasma Image setting (path, URL or wallpaper package) into a file."""
    if not value:
        return ""
    p = Path(unquote(value[7:]) if value.startswith("file://") else value)
    if p.is_dir():
        images = [f for f in (p / "contents/images").glob("*") if f.is_file()]
        p = max(images, key=lambda f: f.stat().st_size) if images else p
    return str(p) if p.is_file() else ""

def desktop():
    js = ('var d=desktops()[0]; d.currentConfigGroup=["Wallpaper","org.kde.image","General"];'
          'if (d.wallpaperPlugin=="org.kde.image") print(d.readConfig("Image"))')
    return resolve(run("qdbus6", "org.kde.plasmashell", "/PlasmaShell",
                       "org.kde.PlasmaShell.evaluateScript", js))

def publish(src, folder):
    """Write src as folder/wallpaper.jpg without ever leaving a half-written file."""
    tmp = folder / ".new.jpg"
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", src, "-frames:v", "1",
                    "-q:v", "2", str(tmp)], check=True)
    tmp.chmod(0o644)
    tmp.replace(folder / "wallpaper.jpg")

def main():
    time.sleep(1)                               # let Plasma finish saving
    state = json.loads(STATE.read_text()) if STATE.exists() else {}
    d, l = desktop(), resolve(run("kreadconfig6", *LOCK))
    if d and d != state.get("desktop"):
        new = d
    elif l and l != state.get("lock"):
        new = l
    elif "--force" in sys.argv:
        new = d or l
    else:
        return
    if not new:
        return
    if new != d:
        run("plasma-apply-wallpaperimage", new)
    run("kwriteconfig6", *LOCK, "file://" + new)
    for folder in (SPLASH, LOGIN):
        if folder.is_dir():
            publish(new, folder)
    STATE.write_text(json.dumps({"desktop": new, "lock": new}))
    print("synced", new)

main()
