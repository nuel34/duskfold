#!/bin/bash
# Tests the duskfold command in an empty home folder, with stand-ins for Qt and swayidle.
set -u
for tool in diff cmp awk; do command -v $tool >/dev/null || { echo "These tests need $tool."; exit 1; }; done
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
echo "${*: -1}" >"$HOME/told"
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
choose idleSeconds=300 autostart=true
check "starts watching with the chosen time" "$(last)" "start 300"
check "writes the autostart entry" "$(grep -c "^Exec=\"$cmd\" watch$" "$autostart")" 1
choose idleSeconds=600 autostart=true
# The old watcher may write its "stop" a moment after the new one starts.
check "a new time applies at once" "$(grep start "$home/log" | tail -1)" "start 600"
choose autostart=false
check "Off stops watching" "$(last)" stop
check "Off removes the autostart entry" "$(ls "$home/.config/autostart")" ""
check "nothing is missing with swayidle" "$(grep -c '"problem":"",' "$home/told")" 1
if ! command -v swayidle >/dev/null; then
  mv "$home/bin/swayidle" "$home/swayidle"; choose
  check "the window is told when swayidle is missing" "$(grep -c '"problem":"Install swayidle' "$home/told")" 1
  mv "$home/swayidle" "$home/bin/swayidle"
fi
run ./install.sh >/dev/null; sleep 0.7
check "installs with autostart" "$(last)" "start 600"

# The same with Hypridle: a stand-in that is always running, and a file like a real one.
conf="$home/.config/hypr/hypridle.conf"; mkdir -p "$home/.config/hypr" "$home/dotfiles"
cat >"$home/bin/systemctl" <<'X'
#!/bin/bash
[[ $* == *restart* ]] && echo restart >>"$HOME/log"; exit 0
X
printf '#!/bin/bash\nexit 0\n' >"$home/bin/pgrep"
chmod +x "$home"/bin/*
cat >"$home/dotfiles/idle.conf" <<'X'
general {
    lock_cmd = hyprlock
}
# the clock
listener {
    timeout = 150 # seconds
    on-timeout = ~/clock.sh show
    on-resume = ~/clock.sh hide
}
listener {
    timeout = 300
    on-timeout = loginctl lock-session
}
X
ln -s "$home/dotfiles/idle.conf" "$conf"; cp "$conf" "$home/original"
printf '#!/bin/bash\nduskfold idle\n' >"$home/clock.sh"
changes() { diff "$home/original" "$conf" | grep '^[<>]' | tr -s ' ' | tr '\n' '|'; }
choose
check "shows Hypridle's time and no lock warning for a script" "$(grep -o '"idleSeconds":"150","tool":"Hypridle","limitSeconds":"",' "$home/told")" '"idleSeconds":"150","tool":"Hypridle","limitSeconds":"",'
choose idleSeconds=60 autostart=true
check "changes only the clock's time" "$(changes)" "< timeout = 150 # seconds|> timeout = 60 # seconds|"
check "restarts Hypridle" "$(grep -c restart "$home/log")" 1
check "stops its own watcher" "$(ls "$home/.config/autostart")" ""
check "keeps a link a link" "$(readlink "$conf")" "$home/dotfiles/idle.conf"
check "keeps a backup" "$(cmp "$home/original" "$conf.before-duskfold" && echo same)" same
cp "$conf" "$home/before"
# Fail the third question: the first two are whether Hypridle runs, the third whether it restarted.
printf '#!/bin/bash\nn=$(cat "$HOME/n" 2>/dev/null); echo $((n + 1)) >"$HOME/n"; [[ $n != 2 ]]\n' >"$home/bin/pgrep"
choose idleSeconds=900 autostart=true 2>/dev/null
check "puts the file back if Hypridle does not start" "$(cmp "$home/before" "$conf" && echo same)" same
printf '#!/bin/bash\nexit 0\n' >"$home/bin/pgrep"
choose autostart=false
check "Off turns off only the clock's block" "$(grep -c '^#duskfold-off# ' "$conf") $(grep -c '^listener' "$conf")" "5 1"
choose
check "the window shows Off" "$(grep -c '"autostart":"false"}$' "$home/told")" 1
choose idleSeconds=150 autostart=true
check "turning it on again restores the file" "$(changes)" ""
sed -i '/^# the clock/,/^}/d' "$conf"
choose idleSeconds=600 autostart=true
check "adds a block when there is none" "$(grep -A2 'timeout = 600' "$conf" | tr -s ' ' | tr '\n' '|')" " timeout = 600| on-timeout = \"$cmd\" idle| on-resume = \"$cmd\" stop|"
choose
check "says when the screen locks first" "$(grep -c '"limitSeconds":"300","limit":"locks"' "$home/told")" 1
rm -rf "$home/.config/hypr" "$home/bin"/{pgrep,systemctl}
run "$cmd" autostart on; sleep 0.7

run ./install.sh --remove >/dev/null; sleep 0.7
check "uninstalling stops it" "$(last)" stop
check "uninstalling leaves only the settings" "$(cd "$home" && find .local .config -type f)" .config/duskfold/settings
exit $failed
