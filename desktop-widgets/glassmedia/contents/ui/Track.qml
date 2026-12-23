import QtQuick

// A line you can click or drag. value and picked() run from 0 to 1.
Item {
    id: track
    property real value: 0
    property color accent: "white"
    property bool live: false           // report while dragging, not only on release
    property real dragged: 0
    readonly property bool held: area.pressed
    readonly property real shown: Math.max(0, Math.min(1, held ? dragged : value))
    signal picked(real to)
    implicitHeight: 16
    opacity: enabled ? 1 : 0.4

    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: "#40ffffff" }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * track.shown; height: 4; radius: 2; color: track.accent }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; x: parent.width * track.shown - width / 2; width: area.containsMouse || track.held ? 12 : 8; height: width; radius: width / 2; color: "white" }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function at(x) { return Math.max(0, Math.min(1, x / width)) }
        onPressed: m => { track.dragged = at(m.x); if (track.live) track.picked(track.dragged) }
        onPositionChanged: m => { if (!pressed) return; track.dragged = at(m.x); if (track.live) track.picked(track.dragged) }
        onReleased: track.picked(track.dragged)
    }
}
