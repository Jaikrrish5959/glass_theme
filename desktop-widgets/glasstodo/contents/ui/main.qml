import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    // kept in its own file, so removing the widget does not lose the list
    Settings {
        id: store
        location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/glass-todo.ini"
        property string tasks: "[]"
    }
    ListModel { id: tasks }
    function save() {
        const all = []
        for (let i = 0; i < tasks.count; i++) all.push({ title: tasks.get(i).title, done: tasks.get(i).done })
        store.tasks = JSON.stringify(all)
        store.sync()
    }
    function addTask(text) {
        const title = text.trim()
        if (!title) return
        tasks.append({ title: title, done: false })
        save()
    }
    Component.onCompleted: {
        try { JSON.parse(store.tasks).forEach(t => tasks.append(t)) } catch (e) { console.warn("to-do list unreadable:", e) }
    }

    fullRepresentation: GlassCard {
        Layout.minimumWidth: 280; Layout.minimumHeight: 240

        component Label: Text {
            color: "white"; font.family: "Inter"; font.pixelSize: 13
            style: Text.Raised; styleColor: "#80000000"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 10

            Label {
                text: "To-Do"; font.pixelSize: 16; font.weight: Font.Medium
            }
            ListView {
                id: list
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true
                spacing: 4
                model: tasks
                delegate: Item {
                    id: row
                    required property int index
                    required property string title
                    required property bool done
                    width: list.width
                    height: Math.max(26, name.implicitHeight + 8)
                    HoverHandler { id: over }
                    Rectangle {
                        id: tick
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18; height: 18; radius: 9
                        color: row.done ? "#ccffffff" : "transparent"
                        border.width: 1; border.color: "#ccffffff"
                        Text { anchors.centerIn: parent; visible: row.done; text: "✓"; color: "#202024"; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: { tasks.setProperty(row.index, "done", !row.done); root.save() } }
                    }
                    Label {
                        id: name
                        anchors { left: tick.right; leftMargin: 10; right: bin.left; verticalCenter: parent.verticalCenter }
                        text: row.title
                        wrapMode: Text.WordWrap
                        font.strikeout: row.done
                        opacity: row.done ? 0.55 : 1
                    }
                    Label {
                        id: bin
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 20; horizontalAlignment: Text.AlignRight
                        text: "✕"
                        opacity: over.hovered ? 0.9 : 0
                        MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: { tasks.remove(row.index); root.save() } }
                    }
                }
                Label { anchors.centerIn: parent; visible: list.count === 0; text: "Nothing to do"; opacity: 0.6 }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 34; radius: 17
                color: "#33000000"
                border.width: 1; border.color: field.activeFocus ? "#ccffffff" : "#40ffffff"
                TextInput {
                    id: field
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: "white"; font.family: "Inter"; font.pixelSize: 13
                    clip: true
                    activeFocusOnPress: true
                    onAccepted: { root.addTask(text); text = ""; list.positionViewAtEnd() }
                    Label { anchors.verticalCenter: parent.verticalCenter; visible: field.text === "" && !field.activeFocus; text: "Add a task, press Enter"; opacity: 0.7 }
                }
            }
        }
    }
}
