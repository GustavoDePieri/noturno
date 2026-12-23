import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "titles.js" as Titles

PlasmoidItem {
    id: root

    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property var names: player ? Titles.clean(player.track || "", player.artist || "") : { song: "", artist: "" }
    property bool shown: false

    // waits a little before hiding, so one click can resume
    onPlayingChanged: if (playing) { hide.stop(); shown = true; } else hide.restart()
    Timer { id: hide; interval: 5000; onTriggered: root.shown = false }

    Plasmoid.status: shown && names.song !== "" ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    toolTipMainText: names.song
    toolTipSubText: names.artist + "\n" + i18n("Click: play or pause  ·  Middle click: next")
    preferredRepresentation: fullRepresentation

    fullRepresentation: MouseArea {
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: ev => {
            if (!root.player) return;
            if (ev.button === Qt.MiddleButton) root.player.Next(); else root.player.PlayPause();
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing * 1.5
            opacity: root.playing ? 1 : 0.5
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Kirigami.ShadowedImage {
                implicitWidth: 18; implicitHeight: 18; radius: 4
                source: root.player ? root.player.artUrl : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(64, 64)
                visible: source != ""
            }
            PC3.Label {
                text: root.names.song
                textFormat: Text.PlainText
                elide: Text.ElideRight
                Layout.maximumWidth: 260
                font.weight: Font.DemiBold
            }
            PC3.Label {
                text: root.names.artist
                textFormat: Text.PlainText
                elide: Text.ElideRight
                Layout.maximumWidth: 150
                opacity: 0.6
                visible: text !== ""
            }
        }
    }
}
