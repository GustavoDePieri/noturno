import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property var cpuPoints: []
    property var gpuPoints: []

    Reading { id: cpuUse; ids: ["cpu/all/usage"] }
    Reading { id: cpuTemp; ids: ["cpu/all/averageTemperature", "cpu/all/maximumTemperature"] }
    Reading { id: cpuClock; ids: ["cpu/all/averageFrequency"] }
    Reading { id: cpuPeak; ids: ["cpu/all/maximumFrequency"] }
    Reading { id: cpuLoad; ids: ["cpu/loadaverages/loadaverage1"] }
    Reading { id: cpuCores; ids: ["cpu/all/coreCount"] }
    Reading { id: gpuUse; ids: ["gpu/gpu0/usage", "gpu/gpu1/usage", "gpu/all/usage"] }
    Reading { id: gpuName; ids: ["gpu/gpu0/name", "gpu/gpu1/name"] }
    Reading { id: gpuTemp; ids: ["gpu/gpu0/temperature", "gpu/gpu1/temperature"] }
    Reading { id: gpuHot; ids: ["gpu/gpu0/temp2", "gpu/gpu1/temp2"] }
    Reading { id: gpuClock; ids: ["gpu/gpu0/coreFrequency", "gpu/gpu1/coreFrequency"] }
    Reading { id: gpuPower; ids: ["gpu/gpu0/power1", "gpu/gpu0/power", "gpu/gpu1/power1", "gpu/gpu1/power"] }
    Reading { id: gpuFan; ids: ["gpu/gpu0/fan1", "gpu/gpu1/fan1"] }
    Reading { id: vramUsed; ids: ["gpu/gpu0/usedVram", "gpu/gpu1/usedVram"] }
    Reading { id: vramTotal; ids: ["gpu/gpu0/totalVram", "gpu/gpu1/totalVram"] }
    Reading { id: ramUsed; ids: ["memory/physical/used"] }
    Reading { id: ramTotal; ids: ["memory/physical/total"] }
    Reading { id: diskUsed; ids: ["disk/all/used"] }
    Reading { id: diskTotal; ids: ["disk/all/total"] }
    Reading { id: down; ids: ["network/all/download"] }
    Reading { id: up; ids: ["network/all/upload"] }
    Reading { id: uptime; ids: ["os/system/uptime"] }

    // the sensors only know the cores as "Core 1", so the processor name is read once
    property string cpuModel: ""
    P5Support.DataSource {
        engine: "executable"
        connectedSources: ["grep -m1 -E '^(model name|Model|Hardware)' /proc/cpuinfo"]
        onNewData: (source, data) => {
            root.cpuModel = root.shortName((data["stdout"] || "").split(":").slice(1).join(":"))
            disconnectSource(source)
        }
    }

    Timer {
        interval: 2000; running: true; repeat: true
        onTriggered: {
            root.cpuPoints = root.cpuPoints.concat([cpuUse.n]).slice(-60)
            root.gpuPoints = root.gpuPoints.concat([gpuUse.n]).slice(-60)
        }
    }

    function num(v, digits) { return v.toLocaleString(Qt.locale(), "f", digits) }
    function ghz(r) { return r.n > 0 ? num(r.n / 1000, 1) + " GHz" : "" }
    function speed(v) { return v >= 1048576 ? num(v / 1048576, 1) + " MB/s" : num(v / 1024, 0) + " KB/s" }
    function time(s) {
        const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60)
        return d > 0 ? i18nc("days, hours", "%1 d %2 h", d, h) : h > 0 ? i18nc("hours, minutes", "%1 h %2 min", h, m) : i18nc("minutes", "%1 min", m)
    }
    // "AMD Ryzen 7 5700X3D 8-Core Processor" -> "Ryzen 7 5700X3D"; "Navi 48 [Radeon RX 9070/9070 XT]" -> "Radeon RX 9070"
    function shortName(t) {
        const inside = t.match(/\[([^\]]+)\]/)
        return (inside ? inside[1] : t).replace(/\s+(w\/|with|@).*$/, "").split("/")[0]
            .replace(/\((R|TM|tm|r)\)/g, "").replace(/\b(AMD|Intel|NVIDIA|GeForce|Core|CPU|Processor|\d+-Core)\b.*?(?=\s|$)/g, "")
            .replace(/\s+/g, " ").trim()
    }

    fullRepresentation: Item {
        id: area
        Layout.minimumWidth: 320
        Layout.minimumHeight: 320
        Layout.preferredWidth: 480
        Layout.preferredHeight: 480

        // drawn at 480x480 and scaled as a whole when the widget is resized
        Item {
            width: 480; height: 480
            anchors.centerIn: parent
            scale: Math.min(area.width / width, area.height / height)

            Rectangle {
                anchors.fill: parent
                radius: 18
                color: "#d6161822"
                border { width: 1; color: "#1fffffff" }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 15

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 190
                    Layout.fillHeight: true
                    spacing: 26
                    Block {
                        Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1
                        name: i18n("CPU"); model: root.cpuModel; tint: "#3987e5"
                        usage: cpuUse.n; temperature: cpuTemp.n; points: root.cpuPoints
                        details: [
                            [i18n("Clock"), root.ghz(cpuClock)],
                            [i18n("Fastest core"), root.ghz(cpuPeak)],
                            [i18n("Threads"), cpuCores.n > 0 ? String(cpuCores.n) : ""],
                            [i18n("Load (1 min)"), cpuLoad.ok ? root.num(cpuLoad.n, 1) : ""]
                        ]
                    }
                    Block {
                        visible: gpuUse.ok
                        Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1
                        name: i18n("GPU"); model: root.shortName(String(gpuName.value || "")); tint: "#d95926"
                        usage: gpuUse.n; temperature: gpuTemp.n; points: root.gpuPoints
                        details: [
                            [i18n("Clock"), root.ghz(gpuClock)],
                            [i18n("Hot spot"), gpuHot.n > 0 ? Math.round(gpuHot.n) + "°" : ""],
                            [i18n("Power"), gpuPower.n > 0 ? Math.round(gpuPower.n) + " W" : ""],
                            [i18n("Fan"), !gpuFan.ok ? "" : gpuFan.n > 0 ? root.num(gpuFan.n, 0) + " rpm" : i18nc("the fan is not spinning", "stopped")]
                        ]
                    }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1fffffff" }

                Meter { name: i18n("Memory"); used: ramUsed.n; total: ramTotal.n }
                Meter { name: i18n("Video memory"); used: vramUsed.n; total: vramTotal.n }
                Meter { name: i18n("Disk"); used: diskUsed.n; total: diskTotal.n }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1fffffff" }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14
                    Caption { text: "↓ " + root.speed(down.n); color: "#e6ffffff" }
                    Caption { text: "↑ " + root.speed(up.n); color: "#e6ffffff" }
                    Item { Layout.fillWidth: true }
                    Caption { text: i18nc("time since the computer was turned on", "Up for %1", root.time(uptime.n)) }
                }
            }
        }
    }
}
