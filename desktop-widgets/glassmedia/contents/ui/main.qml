import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: GlassCard {
        id: card
        Layout.minimumWidth: 320; Layout.minimumHeight: 112
        Mpris.Mpris2Model { id: mpris }
        readonly property var player: mpris.currentPlayer
        readonly property bool playing: player !== null && player.playbackStatus === Mpris.PlaybackStatus.Playing
        readonly property bool hasArt: art.status === Image.Ready

        // colours come from the cover of whatever is playing
        Kirigami.ImageColors { id: palette; source: art }
        readonly property color mood: hasArt ? palette.dominant : "#7c5cff"
        readonly property color accent: hasArt ? Qt.hsla(Math.max(0, palette.highlight.hslHue), Math.max(0.55, palette.highlight.hslSaturation), 0.62, 1) : "#b79dff"
        tint: Qt.rgba(mood.r * 0.8, mood.g * 0.8, mood.b * 0.8, player ? 0.55 : 0.28)

        component Control: Rectangle {
            id: control
            property string icon
            property bool main: false
            signal clicked()
            width: main ? 34 : 30; height: width; radius: width / 2
            color: main ? card.accent : area.containsMouse ? "#4dffffff" : "#1fffffff"
            border.width: 1; border.color: "#40ffffff"
            scale: area.pressed ? 0.9 : area.containsMouse ? 1.08 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
            Behavior on color { ColorAnimation { duration: 300 } }
            Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: control.icon; isMask: true; color: control.main ? "#141418" : "white" }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: control.clicked() }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 14

            // cover art, or the app's icon when there is none
            Item {
                Layout.preferredWidth: height
                Layout.fillHeight: true
                Rectangle {
                    anchors.fill: parent; radius: 14
                    visible: !card.hasArt
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#8b6cff" }
                        GradientStop { position: 1; color: "#ff6ca8" }
                    }
                    Kirigami.Icon {
                        anchors.centerIn: parent; width: parent.width * 0.55; height: width
                        source: card.player && card.player.iconName ? card.player.iconName : "audio-x-generic-symbolic"
                    }
                }
                Image {
                    id: art
                    anchors.fill: parent
                    source: card.player && card.player.artUrl ? card.player.artUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(256, 256)
                    asynchronous: true
                    visible: false
                    onStatusChanged: if (status === Image.Ready) palette.update()
                }
                Rectangle { id: corners; anchors.fill: parent; radius: 14; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: art; visible: card.hasArt; maskEnabled: true; maskSource: corners }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: card.player && card.player.track ? card.player.track : "Nothing playing"; color: "white"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold; style: Text.Raised; styleColor: "#80000000" }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: card.player ? card.player.artist || card.player.identity : "Play something in any app"; color: "#e6ffffff"; font.family: "Inter"; font.pixelSize: 11; style: Text.Raised; styleColor: "#80000000" }
                Item { Layout.fillHeight: true }
                Row {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 12
                    Control { anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-backward-symbolic"; onClicked: if (card.player) card.player.Previous() }
                    Control { main: true; icon: card.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; onClicked: if (card.player) card.player.PlayPause() }
                    Control { anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-forward-symbolic"; onClicked: if (card.player) card.player.Next() }
                }
            }
        }
    }
}
