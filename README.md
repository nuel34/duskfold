<img src="duskfold.svg" width="112" alt="Duskfold logo">

# Duskfold

A clock screensaver for Linux. Each digit is a tall flap that folds over when the
time changes, with nothing else on screen. Vertical screens show the hours above the minutes. The clock moves a
little every minute to protect the screen. Any key, click or mouse movement closes it.

## Install

    ./install.sh

This installs it for your user and starts it after 2.5 minutes without input.
Log out and in once to start the idle watcher. `./install.sh --remove` uninstalls it.

You need Qt 6's `qml` program, and on some desktops a small idle helper:

| Distribution | Qt packages |
|---|---|
| Arch | `qt6-declarative` (and `qt6-wayland`) |
| Fedora | `qt6-qtdeclarative-devel` (and `qt6-qtwayland`) |
| Debian, Ubuntu | `qml-qt6 qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtqml-models` (and `qt6-wayland`) |

| Desktop | Idle helper |
|---|---|
| GNOME | none |
| KDE, Sway, niri, Hyprland and others on Wayland | `swayidle` |
| Any other desktop on X11 | `xprintidle` |

Package names other than Arch's have not been tried yet.

Hyprland and Sway may not run autostart entries: start `~/.local/bin/duskfold watch`
from their config, or call `duskfold idle` and `duskfold stop` from Hypridle.
Turn off your desktop's own screensaver so the two don't overlap.
Duskfold does not lock the screen; your desktop's lock still does that.

If [Quickshell](https://quickshell.org) is installed, it is used on desktops that
support overlays, so the clock also covers bars and docks.

## Settings

Open **Duskfold Settings** from your app launcher (or run `duskfold settings`) to
choose 12-hour or 24-hour time, the size and the brightness, and to preview them. `duskfold 12h` and `duskfold 24h` set the format from a terminal.

For the rest, put any of these in `~/.config/duskfold/settings`:

    twelveHour=true
    size=80
    brightness=65
    font=Noto Sans
    pageColor=#0b0d12
    cardColor=#1c212b
    hourColor=#e9a15b
    minuteColor=#d5dae3
    quietColor=#858d9c

On Omarchy the colors follow the current theme unless you set them here.

## Files

- `duskfold`: the command. Picks how to show the clock and watches for idle time.
- `qml/Face.qml`: the clock itself.
- `qml/overlay.qml`, `qml/window.qml`: the two ways of putting it on screen.
- `duskfold.svg`: the logo and app icon.
- `tests/`: run with `QT_QPA_PLATFORM=offscreen qmltestrunner -input tests`.
