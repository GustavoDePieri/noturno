import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property double cfg_zoom
    property double cfg_zoomDefault: 1.28

    Kirigami.FormLayout {
        QQC2.Slider {
            Kirigami.FormData.label: i18n("Icon under the mouse:")
            from: 100; to: 170; stepSize: 1
            value: cfg_zoom * 100
            onMoved: cfg_zoom = value / 100
        }
        QQC2.Label { text: cfg_zoom <= 1 ? i18n("Zoom is off") : i18n("%1% of the normal size", Math.round(cfg_zoom * 100)) }
    }
}
