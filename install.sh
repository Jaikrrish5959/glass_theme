#!/bin/sh
# Install the user-level pieces. No sudo. Install WhiteSur first (see README).
set -eu
cd "$(dirname "$(readlink -f "$0")")"
D=$HOME/.local/share
mkdir -p "$D/kwin/scripts" "$D/kwin/effects" "$D/plasma/plasmoids" "$D/plasma/look-and-feel" \
         "$D/konsole" "$D/icons" "$D/wallsync" "$HOME/.config/systemd/user" "$HOME/glass-lock"
cp -r kwin/topbar-push "$D/kwin/scripts/"
cp -r kwin/topbar-glide "$D/kwin/effects/"
cp -r widgets/local.logomenu widgets/local.appname "$D/plasma/plasmoids/"
sed -i "s#__HOME__#$HOME#g" "$D/plasma/plasmoids/local.logomenu/contents/ui/main.qml"
sed 's/#1793d1/#ffffff/Ig' /usr/share/pixmaps/archlinux-logo.svg > "$D/icons/arch-white.svg"
cp -r splash/local.wallsplash "$D/plasma/look-and-feel/"
for w in desktop-widgets/*/; do
    n=local.$(basename "$w")
    rm -rf "$D/plasma/plasmoids/$n"
    cp -r "$w" "$D/plasma/plasmoids/$n"
done
cp terminal/Glass.colorscheme terminal/Glass.profile "$D/konsole/"
cp wallpaper-sync/sync.py "$D/wallsync/"
cp wallpaper-sync/wallsync.path wallpaper-sync/wallsync.service "$HOME/.config/systemd/user/"
cp lock-screen/* "$HOME/glass-lock/"
[ ! -d "$D/plasma/desktoptheme/WhiteSur-dark" ] || python3 -I theme/make-clear-theme.py
systemctl --user daemon-reload || true
echo "Installed. Enable the pieces you want; see README.md."
