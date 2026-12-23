// Tidies the windows of the screen under the mouse, side by side and with a gap.
// A floating Plasma panel only sticks to the edge when a window touches its area, so the
// bottom gap starts at the top of the dock and no window is left maximized.
const GAP = 10;       // space between windows and at the edges
const DOCK_DISTANCE = 2;

// possible columns for each number of windows: [windows in each column, penalty]
const LAYOUTS = {
    1: [[[1], 0]],
    2: [[[1, 1], 0], [[2], 3000]],
    3: [[[1, 2], 0], [[2, 1], 0], [[1, 1, 1], 5000]],
    4: [[[2, 2], 0], [[1, 1, 2], 2500], [[1, 2, 1], 2500], [[2, 1, 1], 2500], [[1, 3], 3000], [[3, 1], 3000]],
    5: [[[1, 2, 2], 0], [[2, 1, 2], 0], [[2, 2, 1], 0], [[2, 3], 2000], [[3, 2], 2000]],
    6: [[[2, 2, 2], 0], [[3, 3], 1500], [[1, 2, 3], 2500], [[3, 2, 1], 2500]]
};

function screenUnderMouse() {
    const p = workspace.cursorPos;
    for (const s of workspace.screens) {
        const g = s.geometry;
        if (p.x >= g.x && p.x < g.x + g.width && p.y >= g.y && p.y < g.y + g.height) return s;
    }
    return workspace.activeScreen;
}

function eligible(w, screen) {
    return w.normalWindow && !w.deleted && !w.minimized && !w.fullScreen && !w.transient && !w.dialog
        && !w.skipTaskbar && !w.keepAbove && w.moveable && w.resizeable && w.output === screen
        && (w.onAllDesktops || w.desktops.indexOf(workspace.currentDesktop) >= 0)
        && (w.activities.length === 0 || w.activities.indexOf(workspace.currentActivity) >= 0);
}

function freeArea(screen) {
    const a = workspace.clientArea(KWin.MaximizeArea, screen, workspace.currentDesktop);
    let x1 = a.x + GAP, y1 = a.y + GAP, x2 = a.x + a.width - GAP, y2 = a.y + a.height - GAP;
    const g = screen.geometry;
    for (const w of workspace.windowList()) {
        if (!w.dock || w.output !== screen) continue;
        const d = w.frameGeometry;
        if (d.width >= d.height) {   // horizontal panels: menu bar on top, dock at the bottom
            if (d.y > g.y + g.height / 2) y2 = Math.min(y2, d.y - DOCK_DISTANCE);
            else y1 = Math.max(y1, d.y + d.height + GAP);
        } else if (d.x > g.x + g.width / 2) x2 = Math.min(x2, d.x - DOCK_DISTANCE);
        else x1 = Math.max(x1, d.x + d.width + GAP);
    }
    return { x: Math.round(x1), y: Math.round(y1), w: Math.round(x2 - x1), h: Math.round(y2 - y1) };
}

// Splits "total" into equal parts, respecting the minimum of each one. Returns positions,
// sizes and how much was missing. If it does not fit, parts overlap instead of leaving the screen.
function split(total, minimums) {
    const n = minimums.length, usable = total - GAP * (n - 1);
    const sizes = [], fixed = [];
    for (;;) {
        let rest = usable, free = 0;
        for (let i = 0; i < n; i++) if (fixed[i]) rest -= minimums[i]; else free++;
        const part = free ? Math.floor(rest / free) : 0;
        let changed = false;
        for (let i = 0; i < n; i++) if (!fixed[i] && minimums[i] > part) { fixed[i] = true; changed = true; }
        if (!changed) { for (let i = 0; i < n; i++) sizes[i] = Math.min(fixed[i] ? minimums[i] : part, total); break; }
    }
    const sum = sizes.reduce((a, b) => a + b, 0), missing = Math.max(0, sum - usable);
    const step = n > 1 && missing ? (total - sizes[n - 1]) / (n - 1) : 0;
    const pos = []; let p = 0;
    for (let i = 0; i < n; i++) { pos[i] = missing && n > 1 ? Math.round(i * step) : p; p += sizes[i] + GAP; }
    if (!missing) sizes[n - 1] = total - pos[n - 1];   // the last one absorbs the rounding
    return { pos: pos, sizes: sizes, missing: missing };
}

function build(area, columns, windows) {
    const groups = []; let k = 0;
    for (const c of columns) { groups.push(windows.slice(k, k + c)); k += c; }
    const h = split(area.w, groups.map(g => Math.max.apply(null, g.map(j => j.minW))));
    const places = []; let missing = h.missing;
    groups.forEach((g, i) => {
        const v = split(area.h, g.map(j => j.minH));
        missing += v.missing;
        g.forEach((j, l) => places.push({ j: j, x: area.x + h.pos[i], y: area.y + v.pos[l], w: h.sizes[i], h: v.sizes[l], alone: g.length === 1 }));
    });
    return { places: places, missing: missing };
}

function score(plan, penalty) {
    let n = plan.missing * 1000 + penalty;
    const hasStack = plan.places.some(l => !l.alone), hasFull = plan.places.some(l => l.alone);
    for (const l of plan.places) {
        n += Math.abs(l.x + l.w / 2 - l.j.cx) + Math.abs(l.y + l.h / 2 - l.j.cy);   // move as little as possible
        if (hasStack && hasFull && l.j.active && !l.alone) n += 2000;           // the window in use gets the bigger place
    }
    return n;
}

function best(area, windows) {
    const n = windows.length;
    if (!LAYOUTS[n]) {   // 7 or more: a grid, in the order they already are
        const cols = Math.ceil(Math.sqrt(n)), base = Math.floor(n / cols), extra = n % cols, d = [];
        for (let i = 0; i < cols; i++) d.push(base + (i >= cols - extra ? 1 : 0));
        return build(area, d, windows.slice().sort((a, b) => a.cx - b.cx || a.cy - b.cy));
    }
    let winner = null, lowest = Infinity;
    const attempt = (placed, left) => {
        if (!left.length) {
            for (const d of LAYOUTS[n]) {
                const p = build(area, d[0], placed), v = score(p, d[1]);
                if (v < lowest) { lowest = v; winner = p; }
            }
            return;
        }
        left.forEach((j, i) => attempt(placed.concat([j]), left.filter((_, k) => k !== i)));
    };
    attempt([], windows);
    return winner;
}

function tidy() {
    const screen = screenUnderMouse();
    const list = workspace.windowList().filter(w => eligible(w, screen));
    if (!list.length) return;
    const area = freeArea(screen);
    const plan = best(area, list.map(w => {
        const g = w.frameGeometry;
        return { w: w, cx: g.x + g.width / 2, cy: g.y + g.height / 2, active: w === workspace.activeWindow,
                 minW: Math.min(Math.max(w.minSize.width, 100), area.w), minH: Math.min(Math.max(w.minSize.height, 60), area.h) };
    }));
    for (const l of plan.places) {
        const w = l.j.w;
        if (w.tile) w.tile = null;
        if (w.maximizeMode !== 0) w.setMaximize(false, false);
        w.frameGeometry = { x: l.x, y: l.y, width: l.w, height: l.h };
    }
}

registerShortcut("noturno-tidy", "Tidy the windows of this screen", "Meta+O", tidy);
