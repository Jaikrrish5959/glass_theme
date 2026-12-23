# Glass theme for Arch Linux + KDE Plasma 6 (Wayland)

macOS-style desktop with frosted-glass lock and login screens.

| Folder | What it is |
|---|---|
| `lock-screen/` | Glass Plasma lock screen with a gliding sheet and show-password button |
| `login-screen/` | Matching SDDM theme, with preview, activate and revert scripts |
| `splash/` | Animated splash using your wallpaper |
| `kwin/` | Top bar that slides in and pushes windows down |
| `widgets/` | Arch logo power menu and active app name |
| `desktop-widgets/` | Glass clock, system monitor, music player with cover art, to-do list, and a top bar on/off menu |
| `wallpaper-sync/` | Keeps desktop, lock, splash and login wallpapers the same |
| `terminal/` | Transparent Konsole and kitty settings |
| `plasma-config/` | Snapshot of the Plasma settings, for reference |

Wallpapers are not included.

## Install

1. `sudo pacman -S --needed git kvantum sassc inter-font ttf-jetbrains-mono sddm`
2. Clone and run `install.sh` from WhiteSur-kde (`-c dark`), WhiteSur-icon-theme,
   WhiteSur-cursors and WhiteSur-gtk-theme (`-c dark -l`), all by vinceliuice.
3. `sh install.sh`
4. Enable what you want:
   - Lock screen: `sh ~/glass-lock/apply.sh`
   - Top bar: `kwriteconfig6 --file kwinrc --group Plugins --key topbar-pushEnabled true`,
     the same for `topbar-glideEnabled`, then `qdbus6 org.kde.KWin /KWin reconfigure`
   - Wallpaper sync: `systemctl --user enable --now wallsync.path`
   - Splash: System Settings, Splash Screen, "Wallpaper only" (put a `wallpaper.jpg`
     in its `contents/splash/` folder, or let wallpaper sync do it)
   - Widgets: add "Logo Menu", "Active App Name" and "Desktop Widgets" to a top panel
   - Desktop widgets: turn them on from the "Desktop Widgets" button, then
     `systemctl --user restart plasma-plasmashell` if they do not appear

Desktop widgets drag with the mouse and snap into line. Hover one and click the
diamond button to change its shape. The to-do list is saved in `~/.config/glass-todo.ini`.

## Login screen

Put a picture in `login-screen/forest-glass/backgrounds/`, then run
`sh login-screen/preview.sh`. If it looks right, `sudo sh login-screen/activate.sh`.
This switches the display manager to SDDM from Plasma Login Manager.

If it fails to appear: Ctrl+Alt+F3, sign in, `sudo sh login-screen/revert.sh`, `sudo reboot`.
