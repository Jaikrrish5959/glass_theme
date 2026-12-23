import QtQuick

// Small glass pill that lights up from where the cursor is.
Rectangle {
    id: pill
    property string text
    signal clicked()
    implicitWidth: label.implicitWidth + 22; implicitHeight: 26; radius: 13
    color: area.pressed ? "#55ffffff" : area.containsMouse ? "#33ffffff" : "#17ffffff"
    border.width: 1; border.color: area.containsMouse ? "#99ffffff" : "#40ffffff"
    scale: area.pressed ? 0.95 : 1
    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on scale { NumberAnimation { duration: 120 } }
    Text { id: label; anchors.centerIn: parent; text: pill.text; color: "white"; font.family: "Inter"; font.pixelSize: 11; style: Text.Raised; styleColor: "#73000000" }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.clicked() }
}
