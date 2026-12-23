#!/bin/bash
# Creates dist/ with the files for store.kde.org and for a release.
set -euo pipefail; cd "$(dirname "$(readlink -f "$0")")/.."
. store/ids.conf
bash tools/translate.sh >/dev/null
rm -rf dist; mkdir -p dist; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pack() { tar --sort=name --owner=0 --group=0 --numeric-owner -C "$1" -czf "dist/$3" "$2"; }
pack src/desktoptheme Noturno 1-Noturno-plasma-style.tar.gz
pack src/aurorae Noturno 2-Noturno-window-decoration.tar.gz
pack src/wallpapers Noturno 3-Noturno-wallpaper.tar.gz
# The store version uses WhiteSur Dark, because the store installs it by itself
cp -r src/look-and-feel/Noturno "$T/"
python3 - "$T/Noturno" "$STYLE" "$DECORATION" "$WALLPAPER" "$ICONS" "$CURSORS" <<'P'
import json, sys
d, *ids = sys.argv[1:]
f = d + '/contents/defaults'; s = open(f).read()
s = s.replace('[kdeglobals][Icons]\nTheme=Noturno', '[kdeglobals][Icons]\nTheme=WhiteSur-dark') + '\n[kcminputrc][Mouse]\ncursorTheme=WhiteSur-cursors\n'
open(f, 'w').write(s)
f = d + '/contents/layouts/org.kde.plasma.desktop-layout.js'; s = open(f).read()
s = s.replace('const launcherIcon = "";', 'const launcherIcon = "/.local/share/plasma/look-and-feel/Noturno/contents/splash/images/moon.svg";')
assert 'moon.svg' in s; open(f, 'w').write(s)
f = d + '/metadata.json'; m = json.load(open(f))
names = ['plasma-themes', 'window-decorations', 'wallpaper', 'icons', 'xcursor']
m['X-KPackage-Dependencies'] = [f'kns://{n}.knsrc/api.kde-look.org/{i}' for n, i in zip(names, ids) if i]
json.dump(m, open(f, 'w'), indent=4, ensure_ascii=False)
if not all(ids[:3]): print('store/ids.conf is incomplete: do not upload 4-Noturno-global-theme.tar.gz yet')
P
pack "$T" Noturno 4-Noturno-global-theme.tar.gz
mkdir -p dist/widgets
python3 - <<'P'
import os, zipfile
def pack(src, out):
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for r, ds, fs in os.walk(src):
            ds.sort()
            for f in sorted(fs): z.write(os.path.join(r, f), os.path.relpath(os.path.join(r, f), src))
for w in sorted(os.listdir('src/plasmoids')): pack('src/plasmoids/' + w, f'dist/widgets/{w}.plasmoid')
pack('src/kwin/noturno-tidy', 'dist/widgets/noturno-tidy.kwinscript')
P
mkdir "$T/noturno"; cp -r src po tools store install.sh uninstall.sh README.md README.pt-BR.md CREDITS.md LICENSE "$T/noturno/" 2>/dev/null || true
pack "$T" noturno Noturno-complete.tar.gz
ls -lhR dist | grep -E '^-'
