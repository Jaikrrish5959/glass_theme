import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    Plasmoid.icon: "view-grid-symbolic"
    toolTipMainText: "Desktop widgets"

    // our widgets and where they go if no earlier position is saved
    readonly property var known: [
        { type: "local.glassclock", name: "Clock", geo: [48, 64, 336, 176] },
        { type: "local.glassstats", name: "System", geo: [48, 256, 336, 224] },
        { type: "local.glassmedia", name: "Music Player", geo: [48, 496, 336, 176] },
        { type: "local.glasstodo", name: "To-Do List", geo: [1536, 64, 336, 320] },
        { type: "local.aquarium", name: "Laptop Aquarium", geo: [1536, 760, 320, 320] },
        { type: "local.pixelviz", name: "Pixel Visualizer", geo: [704, 800, 336, 224] },
        { type: "local.liquidhub", name: "Clock and Weather", geo: [1184, 64, 336, 240] }
    ]
    property var present: []

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            const out = data.stdout || ""
            const line = out.split("\n").find(l => l.startsWith("WIDGETS:"))
            if (line !== undefined) root.present = line.slice(8).split(",").filter(t => t)
        }
    }
    // runs a Plasma desktop script; the script may only use double quotes
    function desktopScript(js) {
        const list = 'print("WIDGETS:" + desktops()[0].widgets().map(w => w.type).join(",") + "\\n");'
        shell.connectSource("qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '" + js + list + "' #" + Date.now())
    }
    function refresh() { desktopScript("") }
    function remove(type) {
        desktopScript('var d = desktops()[0]; d.widgets("' + type + '").forEach(w => { var g = w.geometry;'
            + ' d.currentConfigGroup = ["GlassWidgetPositions"]; d.writeConfig("' + type + '", [g.x, g.y, g.width, g.height].join(" ")); w.remove(); });')
    }
    function add(entry) {
        desktopScript('var d = desktops()[0]; d.currentConfigGroup = ["GlassWidgetPositions"];'
            + ' var g = String(d.readConfig("' + entry.type + '", "' + entry.geo.join(" ") + '")).split(" ").map(Number);'
            + ' if (!d.widgets("' + entry.type + '").length) d.addWidget("' + entry.type + '", g[0], g[1], g[2], g[3]);')
    }

    onExpandedChanged: if (expanded) refresh()
    Component.onCompleted: refresh()

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: implicitHeight
        spacing: Kirigami.Units.smallSpacing

        PC3.Label { text: "Desktop widgets"; font.bold: true; Layout.leftMargin: Kirigami.Units.largeSpacing }
        Repeater {
            model: {
                const rows = root.known.map(k => ({ entry: k, name: k.name, on: root.present.includes(k.type) }))
                root.present.filter(t => !root.known.some(k => k.type === t))
                    .forEach(t => rows.push({ entry: { type: t }, name: t.split(".").pop(), on: true, other: true }))
                return rows
            }
            delegate: PC3.SwitchDelegate {
                required property var modelData
                Layout.fillWidth: true
                text: modelData.name
                checked: modelData.on
                onToggled: {
                    if (checked) root.add(modelData.entry)
                    else root.remove(modelData.entry.type)
                }
            }
        }
        PC3.ItemDelegate {
            Layout.fillWidth: true
            text: "Add more widgets…"
            icon.name: "list-add"
            onClicked: { root.expanded = false; shell.connectSource("qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.toggleWidgetExplorer") }
        }
    }
}
