# Noturno

A night-blue desktop for KDE Plasma 6: a slim menu bar on top, a floating glass dock that zooms under the mouse, and a few quiet widgets.

*[Leia em português](README.pt-BR.md)*

![Desktop](screenshots/1-desktop.jpg)
![Windows tidied with Meta+O](screenshots/2-windows.jpg)
![Dashboard, sound menu and dock zoom](screenshots/3-details.jpg)

Also on the KDE Store: [Noturno](https://store.kde.org/p/2385097) (look only, without the widgets).

## What is inside

- **Look:** colour scheme, Plasma Style, window decoration, Kvantum theme, splash screen and wallpaper (3840×2160).
- **Dock zoom:** icons grow under the mouse and hop when an app opens. It lives in the trash widget; right-click the trash to change the size or turn it off.
- **Meta+O:** tidies the windows of the screen under the mouse, with a gap, without gluing the floating dock to the edge.
- **Widgets:** large clock, CPU/GPU/memory dashboard, temperatures, song playing now, sound menu, connection quality.
- **Languages:** English and Brazilian Portuguese.

## Install

Everything goes into your user folder. No root needed.

```sh
git clone https://github.com/GustavoDePieri/noturno
cd noturno
./install.sh            # colours, style, icons, borders, wallpaper; keeps your panels
./install.sh --layout   # the same, plus the menu bar and dock (replaces your panels)
```

Log out and back in at the end. To go back: `./uninstall.sh --panels`. The installer saves your previous settings and the uninstaller restores them.

Made and tested on Plasma 6.8 (Wayland). Other Plasma 6 versions should work but were not tested.

## Optional, for the exact look of the pictures

The installer uses these when they are already on your system and lists the missing ones:

| What | Used for |
| --- | --- |
| [Kvantum](https://github.com/tsujan/Kvantum) | glass windows and menus |
| [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme) and [cursors](https://github.com/vinceliuice/WhiteSur-cursors) | app icons, folders, pointer |
| [Inter](https://rsms.me/inter/) | text |
| [Audio Visualizer](https://github.com/luisbocanegra/plasma-audio-visualizer) | sound bars next to the song |
| [KDE-Rounded-Corners](https://github.com/matinlotfali/KDE-Rounded-Corners) | blue outline on the active window |

## Good to know

- The connection widget sends 6 small pings to `1.1.1.1` and `8.8.8.8` every 20 seconds. Nothing else is sent. Remove the widget to stop it.
- The dashboard shows only the sensors your computer has.
- The dock zoom works on the icons Plasma already draws. If a Plasma update changes them, the zoom stops and the dock keeps working.

## Build

`tools/build.sh` creates the store files in `dist/`. `tools/wallpaper.py` draws the wallpaper. Translations are in `po/`.

## Licence and credits

GPL-3.0, wallpaper CC-BY-SA-4.0. The Plasma Style, window decoration, Kvantum theme and colour scheme are based on [MacVentura](https://github.com/vinceliuice/MacVentura-kde) by Vince Liuice. Details in [CREDITS.md](CREDITS.md).
