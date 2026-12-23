#!/bin/bash
# Removes Noturno and puts back the look you had before it.
#   ./uninstall.sh            panels stay as they are now
#   ./uninstall.sh --panels   also brings back the panels saved by install.sh
#   -y                        do not ask
set -euo pipefail
PANELS=0 YES=0
for a in "$@"; do
    case $a in
        --panels) PANELS=1 ;; -y|--yes) YES=1 ;;
        -h|--help) sed -n '2,5s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *) echo "Unknown option: $a (try --help)" >&2; exit 2 ;;
    esac
done
DATA=${XDG_DATA_HOME:-$HOME/.local/share} CONF=${XDG_CONFIG_HOME:-$HOME/.config}
BACKUP=$DATA/noturno-backup
if [ $YES -eq 0 ]; then read -rp "Remove Noturno and restore the previous look? [y/N] " r; [[ $r =~ ^[YySs]$ ]] || exit 0; fi

# puts back one setting: the old value, or removes the key when there was none
back() { # file group key
    local v; v=$(kreadconfig6 --file "$BACKUP/$1" --group "$2" --key "$3" --default __none__ 2>/dev/null || echo __none__)
    if [ "$v" != __none__ ]; then kwriteconfig6 --file "$CONF/$1" --group "$2" --key "$3" "$v"; return; fi
    kwriteconfig6 --file "$CONF/$1" --group "$2" --key "$3" --delete ''
    # KConfig may leave a "deleted" mark, which would hide the value of the restored theme
    [ -e "$CONF/$1" ] && sed -i "/^$3\[\$d\]\$/d" "$CONF/$1" || true
}
if [ -d "$BACKUP" ]; then
    old=$(kreadconfig6 --file "$BACKUP/kdeglobals" --group KDE --key LookAndFeelPackage --default org.kde.breezedark.desktop)
    [ "$old" = Noturno ] && old=org.kde.breezedark.desktop
    plasma-apply-lookandfeel -a "$old" || plasma-apply-lookandfeel -a org.kde.breezedark.desktop || true
    colors=$(kreadconfig6 --file "$BACKUP/kdeglobals" --group General --key ColorScheme)
    [ -n "$colors" ] && [ "$colors" != Noturno ] && plasma-apply-colorscheme "$colors" >/dev/null || true
    cursor=$(kreadconfig6 --file "$BACKUP/kcminputrc" --group Mouse --key cursorTheme)
    plasma-apply-cursortheme "${cursor:-breeze_cursors}" >/dev/null || true
    for k in font menuFont toolBarFont smallestReadableFont; do back kdeglobals General $k; done
    back kdeglobals WM activeFont; back kdeglobals KDE widgetStyle; back kdeglobals Icons Theme
    back plasmarc Theme name; back ksplashrc KSplash Theme
    back Kvantum/kvantum.kvconfig General theme
    for k in library theme ButtonsOnLeft ButtonsOnRight; do back kwinrc org.kde.kdecoration2 $k; done
    for k in magiclampEnabled squashEnabled kwin4_effect_shapecornersEnabled; do back kwinrc Plugins $k; done
    for k in Size InactiveCornerRadius SecondOutlineColor SecondOutlineThickness ActiveSecondOutlineAlpha InactiveSecondOutlineAlpha; do back kwinrc Round-Corners $k; done
fi
kwriteconfig6 --file kwinrc --group Plugins --key noturno-tidyEnabled --delete ''
dbus-send --session --print-reply --dest=org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript string:noturno-tidy >/dev/null 2>&1 || true
dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true

if [ $PANELS -eq 1 ] && [ -e "$BACKUP/plasma-org.kde.plasma.desktop-appletsrc" ]; then
    systemctl --user stop plasma-plasmashell.service 2>/dev/null || kquitapp6 plasmashell 2>/dev/null || true
    sleep 1
    cp "$BACKUP/plasma-org.kde.plasma.desktop-appletsrc" "$BACKUP/plasmashellrc" "$CONF/" 2>/dev/null || true
    systemctl --user start plasma-plasmashell.service 2>/dev/null || (kstart plasmashell >/dev/null 2>&1 &)
fi

rm -rf "$DATA/plasma/look-and-feel/Noturno" "$DATA/plasma/desktoptheme/Noturno" "$DATA/aurorae/themes/Noturno" \
    "$DATA/color-schemes/Noturno.colors" "$DATA/icons/Noturno" "$DATA/kwin/scripts/noturno-tidy" "$CONF/Kvantum/Noturno"
if [ $PANELS -eq 1 ]; then rm -rf "$DATA"/plasma/plasmoids/noturno.* "$DATA/wallpapers/Noturno"; mv "$BACKUP" "$BACKUP-used-$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true
else echo "The widgets and the wallpaper were kept, because your panels may be using them. Run with --panels to remove them too."; fi
echo "Noturno was removed. Log out and back in to finish."
