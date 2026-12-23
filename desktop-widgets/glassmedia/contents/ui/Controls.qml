import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell

// Music controls floating above everything while bubbles are switched on.
Window {
    id: bar
    property var player
    property bool playing: false
    property color accent: "#b79dff"
    property url cover
    signal closed()

    width: 420; height: 128
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    LayerShell.Window.scope: "glass-bubble-controls"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorBottom
    LayerShell.Window.margins.bottom: 100
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.activateOnShow: false

    component Button: Rectangle {
        id: button
        property string icon
        property bool main: false
        signal clicked()
        anchors.verticalCenter: parent.verticalCenter
        width: main ? 40 : 32; height: width; radius: width / 2
        color: main ? bar.accent : area.containsMouse ? "#4dffffff" : "#1fffffff"
        Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: button.icon; isMask: true; color: button.main ? "#141418" : "white" }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
    }

    Rectangle {
        anchors.fill: parent; radius: 30
        color: "#cc16161c"; border.width: 1; border.color: "#59ffffff"
        SongLines {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 14; rightMargin: 14; bottomMargin: 12 }
            player: bar.player; playing: bar.playing; accent: bar.accent
        }
        Row {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 14 }
            height: 44; spacing: 10
            Image { width: 44; height: 44; source: bar.cover; fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: 130
                Text { style: Text.Raised; styleColor: "#73000000"; width: parent.width; elide: Text.ElideRight; color: "white"; font.pixelSize: 13; font.weight: Font.DemiBold; text: bar.player && bar.player.track ? bar.player.track : "Nothing playing" }
                Text { style: Text.Raised; styleColor: "#73000000"; width: parent.width; elide: Text.ElideRight; color: "#ccffffff"; font.pixelSize: 11; text: bar.player ? bar.player.artist : "" }
            }
            Button { icon: "media-skip-backward-symbolic"; onClicked: if (bar.player) bar.player.Previous() }
            Button { main: true; icon: bar.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; onClicked: if (bar.player) bar.player.PlayPause() }
            Button { icon: "media-skip-forward-symbolic"; onClicked: if (bar.player) bar.player.Next() }
            Button { icon: "window-close-symbolic"; width: 26; onClicked: bar.closed() }
        }
    }
}
