import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.plasma.private.volume as Vol
import org.kde.kirigami as Kirigami

// Mute button, volume bar and percentage
RowLayout {
    id: control
    property var target: null
    property string iconName
    property string mutedIcon: iconName
    readonly property bool muted: !!target && target.muted
    readonly property int percent: target ? Math.round(target.volume / Vol.PulseAudio.NormalVolume * 100) : 0
    spacing: Kirigami.Units.smallSpacing
    enabled: !!target

    PC3.ToolButton {
        icon.name: control.muted ? control.mutedIcon : control.iconName
        opacity: control.muted ? 0.5 : 1
        text: control.muted ? i18n("Unmute") : i18n("Mute")
        display: PC3.AbstractButton.IconOnly
        PC3.ToolTip.text: text
        PC3.ToolTip.visible: hovered
        onClicked: control.target.muted = !control.target.muted
    }
    PC3.Slider {
        id: bar
        Layout.fillWidth: true
        from: 0; to: 100
        opacity: control.muted ? 0.5 : 1
        Binding { target: bar; property: "value"; value: Math.min(100, control.percent); when: !bar.pressed }
        onMoved: {
            control.target.volume = Math.round(value / 100 * Vol.PulseAudio.NormalVolume)
            if (control.muted && value > 0) control.target.muted = false
        }
    }
    PC3.Label {
        text: control.muted ? i18nc("the volume is muted", "muted") : control.percent + "%"
        opacity: 0.7
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
        font.features: { "tnum": 1 }
    }
}
