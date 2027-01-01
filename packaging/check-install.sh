#!/bin/bash
# In a clean container: install the package from /dist, then use the real clock on a hidden X11 screen.
set -euo pipefail
. /etc/os-release
case "$ID" in
  debian | ubuntu) export DEBIAN_FRONTEND=noninteractive
    apt-get update -q; apt-get install -y -q /dist/*.deb xvfb xauth ;;
  fedora) dnf install -y -q /dist/*.rpm xorg-x11-server-Xvfb xorg-x11-xauth util-linux ;;
  arch) pacman -Syu --noconfirm xorg-server-xvfb xorg-xauth xprintidle ttf-dejavu; pacman -U --noconfirm /dist/*.pkg.tar.zst ;;
esac
useradd -m tester
cat >/tmp/use.sh <<'X'
set -eu
export XDG_RUNTIME_DIR=$HOME/run QT_QUICK_BACKEND=software; mkdir -pm 700 "$XDG_RUNTIME_DIR"
pidfile=$(echo "$XDG_RUNTIME_DIR/duskfold-$UID-$DISPLAY.pid")
shown() { [[ -e $pidfile ]] && grep -qa window.qml "/proc/$(cat "$pidfile")/cmdline"; }
within() { local i; for ((i = 0; i < $1 * 5; i++)); do "${@:2}" && return; sleep 0.2; done; return 1; }
duskfold --version
duskfold >clock.log 2>&1 & sleep 4
shown || { echo "The clock did not stay open"; cat clock.log; exit 1; }
duskfold stop; cat clock.log
! grep -iE "error|not installed|unavailable|cannot assign|unable to assign" clock.log
echo "Opens and closes: ok"
timeout 5 bash -c 'duskfold settings' >settings.log 2>&1 || [[ $? == 124 ]]
! grep -iE "error|not installed|unavailable" settings.log
duskfold watch 2 & watcher=$!
within 15 shown || { echo "The clock did not appear when idle"; exit 1; }
echo "Appears when idle: ok"
duskfold stop; kill "$watcher"
X
su tester -c 'cd && xvfb-run -a bash /tmp/use.sh'
case "$ID" in
  debian | ubuntu) apt-get remove -y -q duskfold ;;
  fedora) dnf remove -y -q duskfold ;;
  arch) pacman -R --noconfirm duskfold ;;
esac
[[ ! -e /usr/bin/duskfold && ! -e /usr/share/duskfold ]]
echo "Uninstalls: ok"
