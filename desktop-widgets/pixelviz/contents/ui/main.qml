import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    readonly property string helper: decodeURIComponent(Qt.resolvedUrl("../code/levels.py").toString().replace("file://", ""))
    property var levels: []
    property int quiet: 0
    property bool waiting: false
    signal frame()

    // the helper quits by itself a few seconds after the widget stops asking
    P5.DataSource {
        id: shell
        engine: "executable"
        onNewData: source => disconnectSource(source)
        function start() { connectSource("setsid -f python3 -I '" + root.helper + "'") }
    }
    Component.onCompleted: shell.start()

    function ask() {
        if (waiting) return
        waiting = true
        const req = new XMLHttpRequest()
        req.onreadystatechange = () => {
            if (req.readyState !== XMLHttpRequest.DONE) return
            waiting = false
            if (req.status !== 200) { shell.start(); quiet = 100; return }
            levels = req.responseText.split(",").map(Number)
            quiet = levels.some(v => v > 0.02) ? 0 : quiet + 1
            frame()
        }
        req.open("GET", "http://127.0.0.1:47831/")
        req.send()
    }
    // about 30 frames a second with sound, 4 when silent
    Timer { interval: root.quiet > 60 ? 250 : 33; running: true; repeat: true; onTriggered: root.ask() }

    fullRepresentation: GlassCard {
        Layout.minimumWidth: 160; Layout.minimumHeight: 160
        Pixels {
            id: pixels
            anchors.fill: parent; anchors.margins: 12
            Connections { target: root; function onFrame() { pixels.step(root.levels) } }
        }
    }
}
