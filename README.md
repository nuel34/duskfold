<img src="share/duskfold.svg" width="112" alt="Duskfold logo">

# Duskfold

A clock screensaver for Linux. It fills the screen with the time and nothing else.
The hours and the minutes each sit on a glossy black card that folds over when the
time changes.

- Shows on every connected display, and stacks the hours above the minutes on vertical ones
- Four time formats, with adjustable size, brightness, colors and font
- Opens centered, then creeps a few pixels very slowly to protect the screen from burn-in
- Closes at any key press, click, scroll or mouse movement

Duskfold does not lock your computer. Your desktop's own screen lock still does that.

![The clock: 19 on one black card, 03 on the other](docs/duskfold.png)

## 1. Install

Download the file for your system from the
[latest release](https://github.com/nuel34/duskfold/releases/latest), then run the
command in the folder you saved it to:

| System | Command |
|---|---|
| Debian 13, Ubuntu 24.04 and newer | `sudo apt install ./duskfold_*_all.deb` |
| Fedora 44 and newer | `sudo dnf install ./duskfold-*.noarch.rpm` |
| Arch and its relatives | `sudo pacman -U ./duskfold-*-any.pkg.tar.zst` |

To update, install the newer file the same way.

Optional: to check that a download was built on GitHub from this code, run
`gh attestation verify FILE --repo nuel34/duskfold` with the
[GitHub command line](https://cli.github.com).

On another distribution, or to install for your user only, see
[Install from the code](#install-from-the-code).

## 2. Let it appear by itself

Open **Duskfold Settings** from your app launcher and choose a time next to
**Appears after**. It starts right away and after every login. **Off** stops it.

If you use [Hypridle](https://wiki.hypr.land/Hypr-Ecosystem/hypridle/), that's all:
Duskfold sets the time in your Hypridle file ([details](#notes-for-some-desktops)).

Some desktops need a helper to notice that you are away. The Debian, Ubuntu and
Fedora packages normally bring it along; on Arch, install it yourself:

| Your desktop | Helper |
|---|---|
| GNOME | none |
| KDE Plasma, Sway, niri, Hyprland and similar, on Wayland | `swayidle`, unless Hypridle is running |
| Any other desktop on X11 | `xprintidle` (on Fedora: `python3` and `libXScrnSaver`) |

Not sure whether you use Wayland or X11? Run `echo $XDG_SESSION_TYPE`.

Turn off your desktop's own screensaver so the two don't overlap.

Optional: with [Quickshell](https://quickshell.org) installed, Duskfold also covers
bars and docks on desktops that allow it, such as Hyprland, Sway and KDE Plasma.

## 3. Use it

Open **Duskfold** from your app launcher to see the clock right away.

| Command | What it does |
|---|---|
| `duskfold` | Show the clock now |
| `duskfold stop` | Close it |
| `duskfold settings` | Open the settings window |
| `duskfold 12h`, `duskfold 24h` | Choose the clock format |
| `duskfold watch` | Keep watching, and show the clock when you are away |
| `duskfold autostart on`, `duskfold autostart off` | Watch after every login, or stop |
| `duskfold idle` | Show it unless the screen is locked (for idle tools) |

## Settings

Open **Duskfold Settings** from your app launcher. The clock at the top shows each
choice right away, and every choice is saved as you make it:

- **Time format:** 24-hour (21:05), or 12-hour with or without AM/PM and a leading zero
- **Size** and **Brightness**
- **Numbers:** their color
- **Font:** the included one, or a few common ones you have installed
- **Burn-in protection:** the clock opens centered, then moves very slowly so it
  doesn't burn into the screen. **Normal** moves too little to notice. **Strong** moves
  further; choose it for an OLED screen that shows the clock for hours.
- **Appears after:** how long you must be away, or **Off**. It applies at once. The line
  below it says if a helper is missing, or if your screen would lock first.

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
| `burnIn` | `strong` moves the clock further, for OLED screens | `normal` |
| `idleSeconds` | Seconds away before the clock appears (with Hypridle, its own file decides) | `150` |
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

    exec duskfold watch

**Hypridle.** When Hypridle is running, **Appears after** changes
`~/.config/hypr/hypridle.conf` and restarts Hypridle:

- If a `listener` block there already starts Duskfold, directly or through a script of
  yours, only its `timeout` changes. Otherwise a new block is added at the end.
- **Off** puts `#duskfold-off#` in front of that block's lines. Choosing a time removes it.
- The file as it was before the first change is kept as `hypridle.conf.before-duskfold`.

Choose a shorter time than the one that locks your screen.

**Omarchy.** The numbers use the current theme's colors unless you choose your own.

## What has been tested

Every change is tested on Debian 13, Ubuntu 24.04 and 26.04, Fedora 44 and Arch:
installing the package, opening the clock and settings, appearing when idle on X11,
and uninstalling. These tests have no full desktop. The clock itself is also used on
Arch with Hyprland. Full GNOME and KDE Plasma desktops have not been tested yet;
please open an issue if something doesn't work there.

With Qt older than 6.7 (Ubuntu 24.04), the edges of the numbers are slightly less smooth.

## If something goes wrong

- **"Qt 6's qml program was not found", or a module "is not installed":** install the
  packages for your distribution from
  [Install from the code](#install-from-the-code).
- **It opens from the launcher but never by itself:** open Duskfold Settings. A line
  under **Appears after** says if a helper is missing. Also check that the time you set is
  shorter than the time your desktop takes to lock or turn off the screen.
- **A bar or dock stays visible on top:** install Quickshell, if your desktop
  supports it.

## Uninstall

First choose **Off** next to **Appears after** in Duskfold Settings. Then:

| System | Command |
|---|---|
| Debian, Ubuntu | `sudo apt remove duskfold` |
| Fedora | `sudo dnf remove duskfold` |
| Arch | `sudo pacman -R duskfold` |
| Installed from the code | `./install.sh --remove` |

Your settings stay in `~/.config/duskfold`. Delete that folder to remove them too.

## Install from the code

This installs Duskfold for your user only and needs no administrator rights, apart
from Qt 6 and its `qml` program:

| Distribution | Command |
|---|---|
| Arch | `sudo pacman -S qt6-declarative qt6-wayland` |
| Fedora | `sudo dnf install qt6-qtdeclarative-devel qt6-qtwayland` |
| Debian, Ubuntu | `sudo apt install qml-qt6 qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtqml-models qml6-module-qtqml-workerscript qt6-wayland` |

Add the helper for your desktop from [step 2](#2-let-it-appear-by-itself), then:

    git clone https://github.com/nuel34/duskfold.git
    cd duskfold
    ./install.sh

It appears by itself after 150 seconds away. If you only want to open it yourself, use
`./install.sh --no-autostart`. If the command `duskfold` is not found, use
`~/.local/bin/duskfold`, or add `~/.local/bin` to your `PATH`.

## For developers

- `duskfold`: the command. Picks how to show the clock and watches for idle time.
- `qml/Face.qml`: the clock itself.
- `qml/fonts/`: the font for the numbers, TeX Gyre Heros Condensed Bold by GUST, under
  the GUST Font License in the same folder.
- `qml/overlay.qml`, `qml/window.qml`: the two ways of putting it on screen.
- `qml/settings.qml`: the settings window.
- `tests/`: run `tests/command.sh`, and `QT_QPA_PLATFORM=offscreen qmltestrunner -input tests`.
- `packaging/`: builds the packages. To release, change `version` in `duskfold`, rewrite
  `packaging/release-notes.md`, and push a tag such as `v0.1.0`.
