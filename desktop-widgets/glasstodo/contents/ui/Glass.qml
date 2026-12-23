import QtQuick

// Liquid glass: shows the wallpaper behind itself through a lens-edged pane.
Item {
    id: glass
    property string shape: "rounded"
    property color tint: "#2e0f1219"
    property real pillCap: 10000

    readonly property real pad: 40                 // room around the pane for the shadow
    property Item wallpaper: null
    property Item box: null                        // Plasma's container that moves the widget
    property point origin

    function find() {
        for (let p = glass.parent; p; p = p.parent) {
            if (!box && p.layout && p.layout.positionItem) box = p
            if (p.wallpaper && p.wallpaper.width !== undefined) { wallpaper = p.wallpaper; break }
        }
        track()
    }
    function track() { if (wallpaper) origin = glass.mapToItem(wallpaper, 0, 0) }
    onWidthChanged: track()
    onHeightChanged: track()
    Component.onCompleted: Qt.callLater(find)
    Timer { interval: 1000; running: true; repeat: true; onTriggered: glass.find() }
    Connections { target: glass.box; function onXChanged() { glass.track() } function onYChanged() { glass.track() } }

    ShaderEffectSource {
        id: behind
        visible: false
        sourceItem: glass.wallpaper
        sourceRect: Qt.rect(glass.origin.x - glass.pad, glass.origin.y - glass.pad, glass.width + 2 * glass.pad, glass.height + 2 * glass.pad)
        live: true
    }

    HoverHandler { id: over }
    PointHandler { id: touch }

    function corner(leafValue) {
        if (shape === "leaf") return leafValue
        if (shape === "square") return 12
        if (shape === "soft") return 52
        if (shape === "circle") return Math.min(width, height) / 2
        if (shape === "pill") return Math.min(height / 2, pillCap)
        return 28
    }

    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -glass.pad
        property var source: behind
        property vector2d size: Qt.vector2d(width, height)
        property vector2d pane: Qt.vector2d(glass.width, glass.height)
        property vector4d radii: Qt.vector4d(glass.corner(72), glass.corner(8), glass.corner(72), glass.corner(8))
        property color tint: glass.tint
        property vector2d mouse: over.hovered ? Qt.vector2d(over.point.position.x, over.point.position.y) : lastMouse
        property vector2d lastMouse: Qt.vector2d(glass.width / 2, glass.height / 2)
        property real power: glass.shape === "circle" || glass.shape === "pill" ? 2 : 2.8
        property real hover: over.hovered ? 1 : 0
        property real press: touch.active ? 1 : 0
        property real backed: glass.wallpaper ? 1 : 0
        Behavior on tint { ColorAnimation { duration: 500 } }
        Behavior on hover { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
        Behavior on press { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        fragmentShader: Qt.resolvedUrl("glass.frag.qsb")
    }
}
