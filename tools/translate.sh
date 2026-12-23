#!/bin/bash
# Collects the widget texts into po/ and compiles the translations into each widget. Needs gettext.
set -euo pipefail; cd "$(dirname "$(readlink -f "$0")")/.."
for w in src/plasmoids/*/; do
    id=$(basename "$w"); pot=po/$id.pot
    (cd "$w" && find contents -name '*.qml' | sort | xgettext --from-code=UTF-8 -L JavaScript -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 -f - -o - 2>/dev/null) > "$pot"
    [ -s "$pot" ] || { rm "$pot"; continue; }
    sed -i 's/CHARSET/UTF-8/; /^# /d; /^#$/d; /POT-Creation-Date\|PO-Revision-Date\|Last-Translator\|Language-Team\|Report-Msgid/d; s/PACKAGE VERSION/'"$id"'/' "$pot"
    for po in po/*/; do
        lang=$(basename "$po"); f=$po$id.po
        [ -f "$f" ] && { msgmerge -q --no-fuzzy-matching --backup=none -U "$f" "$pot"; }  || continue
        mkdir -p "$w/contents/locale/$lang/LC_MESSAGES"
        msgfmt --check-format --statistics "$f" -o "$w/contents/locale/$lang/LC_MESSAGES/plasma_applet_$id.mo" 2>&1 | sed "s/^/$id $lang: /"
    done
done
