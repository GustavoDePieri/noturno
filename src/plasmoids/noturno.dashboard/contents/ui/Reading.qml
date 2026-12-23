import QtQuick
import org.kde.ksysguard.sensors as Sensors

// One sensor as a number. With several ids, uses the first one this computer has.
Sensors.Sensor {
    id: reading
    property var ids: []
    property int index: 0
    readonly property bool ok: status === Sensors.Sensor.Ready && value !== undefined && value !== null && value !== ""
    readonly property real n: ok ? Number(value) || 0 : 0

    sensorId: ids[index] || ""
    updateRateLimit: 2000

    // a sensor that does not exist never answers, so give each one two seconds
    readonly property Timer next: Timer {
        interval: 2000; repeat: true
        running: !reading.ok && reading.index < reading.ids.length - 1
        onTriggered: reading.index++
    }
}
