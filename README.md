<img src="duskfold.svg" width="112" alt="Duskfold logo">

# Duskfold

A clock screensaver for Linux. It fills the screen with the time and nothing else.
Each digit is a tall flap that folds over when the time changes.

- Shows on every connected display, and stacks the hours above the minutes on vertical ones
- 12-hour or 24-hour time, with adjustable size, brightness, colors and font
- Creeps around very slowly to protect the screen from burn-in
- Closes at any key press, click, scroll or mouse movement

Duskfold does not lock your computer. Your desktop's own screen lock still does that.

## 1. Install the requirements

You need Qt 6 and its `qml` program:

| Distribution | Command |
|---|---|
| Arch | `sudo pacman -S qt6-declarative qt6-wayland` |
| Fedora | `sudo dnf install qt6-qtdeclarative-devel qt6-qtwayland` |
| Debian, Ubuntu | `sudo apt install qml-qt6 qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtqml-models qml6-module-qtqml-workerscript qt6-wayland` |

To start by itself when you are away, some desktops also need a helper:

| Your desktop | Also install |
|---|---|
| GNOME | nothing |
| KDE Plasma, Sway, niri, Hyprland and similar, on Wayland | `swayidle` |
| Any other desktop on X11 | `xprintidle` (on Fedora: `python3` and `libXScrnSaver`) |

Not sure whether you use Wayland or X11? Run `echo $XDG_SESSION_TYPE`.

Optional: with [Quickshell](https://quickshell.org) installed, Duskfold also covers
bars and docks on desktops that allow it, such as Hyprland, Sway and KDE Plasma.

## 2. Install Duskfold

Download it with `git` and run the installer:

    git clone https://github.com/nuel34/duskfold.git
    cd duskfold
    ./install.sh

This installs it for your user only and needs no administrator rights. Log out and
back in once so it can start watching for when you are away.

If you only want to open it yourself, use `./install.sh --no-autostart`.

Turn off your desktop's own screensaver so the two don't overlap.

## 3. Use it

Open **Duskfold** from your app launcher to see the clock right away. After that it
appears by itself when you have been away for a while (150 seconds unless you
[change it](#settings)).

| Command | What it does |
|---|---|
| `duskfold` | Show the clock now |
| `duskfold stop` | Close it |
| `duskfold settings` | Open the settings window |
| `duskfold 12h`, `duskfold 24h` | Choose the clock format |
| `duskfold watch` | Keep watching, and show the clock when you are away |
| `duskfold idle` | Show it unless the screen is locked (for idle tools) |

If the command is not found, use `~/.local/bin/duskfold`, or add `~/.local/bin` to
your `PATH`.

## Settings

Open **Duskfold Settings** from your app launcher to choose the clock format, size
and brightness. **Preview** shows the result. With the keyboard: up and down pick a
row, left and right change it, Enter previews and Esc closes.

Everything else is in `~/.config/duskfold/settings`. Create the file if it isn't
there, with one setting per line:

| Setting | Meaning | Default |
|---|---|---|
| `twelveHour` | `true` for 12-hour time, `false` for 24-hour | `false` |
| `size` | 30 to 100, in percent | `100` |
| `brightness` | 15 to 100, in percent | `100` |
| `idleSeconds` | Seconds away before the clock appears | `150` |
| `font` | Any installed font | `Adwaita Sans` |
| `pageColor` | Background | `#0b0d12` |
| `cardColor` | Flaps | `#1c212b` |
| `hourColor` | Hours | `#e9a15b` |
| `minuteColor` | Minutes | `#d5dae3` |
| `quietColor` | AM and PM | `#858d9c` |

For example:

    twelveHour=true
    idleSeconds=600
    hourColor=#7fc8a9

Changes show the next time the clock opens. After changing `idleSeconds`, log out
and back in. If the font isn't installed, your system's default font is used.

## Notes for some desktops

**Sway and other compositors without autostart.** Start the watcher from your
config. For Sway:

    exec ~/.local/bin/duskfold watch

**Hypridle.** If you already use it, install with `--no-autostart` and add this to
`~/.config/hypr/hypridle.conf`. The time is set here, not by `idleSeconds`:

    listener {
        timeout = 150
        on-timeout = ~/.local/bin/duskfold idle
        on-resume = ~/.local/bin/duskfold stop
    }

**Omarchy.** Colors follow the current theme unless you set your own.

## What has been tested

Installing, starting when idle, closing and the settings window were tested on Fedora 45,
Ubuntu 24.04 and Debian 13 with X11, without a full desktop. The clock itself is also
used on Arch with Hyprland. Full GNOME and KDE Plasma desktops have not been tested yet;
please open an issue if something doesn't work there.

## If something goes wrong

- **"Qt 6's qml program was not found", or a module "is not installed":** install the
  packages for your distribution from step 1.
- **It opens from the launcher but never by itself:** run `duskfold watch` in a
  terminal. It says if a helper is missing. Also check that the time you set is
  shorter than the time your desktop takes to lock or turn off the screen.
- **A bar or dock stays visible on top:** install Quickshell, if your desktop
  supports it.

## Uninstall

    ./install.sh --remove

Your settings stay in `~/.config/duskfold`. Delete that folder to remove them too.

## For developers

- `duskfold`: the command. Picks how to show the clock and watches for idle time.
- `qml/Face.qml`: the clock itself.
- `qml/overlay.qml`, `qml/window.qml`: the two ways of putting it on screen.
- `qml/settings.qml`: the settings window.
- `tests/`: run with `QT_QPA_PLATFORM=offscreen qmltestrunner -input tests`.

## License

[MIT](LICENSE)
