import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property date now: new Date()
    readonly property bool twelveHours: /ap/i.test(Qt.locale().timeFormat(Locale.ShortFormat))

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            const n = new Date()
            if (n.getMinutes() !== root.now.getMinutes() || n.getDate() !== root.now.getDate())
                root.now = n
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 240
        Layout.minimumHeight: 120
        Layout.preferredWidth: 480
        Layout.preferredHeight: 220

        Column {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            Text {
                anchors.right: parent.right
                text: root.twelveHours ? Qt.formatTime(root.now, "h:mm AP").replace(/\s*[AP]M/i, "") : Qt.formatTime(root.now, "HH:mm")
                color: "white"
                font.family: "Inter"
                font.weight: Font.Light
                font.letterSpacing: -4
                font.pixelSize: Math.min(root.height * 0.62, root.width * 0.34)
                style: Text.Raised
                styleColor: "#40000000"
            }
            Text {
                anchors.right: parent.right
                text: root.now.toLocaleDateString(Qt.locale(), i18nc("Qt date format: weekday, month and day, no year", "dddd, MMMM d"))
                color: "#e6ffffff"
                font.family: "Inter"
                font.weight: Font.Medium
                font.pixelSize: Math.max(14, root.height * 0.11)
                style: Text.Raised
                styleColor: "#40000000"
            }
        }
    }
}
