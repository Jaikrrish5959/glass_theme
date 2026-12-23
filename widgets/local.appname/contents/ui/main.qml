import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    property string appName: "Finder"
    preferredRepresentation: fullRepresentation

    function refresh() {
        const name = tasks.data(tasks.activeTask, TaskManager.AbstractTasksModel.AppName)
        appName = name ? name : "Desktop"
    }

    TaskManager.TasksModel {
        id: tasks
        onActiveTaskChanged: root.refresh()
        onDataChanged: root.refresh()
        onCountChanged: root.refresh()
    }
    Component.onCompleted: refresh()

    fullRepresentation: PC3.Label {
        text: root.appName
        font.bold: true
        verticalAlignment: Text.AlignVCenter
        leftPadding: Kirigami.Units.smallSpacing
        rightPadding: Kirigami.Units.smallSpacing
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
    }
}
