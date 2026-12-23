#!/bin/bash
# Installs Noturno for the current user only. No root needed.
#   ./install.sh              look only: colours, style, icons, window borders, wallpaper, widgets
#   ./install.sh --layout     also replaces your panels with the Noturno menu bar and dock
#   ./install.sh --files      only copies the files, changes no setting
#   -y                        do not ask
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

LAYOUT=0 FILES=0 YES=0
for a in "$@"; do
    case $a in
        --layout) LAYOUT=1 ;; --files) FILES=1 ;; -y|--yes) YES=1 ;;
        -h|--help) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *) echo "Unknown option: $a (try --help)" >&2; exit 2 ;;
    esac
done

[ "$(id -u)" -ne 0 ] || { echo "Do not run this as root: the theme goes into your own user folder." >&2; exit 1; }
for c in kwriteconfig6 kreadconfig6 plasma-apply-lookandfeel plasma-apply-wallpaperimage; do
    command -v "$c" >/dev/null || { echo "Plasma 6 is required ($c was not found)." >&2; exit 1; }
done

DATA=${XDG_DATA_HOME:-$HOME/.local/share} CONF=${XDG_CONFIG_HOME:-$HOME/.config}
BACKUP=$DATA/noturno-backup

if [ $YES -eq 0 ] && [ $FILES -eq 0 ]; then
    echo "Noturno will change the colours, style, icons, window borders and wallpaper of this user."
    [ $LAYOUT -eq 1 ] && echo "It will also REPLACE your panels and desktop widgets (a copy is kept)."
    read -rp "Continue? [y/N] " r; [[ $r =~ ^[YySs]$ ]] || exit 0
fi

# 1. keep a copy of the current settings; the first copy is never overwritten
if [ $FILES -eq 0 ] && [ ! -e "$BACKUP/kdeglobals" ]; then
    mkdir -p "$BACKUP/Kvantum"
    for f in kdeglobals kwinrc plasmarc plasmashellrc kcminputrc ksplashrc plasma-org.kde.plasma.desktop-appletsrc Kvantum/kvantum.kvconfig; do
        [ -e "$CONF/$f" ] && cp "$CONF/$f" "$BACKUP/$f"
    done
    touch "$BACKUP/kdeglobals"
fi

# 2. files
put() { mkdir -p "$2"; rm -rf "${2:?}/$(basename "$1")"; cp -r "$1" "$2/"; }
put src/look-and-feel/Noturno "$DATA/plasma/look-and-feel"
put src/desktoptheme/Noturno "$DATA/plasma/desktoptheme"
put src/aurorae/Noturno "$DATA/aurorae/themes"
put src/color-schemes/Noturno.colors "$DATA/color-schemes"
put src/icons/Noturno "$DATA/icons"
put src/wallpapers/Noturno "$DATA/wallpapers"
put src/kvantum/Noturno "$CONF/Kvantum"
put src/kwin/noturno-tidy "$DATA/kwin/scripts"
for w in src/plasmoids/*; do put "$w" "$DATA/plasma/plasmoids"; done
echo "Files installed."
[ $FILES -eq 1 ] && exit 0

# 3. optional extras, used only when they are already installed
has_icons() { for d in "$DATA/icons" "$HOME/.icons" /usr/share/icons /usr/local/share/icons; do [ -e "$d/$1/index.theme" ] && return 0; done; return 1; }
MISSING=()
if command -v kvantummanager >/dev/null; then KVANTUM=1; else KVANTUM=0; MISSING+=("Kvantum: glass windows and menus"); fi
has_icons WhiteSur-dark || MISSING+=("WhiteSur icon theme: the icons in the screenshots (Breeze Dark is used without it)")
has_icons WhiteSur-cursors || MISSING+=("WhiteSur cursors")
if grep -qE '^Inter(,|$)' <<<"$(fc-list : family 2>/dev/null)"; then INTER=1; else INTER=0; MISSING+=("Inter font"); fi
[ -e "$DATA/plasma/plasmoids/luisbocanegra.audio.visualizer/metadata.json" ] || [ -e /usr/share/plasma/plasmoids/luisbocanegra.audio.visualizer/metadata.json ] || MISSING+=("Audio Visualizer widget (luisbocanegra): sound bars next to the song")
if compgen -G '/usr/lib*/qt6/plugins/kwin/effects/plugins/kwin4_effect_shapecorners.so' >/dev/null || compgen -G '/usr/lib/*/qt6/plugins/kwin/effects/plugins/kwin4_effect_shapecorners.so' >/dev/null; then CORNERS=1; else CORNERS=0; MISSING+=("KDE-Rounded-Corners effect: blue outline on the active window"); fi

# 4. apply
plasma-apply-lookandfeel -a Noturno
plasma-apply-wallpaperimage "$DATA/wallpapers/Noturno" >/dev/null || true
if [ $KVANTUM -eq 1 ]; then
    kwriteconfig6 --file "$CONF/Kvantum/kvantum.kvconfig" --group General --key theme Noturno
    kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum
fi
if [ $INTER -eq 1 ]; then
    for k in font menuFont toolBarFont; do kwriteconfig6 --notify --file kdeglobals --group General --key $k 'Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'; done
    kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont 'Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
    kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont 'Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1'
fi
has_icons WhiteSur-cursors && plasma-apply-cursortheme WhiteSur-cursors >/dev/null || true
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ''
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight IAX
kwriteconfig6 --file kwinrc --group Plugins --key noturno-tidyEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key squashEnabled false
if [ $CORNERS -eq 1 ]; then
    kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_shapecornersEnabled true
    for kv in Size=12 InactiveCornerRadius=12 SecondOutlineColor=#5b86ff SecondOutlineThickness=2 ActiveSecondOutlineAlpha=255 InactiveSecondOutlineAlpha=25; do
        kwriteconfig6 --file kwinrc --group Round-Corners --key "${kv%%=*}" "${kv#*=}"
    done
fi
kwin() { dbus-send --session --print-reply --dest=org.kde.KWin "$@" >/dev/null 2>&1 || true; }
kwin /KWin org.kde.KWin.reconfigure
# KWin loads new scripts at login; this turns the shortcut on right now
kwin /Scripting org.kde.kwin.Scripting.unloadScript string:noturno-tidy
kwin /Scripting org.kde.kwin.Scripting.loadScript string:"$DATA/kwin/scripts/noturno-tidy/contents/code/main.js" string:noturno-tidy
kwin /Scripting org.kde.kwin.Scripting.start

# 5. Plasma only sees new widgets and icons after it starts again
echo "Restarting the panels…"
if systemctl --user -q is-active plasma-plasmashell.service 2>/dev/null; then systemctl --user restart plasma-plasmashell.service
else kquitapp6 plasmashell >/dev/null 2>&1 || true; sleep 1; (setsid plasmashell --replace >/dev/null 2>&1 &); fi
if [ $LAYOUT -eq 1 ]; then
    for _ in $(seq 40); do
        dbus-send --session --print-reply --dest=org.kde.plasmashell /PlasmaShell org.freedesktop.DBus.Peer.Ping >/dev/null 2>&1 && break
        sleep .5
    done
    sleep 3
    plasma-apply-lookandfeel -a Noturno --resetLayout
    # the global theme writes its own widget style again
    [ $KVANTUM -eq 1 ] && kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum
fi

echo
echo "Noturno is on. Log out and back in so that every app picks it up."
echo "Meta+O tidies the windows of the screen under the mouse."
[ $LAYOUT -eq 0 ] && echo "Panels were kept. For the menu bar and dock run: ./install.sh --layout"
if [ ${#MISSING[@]} -gt 0 ]; then echo; echo "Optional, not installed here:"; printf '  - %s\n' "${MISSING[@]}"; fi
echo; echo "To go back: ./uninstall.sh"
