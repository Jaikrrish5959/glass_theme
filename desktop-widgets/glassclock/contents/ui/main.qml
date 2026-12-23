import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: GlassCard {
        id: card
        property date now: new Date()
        Layout.minimumWidth: 200; Layout.minimumHeight: 100
        Timer { interval: 1000; running: true; repeat: true; onTriggered: card.now = new Date() }
        Column {
            anchors.centerIn: parent
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(card.now, "HH:mm"); color: "white"; font.family: "Inter"; font.weight: Font.ExtraLight; font.pixelSize: card.shape === "circle" ? Math.min(card.width, card.height) * 0.26 : Math.min(card.height * 0.46, card.width * 0.28); style: Text.Raised; styleColor: "#80000000" }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(card.now, "dddd, d MMMM"); color: "white"; font.family: "Inter"; font.pixelSize: card.shape === "circle" ? Math.min(card.width, card.height) * 0.065 : Math.min(card.height * 0.1, card.width * 0.06); style: Text.Raised; styleColor: "#80000000" }
        }
    }
}
