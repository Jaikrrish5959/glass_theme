#!/bin/sh
# Go back to Plasma Login Manager. Run with: sudo sh revert.sh
set -eu
systemctl disable sddm.service
systemctl enable plasmalogin.service
rm -f /etc/sddm.conf.d/10-forest-glass.conf
echo "Restored. Now run: sudo reboot"
