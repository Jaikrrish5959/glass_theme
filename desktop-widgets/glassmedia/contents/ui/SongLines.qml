import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Seek line with times, and a volume line underneath.
ColumnLayout {
    id: lines
    property var player
    property bool playing: false
    property color accent: "white"
    readonly property bool held: seek.held || volume.held
    readonly property real length: player && player.length ? player.length : 0
    property real position: 0
    spacing: 2

    function clock(us) {
        const s = Math.max(0, Math.floor(us / 1e6))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }
    function read() {
        if (player && player.updatePosition) player.updatePosition()
        position = player && player.position ? player.position : 0
    }
    onPlayerChanged: read()
    Timer { interval: 500; running: lines.visible; repeat: true; triggeredOnStart: true; onTriggered: lines.read() }

    component Time: Text { style: Text.Raised; styleColor: "#73000000"; color: "#e6ffffff"; font.family: "Inter"; font.pixelSize: 10; Layout.preferredWidth: 30 }

    RowLayout {
        spacing: 8
        Time { text: lines.clock(seek.held ? seek.dragged * lines.length : lines.position); horizontalAlignment: Text.AlignRight }
        Track {
            id: seek
            Layout.fillWidth: true
            accent: lines.accent
            enabled: lines.length > 0 && lines.player !== null && lines.player.canSeek !== false
            value: lines.length > 0 ? lines.position / lines.length : 0
            onPicked: to => {
                if (!lines.player) return
                lines.player.Seek(Math.round(to * lines.length - lines.position))   // MPRIS seeks by an offset
                lines.position = to * lines.length
            }
        }
        Time { text: lines.clock(lines.length) }
    }
    RowLayout {
        spacing: 8
        Kirigami.Icon { Layout.preferredWidth: 30; Layout.preferredHeight: 14; isMask: true; color: "white"
            source: volume.shown <= 0.01 ? "audio-volume-muted-symbolic" : volume.shown < 0.5 ? "audio-volume-low-symbolic" : "audio-volume-high-symbolic" }
        Track {
            id: volume
            Layout.fillWidth: true
            live: true
            accent: lines.accent
            enabled: lines.player !== null && lines.player.volume !== undefined && lines.player.canControl !== false
            value: lines.player && lines.player.volume !== undefined ? lines.player.volume : 0
            onPicked: to => { if (lines.player) lines.player.changeVolume(to - lines.player.volume, false) }
        }
        Item { Layout.preferredWidth: 30 }
    }
}
