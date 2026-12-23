import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    property int stage
    readonly property int steps: 6

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#080a18" }
        GradientStop { position: 0.6; color: "#141b45" }
        GradientStop { position: 1.0; color: "#2b3a86" }
    }

    Column {
        anchors.centerIn: parent
        spacing: Kirigami.Units.gridUnit * 3
        opacity: root.stage >= 1 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "images/moon.svg"
            sourceSize: Qt.size(Kirigami.Units.gridUnit * 6, Kirigami.Units.gridUnit * 6)
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Kirigami.Units.gridUnit * 10
            height: 4
            radius: 2
            color: "#33ffffff"
            Rectangle {
                width: parent.width * Math.min(1, root.stage / root.steps)
                height: parent.height
                radius: 2
                color: "#eceef8"
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
    }
}
