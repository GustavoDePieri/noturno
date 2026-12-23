import QtQuick
import QtQuick.Layouts

// CPU or GPU: usage first, then temperature, history and details
Item {
    id: block
    property string name
    property string model
    property color tint
    property real usage
    property real temperature
    property var points: []
    property var details: []   // [["Label", "value"], ...]; an empty value hides the row

    ColumnLayout {
        anchors.fill: parent
        spacing: 4

        RowLayout {
            spacing: 7
            Rectangle { implicitWidth: 9; implicitHeight: 9; radius: 5; color: block.tint }
            Caption { text: block.name; color: "white"; font.weight: Font.DemiBold; font.pixelSize: 15 }
            Caption {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: history.target >= 0
                    ? i18nc("%1 seconds ago the usage was %2 percent", "%1 s ago: %2%", (block.points.length - 1 - history.target) * 2, Math.round(block.points[history.target]))
                    : block.model
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Caption {
                text: Math.round(block.usage) + "%"
                color: "white"; font.pixelSize: 42; font.weight: Font.DemiBold; font.letterSpacing: -1.5
            }
            Item { Layout.fillWidth: true }
            Caption {
                // colour plus a sign, never colour alone
                text: (block.temperature >= 85 ? "⚠ " : "") + (block.temperature > 0 ? Math.round(block.temperature) + "°" : "")
                color: block.temperature >= 85 ? "#ff7b72" : block.temperature >= 75 ? "#fab219" : "white"
                font.pixelSize: 24
            }
        }
        History {
            id: history
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 40
            points: block.points
            tint: block.tint
        }
        Item { implicitHeight: 2 }
        Repeater {
            model: block.details.filter(d => d[1] !== "")
            RowLayout {
                required property var modelData
                Layout.fillWidth: true
                Caption { text: modelData[0]; Layout.fillWidth: true }
                Caption { text: modelData[1]; color: "#e6ffffff" }
            }
        }
    }
}
