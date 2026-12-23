import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // normal up to 74°, orange from 75° to 84°, red from 85°
    function tint(t) {
        if (t >= 85) return Kirigami.Theme.negativeTextColor
        if (t >= 75) return Kirigami.Theme.neutralTextColor
        return Kirigami.Theme.textColor
    }
    function degrees(t) { return t > 0 ? Math.round(t) + "°" : "--" }

    Reading { id: cpu; ids: ["cpu/all/averageTemperature", "cpu/all/maximumTemperature"] }
    Reading { id: gpu; ids: ["gpu/gpu0/temperature", "gpu/gpu1/temperature"] }
    Reading { id: gpuHot; ids: ["gpu/gpu0/temp2", "gpu/gpu1/temp2"] }
    Reading { id: gpuMemory; ids: ["gpu/gpu0/temp3", "gpu/gpu1/temp3"] }

    toolTipMainText: i18n("CPU %1", degrees(cpu.n)) + (gpu.n > 0 ? "  ·  " + i18n("GPU %1", degrees(gpu.n)) : "")
    toolTipSubText: [gpuHot.n > 0 ? i18n("GPU hot spot: %1", degrees(gpuHot.n)) : "",
                     gpuMemory.n > 0 ? i18n("GPU memory: %1", degrees(gpuMemory.n)) : ""].filter(t => t).join("\n")

    preferredRepresentation: fullRepresentation

    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            PC3.Label { text: i18n("CPU"); opacity: 0.6; font.pointSize: Kirigami.Theme.smallFont.pointSize }
            PC3.Label { text: root.degrees(cpu.n); color: root.tint(cpu.n); font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
            Item { implicitWidth: Kirigami.Units.smallSpacing; visible: gpu.n > 0 }
            PC3.Label { text: i18n("GPU"); opacity: 0.6; font.pointSize: Kirigami.Theme.smallFont.pointSize; visible: gpu.n > 0 }
            PC3.Label { text: root.degrees(gpu.n); color: root.tint(gpu.n); font.weight: Font.DemiBold; font.features: { "tnum": 1 }; visible: gpu.n > 0 }
        }
    }
}
