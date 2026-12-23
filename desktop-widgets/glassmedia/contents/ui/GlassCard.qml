import QtCore
import QtQuick

// Clear glossy pane: faint fill, bright rim and a diagonal shine.
Rectangle {
    id: card_
    color: "transparent"
    property color tint: "#1affffff"

    property var shapes: ["rounded", "pill", "leaf", "square"]
    Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/glass-shapes.ini"
        property string glassmedia: "rounded"
    }
    readonly property string shape: saved.glassmedia
    function nextShape() {
        saved.glassmedia = shapes[(shapes.indexOf(shape) + 1) % shapes.length]
        saved.sync()
    }

    component Pane: Rectangle {
        readonly property real round: card_.shape === "square" ? 6 : card_.shape === "soft" ? 52
            : card_.shape === "pill" || card_.shape === "circle" ? height / 2 : 24
        readonly property bool leaf: card_.shape === "leaf"
        topLeftRadius: leaf ? 72 : round
        bottomRightRadius: leaf ? 72 : round
        topRightRadius: leaf ? 8 : round
        bottomLeftRadius: leaf ? 8 : round
    }
    Pane {
        anchors.centerIn: parent
        width: card_.shape === "circle" ? Math.min(card_.width, card_.height) : card_.width
        height: card_.shape === "circle" ? width : card_.height
        color: card_.tint
        Behavior on color { ColorAnimation { duration: 500 } }
        border.width: 1
        border.color: "#66ffffff"
        Pane {
            anchors.fill: parent
            anchors.margins: 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#47ffffff" }
                GradientStop { position: 0.42; color: "#14ffffff" }
                GradientStop { position: 0.43; color: "#00ffffff" }
                GradientStop { position: 1.0; color: "#14000000" }
            }
        }
    }
    HoverHandler { id: over }
    Rectangle {
        z: 10
        width: 22; height: 22; radius: 11
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 4 }
        visible: over.hovered
        color: pick.containsMouse ? "#66ffffff" : "#33000000"
        border.width: 1; border.color: "#66ffffff"
        Text { anchors.centerIn: parent; text: "◇"; color: "white"; font.pixelSize: 13 }
        MouseArea { id: pick; anchors.fill: parent; hoverEnabled: true; onClicked: card_.nextShape() }
    }

    // ---- drag to move, snapping into line on release ----
    property var box: null          // Plasma's container that positions this widget
    property point from
    property point to
    function findBox() {
        for (let p = parent; p; p = p.parent)
            if (p.layout && p.layout.positionItem) return p
        return null
    }
    function nearest(value, options) {
        let best = Math.round(value / 16) * 16, gap = 48
        for (const o of options)
            if (Math.abs(o - value) < gap) { best = o; gap = Math.abs(o - value) }
        return best
    }
    function grab() {
        box = findBox()
        if (!box) return
        settle.stop()
        from = Qt.point(box.x, box.y)
        to = from
        box.layout.releaseSpace(box)
        box.z = 10
    }
    function drop() {
        if (!box) return
        const area = box.parent, w = box.width, h = box.height
        const xs = [48, (area.width - w) / 2, area.width - w - 48]
        const ys = [64, (area.height - h) / 2, area.height - h - 96]
        for (const other of area.children) {
            if (other === box || !other.layout || !other.visible || other.width <= 0) continue
            xs.push(other.x, other.x + other.width - w, other.x + other.width + 16, other.x - w - 16)
            ys.push(other.y, other.y + other.height - h, other.y + other.height + 16, other.y - h - 16)
        }
        box.x = Math.max(0, Math.min(area.width - w, nearest(to.x, xs)))
        box.y = Math.max(0, Math.min(area.height - h, nearest(to.y, ys)))
        settle.restart()
    }
    // once the move has finished: push off any overlap, then remember the place
    Timer {
        id: settle
        interval: 450
        onTriggered: {
            card_.box.layout.positionItem(card_.box)
            card_.box.layout.save()
            card_.box.z = 0
        }
    }
    HoverHandler { cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
    DragHandler {
        id: drag
        target: null
        onActiveChanged: active ? card_.grab() : card_.drop()
        onCentroidChanged: {
            if (!active || !card_.box) return
            card_.to = Qt.point(card_.from.x + centroid.scenePosition.x - centroid.scenePressPosition.x,
                                card_.from.y + centroid.scenePosition.y - centroid.scenePressPosition.y)
            card_.box.x = card_.to.x
            card_.box.y = card_.to.y
        }
    }
}
