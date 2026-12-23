#!/bin/sh
# Run once with sudo: lets your account change the login screen's picture (nothing else).
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo."; exit 1; }
U=${SUDO_USER:?run with sudo}
THEME=/usr/share/sddm/themes/forest-glass
DIR=/var/lib/forest-glass
B=/var/backups/forest-glass-sync-$(date +%F-%H%M%S)
mkdir -p "$B"; cp -a "$THEME/backgrounds" "$B/"; echo "Backup: $B"
install -d -o "$U" -g "$U" -m 755 "$DIR"
cp /home/$U/.local/share/plasma/look-and-feel/local.wallsplash/contents/splash/wallpaper.jpg "$DIR/wallpaper.jpg"
chown "$U:$U" "$DIR/wallpaper.jpg"; chmod 644 "$DIR/wallpaper.jpg"
rm -rf "$THEME/backgrounds"
ln -s "$DIR" "$THEME/backgrounds"
echo "Done. The login screen now follows your wallpaper."
