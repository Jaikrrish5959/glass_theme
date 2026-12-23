import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

// One bubble in its own small window, so only the bubble catches the cursor.
Window {
    id: win
    property color tint: "#9fe8ff"
    property int index: 0
    property int size: 90 + (index * 37) % 70
    property real px: 0
    property real py: Math.random() * Screen.height * 1.4
    property real speed: 1.0 + Math.random() * 1.2
    property real burst: 0          // 0 = whole, 0..1 = popping

    width: Math.round(size * 1.3); height: width
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    LayerShell.Window.scope: "glass-bubble"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorLeft
    LayerShell.Window.margins.left: Math.round(px)
    LayerShell.Window.margins.top: Math.round(py)
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.activateOnShow: false

    function respawn() {
        burst = 0
        speed = 1.0 + Math.random() * 1.2
        px = Math.random() * (Screen.width - width)
        py = Screen.height + Math.random() * 300
    }
    function step() {
        if (popping.running) return
        py -= speed
        shine.rotation = Math.sin(py / 40) * 14     // also makes the window redraw, which applies the move
        if (py < -height) respawn()
    }
    function pop() { if (!popping.running) popping.start() }
    Component.onCompleted: px = Math.random() * (Screen.width - width)

    SequentialAnimation {
        id: popping
        NumberAnimation { target: win; property: "burst"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
        ScriptAction { script: win.respawn() }
    }

    Rectangle {
        anchors.centerIn: parent
        width: win.size; height: width; radius: width / 2
        color: Qt.rgba(win.tint.r, win.tint.g, win.tint.b, 0.18)
        border.width: 2; border.color: Qt.rgba(win.tint.r, win.tint.g, win.tint.b, 0.8)
        scale: 1 + win.burst * 0.3
        opacity: 1 - Math.min(1, win.burst * 2)
        Item {
            id: shine
            anchors.fill: parent
            Rectangle { x: parent.width * 0.18; y: x; width: parent.width * 0.22; height: width * 0.7; radius: height / 2; rotation: -40; color: "#ccffffff" }
            Rectangle { x: parent.width * 0.72; y: x; width: parent.width * 0.08; height: width; radius: width / 2; color: "#80ffffff" }
        }
    }
    Repeater {   // droplets left behind by the pop
        model: 10
        Rectangle {
            required property int index
            readonly property real angle: index * Math.PI / 5
            readonly property real reach: win.size * (0.35 + 0.27 * win.burst)
            visible: win.burst > 0
            width: 9 * (1 - win.burst) + 2; height: width; radius: width / 2
            x: win.width / 2 + Math.cos(angle) * reach - width / 2
            y: win.height / 2 + Math.sin(angle) * reach - height / 2
            color: win.tint; opacity: 1 - win.burst
        }
    }
    // pop as soon as the cursor is over the round part
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        function touch(m) { if (Math.hypot(m.x - width / 2, m.y - height / 2) <= win.size / 2) win.pop() }
        onPositionChanged: m => touch(m)
        onPressed: m => touch(m)
    }
}
