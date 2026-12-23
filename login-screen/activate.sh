#!/bin/sh
# Install the theme and switch the login screen from Plasma Login Manager to SDDM.
# Takes effect at the next reboot. Run with: sudo sh activate.sh
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo."; exit 1; }
SRC="$(dirname "$(readlink -f "$0")")/forest-glass"
DEST=/usr/share/sddm/themes/forest-glass
B=/var/backups/forest-glass-$(date +%F-%H%M%S)
mkdir -p "$B"
for f in /etc/sddm.conf /etc/sddm.conf.d "$DEST"; do [ ! -e "$f" ] || cp -a "$f" "$B/"; done
readlink /etc/systemd/system/display-manager.service > "$B/display-manager.txt"
echo "Backups: $B"

mkdir -p "$DEST" /etc/sddm.conf.d
cp -r "$SRC/." "$DEST/"
chmod -R u=rwX,go=rX "$DEST"
printf '[Theme]\nCurrent=forest-glass\n\n[General]\nGreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1\n' > /etc/sddm.conf.d/10-forest-glass.conf

systemctl disable plasmalogin.service
if ! systemctl enable sddm.service; then
    systemctl enable plasmalogin.service
    echo "Could not enable SDDM; kept Plasma Login Manager."; exit 1
fi
echo "Done. Reboot to see the new login screen."
