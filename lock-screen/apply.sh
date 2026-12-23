#!/bin/sh
# Use the glass lock screen. No sudo. Run again after a Plasma update.
set -eu
DEST=$HOME/.local/share/plasma/shells/org.kde.plasma.desktop
rm -rf "$DEST"
mkdir -p "${DEST%/*}"
cp -r /usr/share/plasma/shells/org.kde.plasma.desktop "$DEST"
cp "$HOME/glass-lock/LockScreen.qml" "$DEST/contents/lockscreen/LockScreen.qml"
cp "$HOME/glass-lock/eye.svg" "$HOME/glass-lock/eye-off.svg" "$DEST/contents/lockscreen/"
echo "Glass lock screen is on. Press Meta+L."
