#!/bin/bash
# Tests the duskfold command in an empty home folder, with stand-ins for Qt and swayidle.
set -u
cd "$(dirname "$(realpath "$0")")/.."
home=$(mktemp -d); trap 'rm -rf "$home"' EXIT
mkdir -p "$home"/{bin,run}; chmod 700 "$home/run"
cat >"$home/bin/swayidle" <<'X'
#!/bin/bash
echo "start $3" >>"$HOME/log"; trap 'echo stop >>"$HOME/log"; exit' TERM; while :; do sleep 0.1; done
X
# The stand-in settings window "chooses" whatever is in the file.
cat >"$home/bin/qml6" <<'X'
#!/bin/bash
echo "${*: -2:1}" >"$HOME/problem"
while IFS= read -r line; do echo "qml: $line" >&2; done <"$HOME/choices"
X
printf '#!/bin/bash\nexit 1\n' >"$home/bin/gdbus"
chmod +x "$home"/bin/*
run() { env -u HYPRLAND_INSTANCE_SIGNATURE -u XDG_DATA_HOME HOME="$home" XDG_CONFIG_HOME="$home/.config" XDG_RUNTIME_DIR="$home/run" WAYLAND_DISPLAY=test PATH="$home/bin:$PATH" "$@"; }
choose() { printf '%s\n' "$@" >"$home/choices"; run "$cmd" settings; sleep 0.7; }
settings="$home/.config/duskfold/settings"
autostart="$home/.config/autostart/duskfold.desktop"
cmd="$home/.local/bin/duskfold"
failed=0
check() { if [[ $2 == "$3" ]]; then echo "ok    $1"; else echo "FAIL  $1: expected '$3', got '$2'"; failed=1; fi; }
last() { tail -1 "$home/log" 2>/dev/null; }

run ./install.sh --no-autostart >/dev/null
check "installs without autostart" "$([[ -x $cmd && ! -e $autostart ]] && echo yes)" yes
check "prints its version" "$(run "$cmd" --version)" "duskfold $(sed -n 's/^version=//p' duskfold)"

choose idleSeconds=300 "font=Noto Sans" 'evil=$(touch x)' hourColor=#f0a040 hourColor= burnIn=strong
check "saves choices and drops cleared or unknown ones" "$(sort "$settings" | tr '\n' ' ')" "burnIn=strong font=Noto Sans idleSeconds=300 "
choose autostart=true
check "starts watching with the chosen time" "$(last)" "start 300"
check "writes the autostart entry" "$(grep -c "^Exec=\"$cmd\" watch$" "$autostart")" 1
choose idleSeconds=600
# The old watcher may write its "stop" a moment after the new one starts.
check "a new time applies at once" "$(grep start "$home/log" | tail -1)" "start 600"
choose autostart=false
check "Off stops watching" "$(last)" stop
check "Off removes the autostart entry" "$(ls "$home/.config/autostart")" ""
check "nothing is missing with swayidle" "$(cat "$home/problem")" ok
if ! command -v swayidle >/dev/null; then
  mv "$home/bin/swayidle" "$home/swayidle"; choose
  check "the window is told when swayidle is missing" "$(cat "$home/problem")" "Install swayidle to show the clock when you are away."
  mv "$home/swayidle" "$home/bin/swayidle"
fi
run ./install.sh >/dev/null; sleep 0.7
check "installs with autostart" "$(last)" "start 600"
run ./install.sh --remove >/dev/null; sleep 0.7
check "uninstalling stops it" "$(last)" stop
check "uninstalling leaves only the settings" "$(cd "$home" && find .local .config -type f)" .config/duskfold/settings
exit $failed
