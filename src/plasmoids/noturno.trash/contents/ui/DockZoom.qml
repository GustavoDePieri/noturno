import QtQuick

// Dock icons grow near the mouse and make room for their neighbours.
// A click presses the icon; opening an app makes it hop twice.
// It works on the icons already in the panel. If Plasma changes inside, the zoom just stops working.
Item {
    id: dock

    property Item panel: null  // whole panel area
    property real maximum: 1.28  // size of the icon under the mouse
    property real reach: 125  // how far the neighbours react, in px
    property real spread: 0.15  // how far they move apart (0 to 0.9)
    property real hop: 5  // height of the hop, in px
    property var entries: []

    property real strength: 0  // 0 = resting, 1 = full zoom
    property real sx: 0  // smoothed mouse position
    // when the tooltip opens Plasma reports that the mouse left, even if it is still on the icon;
    // so the area of each icon (zones) also counts, because that one stays right
    property var zones: []
    // hop of the app being opened; keeps the place, because Plasma swaps the icon item
    property real hopX: 0
    property real hopT: -1
    property bool over: false
    readonly property bool inside: maximum > 1 && (mouse.hovered || over)
    readonly property real mx: mouse.point.position.x

    HoverHandler { id: mouse; parent: dock.panel; onHoveredChanged: dock.look() }

    onInsideChanged: {
        if (inside) find();
    }

    // runs at the refresh rate and stops by itself when everything rests
    FrameAnimation {
        id: clock
        running: dock.inside || dock.entries.length > 0
        onTriggered: dock.step(Math.min(frameTime, 0.05))
    }
    // apps opened while the mouse is on the dock
    Timer { interval: 400; repeat: true; running: dock.inside; onTriggered: dock.find() }

    // only watches the click; Plasma still opens the app
    PointHandler {
        id: press
        parent: dock.panel
        acceptedButtons: Qt.LeftButton
        property var picked: null
        property real start: 0
        property real place: 0
        property bool opens: false
        onActiveChanged: {
            if (active) {
                start = point.position.x;
                picked = dock.under(start);
                opens = !!picked && dock.closed(picked);
                if (picked) { picked.pressed = true; place = dock.center(picked); }
            } else if (picked) {
                picked.pressed = false;
                if (Math.abs(point.position.x - start) < 10 && opens) { dock.hopX = place; dock.hopT = 0; }
                picked = null;
            }
        }
    }

    function isIcon(i) {
        return i.roundToIconSize !== undefined && i.source !== undefined && i.paintedWidth !== undefined
            && i.visible && i.parent && i.anchors.fill === i.parent && i.parent.height >= 24;
    }
    function scan(item, found) {
        for (const f of item.children) {
            if (f.containsMouse !== undefined && f.mainText !== undefined) zones.push(f);
            if (isIcon(f)) found.push(f); else scan(f, found);
        }
    }
    function find() {
        if (!panel) return;
        const fresh = [];
        zones = [];
        scan(panel, fresh);
        const l = entries.filter(e => alive(e));
        for (const ic of fresh) {
    // a new icon does not know its size yet: use a sibling
            const cx = ic.parent, sibling = l.find(e => Math.abs(e.box.height - cx.height) < 1);
            const base = sibling ? sibling.base : ic.paintedWidth > 0 ? ic.paintedWidth : Math.min(cx.width, cx.height);
            l.push({ ic: ic, box: cx, base: base, rounded: ic.roundToIconSize, bottomGap: (cx.height - base) / 2, pressed: false, squeeze: 0 });
            ic.anchors.fill = undefined;
            ic.anchors.horizontalCenter = cx.horizontalCenter;
            ic.anchors.bottom = cx.bottom;
            ic.anchors.bottomMargin = (cx.height - base) / 2;
            ic.transformOrigin = Item.Bottom;
            ic.roundToIconSize = false;  // render at the big size to stay sharp
            ic.width = base * maximum;
            ic.height = base * maximum;
            ic.scale = 1 / maximum;
        }
        entries = l;
    }
    function look() {
        over = zones.some(z => { try { return z.containsMouse === true; } catch (x) { return false; } });
    }
    function alive(e) {
        try { return !!e.ic && !!e.ic.parent && !!e.box; } catch (x) { return false; }
    }
    function center(e) { return e.box.mapToItem(panel, e.box.width / 2, 0).x; }
    function under(x) {
        let best = null, dist = 28;
        for (const e of entries) {
            if (!alive(e)) continue;
            const d = Math.abs(center(e) + e.ic.anchors.horizontalCenterOffset - x);
            if (d < dist) { dist = d; best = e; }
        }
        return best;
    }
    // is it only a launcher (app still closed)?
    function closed(e) {
        for (let i = alive(e) ? e.ic.parent : null; i; i = i.parent)
            if (i.model !== undefined && i.model && i.model.IsLauncher !== undefined) return i.model.IsLauncher === true;
        return false;
    }

    function step(dt) {
        look();
        strength += ((inside ? 1 : 0) - strength) * (1 - Math.exp(-dt / 0.065));
    // jump to the mouse on entry, follow smoothly afterwards
        if (inside) sx = strength < 0.3 ? mx : sx + (mx - sx) * (1 - Math.exp(-dt / 0.028));
        let busy = false, seen = false, y = 0;
        if (hopT >= 0) {
            hopT += dt / 0.42;  // each hop takes 0.42 s; the second one is lower
            if (hopT >= 2) hopT = -1; else { busy = true; y = hop * Math.sin((hopT % 1) * Math.PI) * (hopT < 1 ? 1 : 0.5); }
        }
        for (const e of entries) {
            if (!alive(e)) continue;
            const u = Math.max(-1, Math.min(1, (center(e) - sx) / reach)), c = Math.cos(u * Math.PI / 2);
            e.squeeze += ((e.pressed ? 1 : 0) - e.squeeze) * (1 - Math.exp(-dt / 0.04));
            const hopping = hopT >= 0 && Math.abs(center(e) - hopX) < 12;
            if (hopping) seen = true;
            if (e.squeeze > 0.01) busy = true;
            e.ic.scale = (1 + (maximum - 1) * c * c * strength) * (1 - 0.1 * e.squeeze) / maximum;
            e.ic.anchors.horizontalCenterOffset = reach * spread * Math.sin(u * Math.PI) / Math.PI * strength;
            e.ic.anchors.bottomMargin = e.bottomGap + (hopping ? y : 0);
        }
        if (hopT >= 0 && !seen) find();
        if (!inside && strength < 0.004 && !busy) { strength = 0; restore(); }
    }
    function restore() {
        for (const e of entries) {
            if (!alive(e)) continue;
            e.ic.anchors.bottom = undefined;
            e.ic.anchors.horizontalCenter = undefined;
            e.ic.anchors.horizontalCenterOffset = 0;
            e.ic.anchors.bottomMargin = 0;
            e.ic.scale = 1;
            e.ic.roundToIconSize = e.rounded;
            e.ic.anchors.fill = e.box;
        }
        entries = [];
    }
    Component.onDestruction: restore()
}
