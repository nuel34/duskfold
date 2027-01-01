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
icon="$data/icons/hicolor/scalable/apps/duskfold.svg"

if [[ ${1:-} == --remove ]]; then
  rm -f "$bin" "$icon" "$autostart" "$data"/applications/duskfold{,-settings}.desktop "$data"/duskfold/{Face,overlay,window,settings}.qml "$data"/duskfold/fonts/{texgyreheroscn-bold.otf,GUST-FONT-LICENSE.txt,README.txt}
  rmdir "$data/duskfold/fonts" "$data/duskfold" 2>/dev/null || true
  echo "Removed."
  exit
fi

install -Dm755 duskfold "$bin"
install -Dm644 -t "$data/duskfold" qml/*.qml
install -Dm644 -t "$data/duskfold/fonts" qml/fonts/*
install -Dm644 duskfold.svg "$icon"

entry() {
  mkdir -p "$(dirname "$1")"
  printf '[Desktop Entry]\nType=Application\nName=%s\nComment=Folding-digit clock screensaver\nExec="%s"%s\nIcon=duskfold\nCategories=Utility;\n' "$3" "$bin" "$2" >"$1"
}
entry "$data/applications/duskfold.desktop" "" "Duskfold"
entry "$data/applications/duskfold-settings.desktop" " settings" "Duskfold Settings"
if [[ ${1:-} == --no-autostart ]]; then
  rm -f "$autostart"
else
  entry "$autostart" " watch" "Duskfold"
fi
echo "Installed. Try it with: $bin"
