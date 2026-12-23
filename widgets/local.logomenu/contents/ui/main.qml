import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.sessions as Sessions

PlasmoidItem {
    id: root
    Plasmoid.icon: "__HOME__/.local/share/icons/arch-white.svg"
    toolTipMainText: "Menu"

    Sessions.SessionManagement { id: session }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 11
        Layout.preferredWidth: Kirigami.Units.gridUnit * 11
        Layout.minimumHeight: implicitHeight
        Layout.maximumHeight: implicitHeight
        spacing: 0

        Repeater {
            model: [
                { label: "Lock", icon: "system-lock-screen", run: () => session.lock() },
                { label: "Sleep", icon: "system-suspend", run: () => session.suspend() },
                { label: "Log Out", icon: "system-log-out", run: () => session.requestLogout() },
                { label: "Restart", icon: "system-reboot", run: () => session.requestReboot() },
                { label: "Shut Down", icon: "system-shutdown", run: () => session.requestShutdown() }
            ]
            delegate: PC3.ItemDelegate {
                required property var modelData
                Layout.fillWidth: true
                text: modelData.label
                icon.name: modelData.icon
                onClicked: { root.expanded = false; modelData.run() }
            }
        }
    }
}
