import QtQuick

// Animated splash: the wallpaper rises out of black and a small glass card glides down.
Rectangle {
    id: root
    color: "black"
    property int stage

    Image {
        anchors.fill: parent
        source: "wallpaper.jpg"
        fillMode: Image.PreserveAspectCrop
        opacity: 0
        scale: 1.08
        NumberAnimation on opacity { to: 1; duration: 700; easing.type: Easing.OutCubic }
        NumberAnimation on scale { to: 1; duration: 3000; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: card
        width: 150; height: 52; radius: 26
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#66101014"
        border.width: 1; border.color: "#66ffffff"
        property real drop: 0
        y: -height + drop * (root.height * 0.82 + height)
        NumberAnimation on drop { to: 1; duration: 900; easing.type: Easing.OutCubic }

        Row {
            anchors.centerIn: parent
            spacing: 14
            Repeater {
                model: 3
                Rectangle {
                    id: dot
                    required property int index
                    width: 10; height: 10; radius: 5
                    color: "white"
                    opacity: 0.25
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        PauseAnimation { duration: dot.index * 180 }
                        NumberAnimation { to: 1; duration: 300 }
                        NumberAnimation { to: 0.25; duration: 300 }
                        PauseAnimation { duration: (2 - dot.index) * 180 }
                    }
                }
            }
        }
    }
}
