import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "devices.js" as Devices

// The device in use has a check mark; click another one to switch
ColumnLayout {
    id: list
    property alias devices: repeater.model
    property bool input: false
    spacing: 0
    Repeater {
        id: repeater
        delegate: PC3.ItemDelegate {
            id: item
            required property var model
            readonly property var device: model.PulseObject
            readonly property bool current: !!device && device.default
            Layout.fillWidth: true
            text: Devices.name(device)
            highlighted: current
            onClicked: device.default = true
            contentItem: RowLayout {
                spacing: Kirigami.Units.smallSpacing * 2
                Kirigami.Icon { source: Devices.icon(item.device, list.input); implicitWidth: 18; implicitHeight: 18 }
                PC3.Label { Layout.fillWidth: true; text: item.text; textFormat: Text.PlainText; elide: Text.ElideRight; font.weight: item.current ? Font.DemiBold : Font.Normal }
                Kirigami.Icon { source: "checkmark"; implicitWidth: 16; implicitHeight: 16; visible: item.current }
            }
        }
    }
}
