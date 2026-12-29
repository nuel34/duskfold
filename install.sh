#!/bin/bash
# Install Duskfold for this user. No root needed.
# Usage: ./install.sh                 install, and start it when idle
#        ./install.sh --no-autostart  install only
#        ./install.sh --remove        uninstall (your settings file is kept)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/duskfold.desktop"
bin="$HOME/.local/bin/duskfold"

if [[ ${1:-} == --remove ]]; then
  rm -f "$bin" "$autostart" "$data/applications/duskfold.desktop" "$data"/duskfold/{Face,overlay,window}.qml
  rmdir "$data/duskfold" 2>/dev/null || true
  echo "Removed."
  exit
fi

install -Dm755 duskfold "$bin"
install -Dm644 -t "$data/duskfold" qml/*.qml

entry() {
  mkdir -p "$(dirname "$1")"
  printf '[Desktop Entry]\nType=Application\nName=Duskfold\nComment=Folding-digit clock screensaver\nExec="%s"%s\nIcon=preferences-desktop-screensaver\nCategories=Utility;\n' "$bin" "$2" >"$1"
}
entry "$data/applications/duskfold.desktop" ""
if [[ ${1:-} == --no-autostart ]]; then
  rm -f "$autostart"
else
  entry "$autostart" " watch"
fi
echo "Installed. Try it with: $bin"
