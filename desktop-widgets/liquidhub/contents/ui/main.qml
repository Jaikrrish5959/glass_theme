import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: GlassCard {
        Layout.minimumWidth: 280; Layout.minimumHeight: 230
        Hub { anchors.fill: parent }
    }
}
