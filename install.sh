#!/bin/bash
# Install Duskfold for this user. No root needed.
# Usage: ./install.sh                 install, and start it when idle
#        ./install.sh --no-autostart  install only
#        ./install.sh --remove        uninstall (your settings file is kept)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bin="$HOME/.local/bin/duskfold"
icon="$data/icons/hicolor/scalable/apps/duskfold.svg"

if [[ ${1:-} == --remove ]]; then
  [[ ! -x $bin ]] || "$bin" autostart off
  rm -f "$bin" "$icon" "$data"/applications/duskfold{,-settings}.desktop "$data"/duskfold/{Face,overlay,window,settings}.qml "$data"/duskfold/fonts/{texgyreheroscn-bold.otf,GUST-FONT-LICENSE.txt,README.txt}
  rmdir "$data/duskfold/fonts" "$data/duskfold" 2>/dev/null || true
  echo "Removed."
  exit
fi

install -Dm755 duskfold "$bin"
install -Dm644 -t "$data/duskfold" qml/*.qml
install -Dm644 -t "$data/duskfold/fonts" qml/fonts/*
install -Dm644 share/duskfold.svg "$icon"
for name in duskfold duskfold-settings; do
  # The launcher may not know ~/.local/bin, so name the command in full.
  mkdir -p "$data/applications"
  sed -e "s|^Exec=duskfold|Exec=\"$bin\"|" -e "s|^TryExec=.*|TryExec=$bin|" "share/$name.desktop" >"$data/applications/$name.desktop"
done
if [[ ${1:-} == --no-autostart ]]; then
  rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/duskfold.desktop"
else
  "$bin" autostart on
fi
echo "Installed. Try it with: $bin"
