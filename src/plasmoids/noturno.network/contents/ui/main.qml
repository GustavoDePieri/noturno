import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // level: -1 measuring, 0 offline, 1 poor, 2 fair, 3 good
    property int level: -1
    property real loss: 0
    property real delay: 0
    property real jitter: 0
    property var samples: []

    readonly property color tint: level === 3 ? "#34c759" : level === 2 ? "#ffcc00" : level >= 0 ? "#ff453a" : "#8e8e93"
    readonly property string title: level === 3 ? i18n("Good connection") : level === 2 ? i18n("Fair connection")
                                  : level === 1 ? i18n("Poor connection") : level === 0 ? i18n("No internet") : i18n("Measuring the connection…")
    readonly property string detail: level < 0 ? "" : level === 0 ? i18n("Nothing on the internet answered")
                                   : i18nc("response time and lost packets", "%1 ms response · %2% lost", Math.round(delay), Math.round(loss))

    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: "network-wired-activated"
    toolTipMainText: title
    toolTipSubText: detail

    // The better of the two servers counts; the colour uses the last 3 samples so it does not flicker
    function receive(output) {
        const read = output.trim().split("\n").map(l => l.trim().split(/\s+/).map(Number))
                           .filter(v => v.length === 3 && !v.some(isNaN) && v[1] >= 0)
                           .sort((a, b) => a[0] - b[0] || a[1] - b[1])
        if (read.length === 0) {
            samples = []
            loss = 100
            level = 0
            return
        }
        samples = samples.concat([read[0]]).slice(-3)
        const mean = i => samples.reduce((s, v) => s + v[i], 0) / samples.length
        loss = mean(0); delay = mean(1); jitter = mean(2)
        if (loss >= 15 || delay >= 200) level = 1
        else if (loss >= 3 || delay >= 80 || jitter >= 30) level = 2
        else level = 3
    }

    P5Support.DataSource {
        id: run
        engine: "executable"
        readonly property string meter: "sh '" + decodeURIComponent(Qt.resolvedUrl("../code/measure.sh").toString().replace("file://", "")).replace(/'/g, "'\\''") + "'"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === meter) root.receive(data["stdout"] || "")
        }
    }
    Timer {
        interval: root.level === 0 ? 10000 : 20000
        repeat: true; running: true; triggeredOnStart: true
        onTriggered: run.connectSource(run.meter)
    }

    compactRepresentation: MouseArea {
        id: area
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Item {
            id: drawing
            readonly property real u: Math.min(area.width, area.height, Kirigami.Units.iconSizes.smallMedium) / 22
            anchors.centerIn: parent
            width: 22 * u; height: 22 * u

            Rectangle { // screen
                x: 3 * drawing.u; y: 2 * drawing.u; width: 16 * drawing.u; height: 11 * drawing.u
                radius: 2 * drawing.u
                color: "transparent"
                border.width: 1.2 * drawing.u
                border.color: Kirigami.Theme.textColor
                opacity: root.level === 0 ? 0.5 : 1
            }
            Rectangle { // stand
                x: 8 * drawing.u; y: 14 * drawing.u; width: 6 * drawing.u; height: 1.2 * drawing.u
                radius: height / 2
                color: Kirigami.Theme.textColor
                opacity: root.level === 0 ? 0.5 : 1
            }
            Rectangle { // quality bar
                x: 3 * drawing.u; y: 17 * drawing.u; width: 16 * drawing.u; height: 3 * drawing.u
                radius: height / 2
                color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
                Rectangle {
                    height: parent.height; radius: height / 2
                    width: parent.width * (root.level === 2 ? 0.66 : root.level === 1 ? 0.33 : 1)
                    color: root.tint
                    Behavior on color { ColorAnimation { duration: 300 } }
                }
            }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 10
        ColumnLayout {
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.smallSpacing
                Rectangle { implicitWidth: 12; implicitHeight: 12; radius: 6; color: root.tint }
                Kirigami.Heading { level: 2; text: root.title }
            }
            PC3.Label { Layout.alignment: Qt.AlignHCenter; text: root.detail; opacity: 0.8 }
            PC3.Button {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Kirigami.Units.largeSpacing
                text: i18n("Network settings")
                icon.name: "configure"
                onClicked: { run.connectSource("systemsettings kcm_networkmanagement"); root.expanded = false }
            }
        }
    }
}
