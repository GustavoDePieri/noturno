import QtQuick
import QtQuick.Layouts

// How full it is: blue, amber from 85%, red from 95%
ColumnLayout {
    id: meter
    property string name
    property real used
    property real total
    readonly property real part: total > 0 ? Math.min(1, used / total) : 0
    readonly property color tint: part >= 0.95 ? "#e5534b" : part >= 0.85 ? "#fab219" : "#3987e5"
    function gb(v, digits) { return (v / 1073741824).toLocaleString(Qt.locale(), "f", digits) }

    spacing: 6
    visible: total > 0
    Layout.fillWidth: true

    RowLayout {
        Layout.fillWidth: true
        Caption { text: meter.name; color: "white"; font.weight: Font.Medium; Layout.fillWidth: true }
        Caption { text: i18nc("used of total", "%1 of %2 GB", meter.gb(meter.used, meter.total > 2e11 ? 0 : 1), meter.gb(meter.total, 0)) }
        Caption {
            text: (meter.part >= 0.85 ? "⚠ " : "") + Math.round(meter.part * 100) + "%"
            color: "white"; horizontalAlignment: Text.AlignRight; Layout.minimumWidth: 40
        }
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6; radius: 3
        color: Qt.rgba(meter.tint.r, meter.tint.g, meter.tint.b, 0.22)
        Rectangle {
            width: Math.max(6, parent.width * meter.part); height: parent.height; radius: 3
            color: meter.tint
            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        }
    }
}
