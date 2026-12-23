import QtQuick
import org.kde.kirigami as Kirigami

// One open app. It wanders inside the water and swims out when the app closes.
Item {
    id: fish
    required property Item bowl
    property var icon
    property string name
    property bool leaving: false
    property color body: "#ff9a4d"
    property int facing: 1
    property int pace: 3500
    width: 48; height: 28
    x: -60; y: bowl.height * 0.75

    Behavior on x { XAnimator { duration: fish.pace; easing.type: Easing.InOutSine } }
    Behavior on y { YAnimator { duration: fish.pace; easing.type: Easing.InOutSine } }
    opacity: leaving ? 0 : 1
    Behavior on opacity { OpacityAnimator { duration: 1300 } }

    function wander() {
        const r = bowl.width / 2
        const top = bowl.surface + 8, bottom = bowl.height - height - 26
        const ny = top + Math.random() * Math.max(0, bottom - top)
        const dy = ny + height / 2 - r
        const half = Math.max(0, Math.sqrt(Math.max(0, r * r - dy * dy)) - width / 2 - 10)
        const nx = r - width / 2 + (Math.random() * 2 - 1) * half
        pace = 2500 + Math.random() * 2500
        facing = nx >= x ? 1 : -1
        x = nx; y = ny
    }
    onLeavingChanged: if (leaving) { pace = 1400; facing = 1; x = bowl.width - width }
    Component.onCompleted: Qt.callLater(wander)
    Timer { interval: fish.pace + 300; running: !fish.leaving; repeat: true; onTriggered: fish.wander() }
    Connections { target: fish.bowl; function onSurfaceChanged() { if (!fish.leaving) fish.wander() } }

    Item {
        anchors.fill: parent
        transform: Scale { origin.x: fish.width / 2; xScale: fish.facing }
        Rectangle {   // tail
            x: 1; anchors.verticalCenter: parent.verticalCenter
            width: 15; height: 15; rotation: 45; radius: 3; color: fish.body
        }
        Rectangle { x: 9; width: 38; height: parent.height; radius: height / 2; color: fish.body; border.width: 1; border.color: "#80ffffff" }
        Rectangle { x: 38; y: 7; width: 5; height: 5; radius: 3; color: "#10141c" }   // eye
    }
    Kirigami.Icon { x: fish.facing > 0 ? 15 : 17; anchors.verticalCenter: parent.verticalCenter; width: 17; height: 17; source: fish.icon }
    HoverHandler { id: over }
    Rectangle {
        visible: over.hovered
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.top }
        width: label.implicitWidth + 12; height: 18; radius: 9; color: "#cc101014"
        Text { style: Text.Raised; styleColor: "#73000000"; id: label; anchors.centerIn: parent; text: fish.name; color: "white"; font.pixelSize: 10 }
    }
}
