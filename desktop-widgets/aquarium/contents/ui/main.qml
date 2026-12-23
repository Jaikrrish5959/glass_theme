import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.plasma.private.battery
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    BatteryControlModel { id: power }
    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool playing: player !== null && player.playbackStatus === Mpris.PlaybackStatus.Playing

    // bubble colour comes from the song's cover
    Image { id: cover; visible: false; asynchronous: true; sourceSize: Qt.size(128, 128)
        source: root.player && root.player.artUrl ? root.player.artUrl : ""
        onStatusChanged: if (status === Image.Ready) palette.update() }
    Kirigami.ImageColors { id: palette; source: cover }
    readonly property color tint: cover.status === Image.Ready
        ? Qt.hsla(Math.max(0, palette.highlight.hslHue), Math.max(0.6, palette.highlight.hslSaturation), 0.68, 1) : "#9fe8ff"

    // one entry per open app
    property var apps: []
    function collect() {
        const list = []
        for (let i = 0; i < openApps.count; i++) {
            const o = openApps.objectAt(i)
            if (o) list.push({ id: o.model.AppId || o.model.AppName, name: o.model.AppName, icon: o.model.decoration })
        }
        apps = list
    }
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupApplications }
    Instantiator {
        id: openApps
        model: tasks
        delegate: QtObject { required property var model }
        onObjectAdded: Qt.callLater(root.collect)
        onObjectRemoved: Qt.callLater(root.collect)
    }

    fullRepresentation: GlassCard {
        Layout.minimumWidth: 200; Layout.minimumHeight: 200
        Bowl {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height); height: width
            level: power.hasCumulative ? power.percent : 100
            charging: power.pluggedIn
            apps: root.apps
            playing: root.playing
            tint: root.tint
        }
    }
}
