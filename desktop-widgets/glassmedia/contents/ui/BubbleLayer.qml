import QtQuick

Item {
    id: layer
    property color tint: "#9fe8ff"
    property int amount: 7
    Instantiator {
        id: all
        model: layer.amount
        delegate: Bubble { required property int modelData; index: modelData; tint: layer.tint; visible: true }
    }
    Timer {
        interval: 16; running: true; repeat: true
        onTriggered: { for (let i = 0; i < all.count; i++) if (all.objectAt(i)) all.objectAt(i).step() }
    }
}
