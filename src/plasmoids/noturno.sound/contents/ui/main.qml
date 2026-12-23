import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.volume as Vol
import org.kde.kirigami as Kirigami
import "devices.js" as Devices

PlasmoidItem {
    id: root

    readonly property var output: Vol.PreferredDevice.sink
    readonly property var microphone: Vol.PreferredDevice.source
    readonly property int volume: output ? Math.round(output.volume / Vol.PulseAudio.NormalVolume * 100) : 0
    readonly property bool muted: !output || output.muted
    readonly property string iconName: muted || volume === 0 ? "audio-volume-muted" : volume < 34 ? "audio-volume-low" : volume < 67 ? "audio-volume-medium" : "audio-volume-high"

    function change(step) {
        if (!output) return
        output.volume = Math.round(Math.max(0, Math.min(100, volume + step)) / 100 * Vol.PulseAudio.NormalVolume)
        if (step > 0) output.muted = false
    }

    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: iconName
    toolTipMainText: muted ? i18n("Sound is muted") : i18n("Volume %1%", volume)
    toolTipSubText: (output ? Devices.name(output) + "\n" : "") + i18n("Scroll: volume  ·  Middle click: mute")

    P5Support.DataSource { id: run; engine: "executable"; onNewData: source => disconnectSource(source) }
    Vol.PulseObjectFilterModel { id: outputs; sourceModel: Vol.SinkModel {} filterOutInactiveDevices: true }
    Vol.PulseObjectFilterModel {
        id: inputs; sourceModel: Vol.SourceModel {} filterOutInactiveDevices: true
        filters: [{ role: "Name", value: n => !/\.monitor$/.test(n) }]
    }
    Vol.PulseObjectFilterModel { id: apps; sourceModel: Vol.SinkInputModel {} filters: [{ role: "VirtualStream", value: false }] }

    compactRepresentation: MouseArea {
        property int turned: 0
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: ev => {
            if (ev.button === Qt.MiddleButton) { if (root.output) root.output.muted = !root.output.muted }
            else root.expanded = !root.expanded
        }
        onWheel: ev => {
            turned += ev.angleDelta.y
            const steps = Math.trunc(turned / 120)
            if (steps !== 0) { turned -= steps * 120; root.change(steps * 5) }
        }
        Kirigami.Icon { anchors.fill: parent; source: root.iconName; active: parent.containsMouse }
    }

    fullRepresentation: PlasmaExtras.Representation {
        id: menu
        property bool choosingMicrophone: false
        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: Math.min(column.implicitHeight + Kirigami.Units.largeSpacing * 2, Kirigami.Units.gridUnit * 34)
        Layout.preferredHeight: Layout.minimumHeight

        contentItem: PC3.ScrollView {
            id: scroll
            contentWidth: availableWidth
            PC3.ScrollBar.horizontal.policy: PC3.ScrollBar.AlwaysOff
            Item {
                width: scroll.availableWidth
                implicitHeight: column.implicitHeight + Kirigami.Units.largeSpacing * 2
                ColumnLayout {
                    id: column
                    x: Kirigami.Units.largeSpacing * 1.5
                    y: Kirigami.Units.largeSpacing
                    width: parent.width - x * 2
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Heading { level: 4; text: i18n("Sound plays on") }
                    VolumeRow { Layout.fillWidth: true; target: root.output; iconName: root.iconName; mutedIcon: "audio-volume-muted" }
                    DeviceList { Layout.fillWidth: true; devices: outputs }

                    Kirigami.Separator { Layout.fillWidth: true; Layout.topMargin: Kirigami.Units.smallSpacing; Layout.bottomMargin: Kirigami.Units.smallSpacing }

                    RowLayout {
                        Layout.fillWidth: true
                        Kirigami.Heading { level: 4; text: root.microphone ? Devices.name(root.microphone) : i18n("No microphone"); textFormat: Text.PlainText; Layout.fillWidth: true; elide: Text.ElideRight }
                        PC3.ToolButton {
                            text: menu.choosingMicrophone ? i18n("Close") : i18nc("choose another microphone", "Change")
                            icon.name: menu.choosingMicrophone ? "arrow-up" : "arrow-down"
                            visible: inputs.count > 1
                            onClicked: menu.choosingMicrophone = !menu.choosingMicrophone
                        }
                    }
                    VolumeRow { Layout.fillWidth: true; target: root.microphone; iconName: "audio-input-microphone"; mutedIcon: "microphone-sensitivity-muted" }
                    DeviceList { Layout.fillWidth: true; devices: inputs; input: true; visible: menu.choosingMicrophone }

                    Kirigami.Separator { Layout.fillWidth: true; visible: playing.count > 0; Layout.topMargin: Kirigami.Units.smallSpacing; Layout.bottomMargin: Kirigami.Units.smallSpacing }
                    Kirigami.Heading { level: 4; text: i18n("Apps playing sound"); visible: playing.count > 0 }
                    Repeater {
                        id: playing
                        model: apps
                        delegate: ColumnLayout {
                            id: app
                            required property var model
                            readonly property var stream: model.PulseObject
                            Layout.fillWidth: true
                            spacing: 0
                            PC3.Label {
                                Layout.fillWidth: true
                                text: app.stream ? (app.stream.client ? app.stream.client.name : app.stream.name) : ""
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                            }
                            VolumeRow { Layout.fillWidth: true; target: app.stream; iconName: app.stream && app.stream.iconName ? app.stream.iconName : "audio-volume-high"; mutedIcon: "audio-volume-muted" }
                        }
                    }

                    PC3.ToolButton {
                        Layout.alignment: Qt.AlignRight
                        text: i18n("More options")
                        icon.name: "configure"
                        onClicked: { run.connectSource("systemsettings kcm_pulseaudio"); root.expanded = false }
                    }
                }
            }
        }
    }
}
