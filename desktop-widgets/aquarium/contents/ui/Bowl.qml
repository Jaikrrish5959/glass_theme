import QtQuick

// The fishbowl. Water is the battery, fish are apps, bubbles mean music.
Item {
    id: tank
    property real level: 100           // battery percent
    property bool charging: false
    property var apps: []              // [{ id, name, icon }]
    property bool playing: false
    property color tint: "#9fe8ff"

    property real fill: 0.12 + 0.80 * Math.max(0, Math.min(100, level)) / 100
    Behavior on fill { NumberAnimation { duration: 1800; easing.type: Easing.InOutQuad } }
    readonly property real surface: height * (1 - fill)
    readonly property color water: level <= 15 && !charging ? "#c0506a" : "#2f9fd0"

    ListModel { id: fishes }
    property var icons: ({})
    onAppsChanged: {
        const wanted = {}
        apps.forEach(a => { wanted[a.id] = a; icons[a.id] = a.icon })
        const have = {}
        for (let i = 0; i < fishes.count; i++) {
            const f = fishes.get(i)
            have[f.appId] = true
            fishes.setProperty(i, "leaving", !wanted[f.appId])
        }
        apps.forEach(a => { if (!have[a.id]) { have[a.id] = true; fishes.append({ appId: a.id, name: a.name, leaving: false }) } })
        sweep.restart()
    }
    // drop the fish that have finished swimming out
    Timer { id: sweep; interval: 1600; onTriggered: { for (let i = fishes.count - 1; i >= 0; i--) if (fishes.get(i).leaving) fishes.remove(i) } }

    readonly property var colours: ["#ff9a4d", "#ffd24d", "#ff6f91", "#7ee081", "#b794ff", "#ff7a59"]
    function colourFor(id) { let h = 0; for (let i = 0; i < id.length; i++) h = (h * 31 + id.charCodeAt(i)) % 997; return colours[h % colours.length] }

    // a full circle seen through a clipping window: round water and sand without any mask
    component Fill: Item {
        id: fillBox
        property real from
        property alias paint: disc
        y: from; width: tank.width; height: tank.height - from
        clip: true
        Rectangle { id: disc; x: 2; y: 2 - fillBox.from; width: tank.width - 4; height: tank.height - 4; radius: width / 2 }
    }
    function chord(at) { const r = width / 2 - 2; return 2 * Math.sqrt(Math.max(0, r * r - (at - width / 2) * (at - width / 2))) }

    Item {
        id: inside
        anchors.fill: parent

        Fill {
            from: tank.surface
            paint.gradient: Gradient {
                GradientStop { position: 0.2; color: Qt.rgba(tank.water.r, tank.water.g, tank.water.b, 0.55) }
                GradientStop { position: 1; color: Qt.rgba(tank.water.r * 0.4, tank.water.g * 0.4, tank.water.b * 0.55, 0.75) }
            }
        }
        Rectangle { y: tank.surface - 2; anchors.horizontalCenter: parent.horizontalCenter; width: tank.chord(tank.surface); height: 4; radius: 2; color: "#73ffffff" }
        // water pouring back in while plugged in
        Item {
            visible: tank.charging && tank.level < 100
            x: parent.width / 2 - 4; width: 8; height: tank.surface
            Rectangle { x: 1; width: 6; height: parent.height; radius: 3; color: "#8085d8ff" }
            Repeater {
                model: 3
                Rectangle {
                    required property int index
                    width: 8; height: 14; radius: 4; color: "#ccdff6ff"
                    YAnimator on y { from: 0; to: Math.max(0, tank.surface - 14); duration: 700 + index * 130; loops: Animation.Infinite; running: tank.charging && tank.level < 100 }
                }
            }
        }
        Fill { from: tank.height - 24; paint.color: "#99c9a66b" }   // sand

        Repeater {
            model: fishes
            Fish {
                required property string appId
                required property var model
                name: model.name
                leaving: model.leaving
                bowl: tank
                icon: tank.icons[appId]
                body: tank.colourFor(appId)
            }
        }
        Repeater {
            model: tank.playing ? 6 : 0
            Rectangle {
                id: b
                required property int index
                width: 6 + index % 3 * 3; height: width; radius: width / 2
                x: tank.width * (0.28 + 0.44 * ((index * 0.37) % 1)); y: tank.height - 30
                color: Qt.rgba(tank.tint.r, tank.tint.g, tank.tint.b, 0.45); border.width: 1; border.color: tank.tint
                YAnimator on y { from: tank.height - 30; to: tank.surface; duration: 2200 + b.index * 330; loops: Animation.Infinite }
            }
        }
    }

    Text {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
        text: Math.round(tank.level) + "%" + (tank.charging ? "  ⚡" : "")
        color: "white"; font.family: "Inter"; font.pixelSize: 15; style: Text.Raised; styleColor: "#80000000"
    }
}
