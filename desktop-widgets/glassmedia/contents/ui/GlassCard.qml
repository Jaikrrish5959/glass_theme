import QtCore
import QtQuick
import QtQuick.Layouts

// Clear glossy pane: faint fill, bright rim and a diagonal shine.
Rectangle {
    id: card_
    color: "transparent"
    property color tint: "#2e0f1219"
    property bool busy: false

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

    Glass {
        anchors.centerIn: parent
        width: card_.shape === "circle" ? Math.min(card_.width, card_.height) : card_.width
        height: card_.shape === "circle" ? width : card_.height
        shape: card_.shape
        tint: card_.tint
        pillCap: 44
    }
    HoverHandler { id: over }
    Rectangle {
        z: 10
        width: 22; height: 22; radius: 11
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 4 }
        visible: over.hovered
        color: pick.containsMouse ? "#66ffffff" : "#33000000"
        border.width: 1; border.color: "#66ffffff"
        Text { style: Text.Raised; styleColor: "#73000000"; anchors.centerIn: parent; text: "◇"; color: "white"; font.pixelSize: 13 }
        MouseArea { id: pick; anchors.fill: parent; hoverEnabled: true; onClicked: card_.nextShape() }
    }

    // ---- drag an edge or corner to resize ----
    property int edges: 0           // how many handles are hovered or held
    property rect start
    function resizeStart() {
        box = findBox()
        if (!box) return
        settle.stop()
        start = Qt.rect(box.x, box.y, box.width, box.height)
        box.layout.releaseSpace(box)
        box.z = 10
    }
    // sx, sy: which side is held (-1 left/top, 1 right/bottom, 0 neither); dx, dy: mouse travel
    function resizeMove(sx, sy, dx, dy) {
        if (!box) return
        const area = box.parent, snap = v => Math.round(v / 16) * 16
        const minW = Math.max(120, box.Layout.minimumWidth), minH = Math.max(96, box.Layout.minimumHeight)
        const right = start.x + start.width, bottom = start.y + start.height
        if (sx > 0) box.width = Math.max(minW, Math.min(area.width - start.x, snap(start.width + dx)))
        if (sy > 0) box.height = Math.max(minH, Math.min(area.height - start.y, snap(start.height + dy)))
        if (sx < 0) { const w = Math.max(minW, Math.min(right, snap(start.width - dx))); box.x = right - w; box.width = w }
        if (sy < 0) { const h = Math.max(minH, Math.min(bottom, snap(start.height - dy))); box.y = bottom - h; box.height = h }
    }
    Repeater {
        model: [ [-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, -1], [-1, 1], [1, 1] ]
        MouseArea {
            id: edge
            required property var modelData
            readonly property int sx: modelData[0]
            readonly property int sy: modelData[1]
            readonly property bool corner: sx !== 0 && sy !== 0
            readonly property bool active: containsMouse || pressed
            property point at
            z: corner ? 12 : 11
            width: corner ? 20 : sx !== 0 ? 10 : card_.width - 40
            height: corner ? 20 : sy !== 0 ? 10 : card_.height - 40
            x: sx < 0 ? 0 : sx > 0 ? card_.width - width : 20
            y: sy < 0 ? 0 : sy > 0 ? card_.height - height : 20
            hoverEnabled: true
            preventStealing: true
            cursorShape: !corner ? (sx !== 0 ? Qt.SizeHorCursor : Qt.SizeVerCursor) : sx === sy ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
            onActiveChanged: card_.edges += active ? 1 : -1
            onPressed: m => { at = mapToItem(null, m.x, m.y); card_.resizeStart() }
            onPositionChanged: m => {
                if (!pressed) return
                const now = mapToItem(null, m.x, m.y)
                card_.resizeMove(sx, sy, now.x - at.x, now.y - at.y)
            }
            onReleased: if (card_.box) settle.restart()
            Rectangle { anchors.centerIn: parent; visible: edge.corner && edge.active; width: 8; height: 8; radius: 4; color: "white" }
        }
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
        enabled: !card_.busy && card_.edges === 0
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
