// Menu bar on top and floating dock at the bottom of every screen.
// Widgets that are not installed are skipped, so the layout works with stock Plasma too.
const launcherIcon = "";   // empty = moon of the Noturno icon theme; the store version points to a file
function has(id) { return knownWidgetTypes.indexOf(id) >= 0; }
function add(panel, id, group, values) {
    if (!has(id)) return null;
    const w = panel.addWidget(id);
    if (w && group) {
        w.currentConfigGroup = [group];
        for (const k in values) w.writeConfig(k, values[k]);
    }
    return w;
}

// dock launchers: file manager and browser of the user, plus the usual KDE apps that exist here
const launchers = ["preferred://filemanager", "preferred://browser"];
for (const a of ["org.kde.konsole", "org.kde.kate", "org.kde.discover", "systemsettings"])
    if (applicationExists(a + ".desktop")) launchers.push("applications:" + a + ".desktop");

// Noturno has its own volume, network and music widgets; the stock ones move to the hidden area of the tray
function tidyTray(tray) {
    const hidden = [];
    if (has("noturno.sound")) hidden.push("org.kde.plasma.volume");
    if (has("noturno.network")) hidden.push("org.kde.plasma.networkmanagement");
    if (has("noturno.music")) hidden.push("org.kde.plasma.mediacontroller");
    if (!tray || !hidden.length) return;
    const old = tray.readConfig("SystrayContainmentId");   // where older Plasma 6 versions keep it
    const target = old ? desktopById(old) : tray;
    if (!target) return;
    target.currentConfigGroup = ["General"];
    target.writeConfig("hiddenItems", hidden);
    const mine = ["noturno.network", "noturno.sound"].filter(has);
    const now = String(target.readConfig("extraItems") || "").split(",").filter(i => i && mine.indexOf(i) < 0);
    target.writeConfig("extraItems", now.concat(mine));
    target.writeConfig("shownItems", mine);
    target.reloadConfig();
}

for (let s = 0; s < screenCount; s++) {
    const bar = new Panel;
    bar.screen = s;
    bar.location = "top";
    bar.height = 32;
    bar.floating = false;
    bar.opacity = "translucent";
    add(bar, "org.kde.plasma.kickoff", "General", launcherIcon ? { icon: userDataPath() + launcherIcon } : {});
    add(bar, "org.kde.plasma.appmenu");
    add(bar, "org.kde.plasma.panelspacer");
    add(bar, "noturno.music");
    add(bar, "luisbocanegra.audio.visualizer", "General", { barCount: 24, barGap: 3, barWidth: 3, length: 150, roundedBars: true, hideWhenIdle: true });
    add(bar, "org.kde.plasma.panelspacer");
    add(bar, "noturno.temps");
    add(bar, "org.kde.plasma.marginsseparator");
    tidyTray(add(bar, "org.kde.plasma.systemtray"));
    add(bar, "org.kde.plasma.marginsseparator");
    add(bar, "org.kde.plasma.digitalclock", "Appearance", { showDate: true, dateDisplayFormat: 1, autoFontAndSize: false, fontFamily: "Inter", fontSize: 11, fontWeight: 500 });

    const dock = new Panel;
    dock.screen = s;
    dock.location = "bottom";
    dock.height = 44;
    dock.floating = true;
    dock.lengthMode = "fit";
    dock.alignment = "center";
    dock.opacity = "translucent";
    add(dock, "org.kde.plasma.icontasks", "General", { iconSpacing: 0, taskHoverEffect: false, showOnlyCurrentScreen: true, launchers: launchers });
    add(dock, "noturno.trash");
}

const all = desktops();
for (const d of all) {
    d.wallpaperPlugin = "org.kde.image";
}
// large clock on the main screen, dashboard on the second one
if (all.length > 0 && has("noturno.clock")) {
    const g = screenGeometry(all[0].screen);
    all[0].addWidget("noturno.clock", g.width - 544, 64, 496, 224);
}
if (all.length > 1 && has("noturno.dashboard")) {
    const g = screenGeometry(all[1].screen);
    all[1].addWidget("noturno.dashboard", g.width - 512, 64, 480, 480);
}
