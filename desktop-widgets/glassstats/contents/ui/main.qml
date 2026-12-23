import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.private.battery

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: GlassCard {
        id: card
        Layout.minimumWidth: 240; Layout.minimumHeight: 170
        Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage" }
        Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent" }
        Sensors.Sensor { id: disk; sensorId: "disk/all/usedPercent" }
        BatteryControlModel { id: power }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            Repeater {
                model: {
                    const rows = [ { name: "CPU", v: cpu.value }, { name: "Memory", v: ram.value }, { name: "Disk", v: disk.value } ]
                    if (power.hasCumulative) rows.push({ name: power.pluggedIn ? "Charging" : "Battery", v: power.percent })
                    return rows
                }
                delegate: ColumnLayout {
                    id: row
                    required property var modelData
                    readonly property real pct: Math.max(0, Math.min(100, Number(modelData.v) || 0))
                    Layout.fillWidth: true
                    spacing: 4
                    RowLayout {
                        Text { text: row.modelData.name; color: "white"; font.family: "Inter"; font.pixelSize: 13; style: Text.Raised; styleColor: "#80000000"; Layout.fillWidth: true }
                        Text { text: Math.round(row.pct) + "%"; color: "white"; font.family: "Inter"; font.pixelSize: 13; style: Text.Raised; styleColor: "#80000000" }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 6; radius: 3; color: "#33ffffff"
                        Rectangle { width: parent.width * row.pct / 100; height: 6; radius: 3; color: "#e6ffffff" }
                    }
                }
            }
        }
    }
}
