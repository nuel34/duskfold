<img src="duskfold.svg" width="112" alt="Duskfold logo">

# Duskfold

A clock screensaver for Linux. It fills the screen with the time and nothing else.
The hours and the minutes each sit on a glossy black card that folds over when the
time changes.

- Shows on every connected display, and stacks the hours above the minutes on vertical ones
- Four time formats, with adjustable size, brightness, colors and font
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

Open **Duskfold Settings** from your app launcher. The clock at the top shows each
choice right away:

- **Time format:** 24-hour (21:05), or 12-hour with or without AM/PM and a leading zero
- **Size** and **Brightness**
- **Numbers:** their color
- **Font:** the included one, or a few common ones you have installed
- **Appears after:** how long you must be away. It applies at once. If another tool
  starts Duskfold, such as Hypridle, set the time in that tool instead.

**Show full screen** tries it for real. With the keyboard: up and down pick a row,
left and right change it, Enter shows it full screen and Esc closes.

For more choices, edit `~/.config/duskfold/settings`. Create the file if it isn't
there, with one setting per line:

| Setting | Meaning | Default |
|---|---|---|
| `twelveHour` | `true` for 12-hour time, `false` for 24-hour | `false` |
| `leadingZero` | `true` for 09:05, `false` for 9:05 | `true` in 24-hour time, `false` in 12-hour |
| `showAmPm` | `false` hides AM and PM in 12-hour time | `true` |
| `size` | 30 to 100, in percent | `100` |
| `brightness` | 15 to 100, in percent | `100` |
| `idleSeconds` | Seconds away before the clock appears | `150` |
| `font` | Any installed font | TeX Gyre Heros Condensed, included |
| `pageColor` | Background | `#000000` |
| `cardColor` | Cards | `#121213` |
| `hourColor` | Hours | `#e9a15b` |
| `minuteColor` | Minutes | `#d5dae3` |
| `quietColor` | AM and PM | `#8c8c90` |

For example:

    twelveHour=true
    idleSeconds=600
    hourColor=#7fc8a9

Changes show the next time the clock opens. After changing `idleSeconds` in the file,
log out and back in. If the font you name isn't
installed, your system's default font is used.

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

**Omarchy.** The numbers use the current theme's colors unless you choose your own.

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
- `qml/fonts/`: the font for the numbers, TeX Gyre Heros Condensed Bold by GUST, under
  the GUST Font License in the same folder.
- `qml/overlay.qml`, `qml/window.qml`: the two ways of putting it on screen.
- `qml/settings.qml`: the settings window.
- `tests/`: run with `QT_QPA_PLATFORM=offscreen qmltestrunner -input tests`.

## License

[MIT](LICENSE)
