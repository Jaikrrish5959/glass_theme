#!/bin/sh
# Preview only: changes nothing. Closes after 60 seconds (or Alt+F4).
QML_XHR_ALLOW_FILE_READ=1 timeout 60 sddm-greeter-qt6 --test-mode --theme "$(dirname "$(readlink -f "$0")")/forest-glass"
