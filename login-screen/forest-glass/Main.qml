import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel

// Forest Glass: a minimal frosted-glass SDDM theme.
Item {
    id: root
    width: 1920
    height: 1080

    readonly property color emerald: "#ffffff"
    readonly property color forest: "#101012"
    readonly property color snow: "#f5f5f7"
    readonly property string face: "Inter"
    // In preview mode nothing can log in, so any password demonstrates the shake.
    readonly property bool preview: Qt.application.arguments.indexOf("--test-mode") >= 0

    property var users: []
    property string userName: userModel.lastUser
    property bool typingName: false
    property int session: Math.max(0, sessionModel.lastIndex)
    property string menu: ""
    property string message: ""
    property date now: new Date()
    property real intro: 0
    property bool reveal: false
    readonly property real slide: -(1 - intro) * 1080
    NumberAnimation { id: glideOut; target: root; property: "intro"; to: 0; duration: 700; easing.type: Easing.InCubic }
    NumberAnimation { id: glideIn; target: root; property: "intro"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }
    property string battery: ""
    property bool charging: false
    property bool online: false

    property bool photoChosen: false
    function pickPhoto() {
        if (photoChosen || photos.status !== FolderListModel.Ready || photos.count === 0) return
        photoChosen = true
        photo.source = photos.get(Math.floor(Math.random() * photos.count), "fileUrl")
    }
    Component.onCompleted: glideIn.start()
    function currentUser() {
        for (let i = 0; i < users.length; i++)
            if (users[i].name === userName) return users[i]
        return null
    }
    function displayName() {
        const u = currentUser()
        return u && u.realName ? u.realName : userName
    }
    // needs QML_XHR_ALLOW_FILE_READ=1; indicators stay hidden without it
    function readFile(path) {
        try {
            const x = new XMLHttpRequest()
            x.open("GET", "file://" + path, false)
            x.send()
            return x.responseText.trim()
        } catch (e) { return "" }
    }
    function refreshStatus() {
        battery = readFile("/sys/class/power_supply/BAT1/capacity") || readFile("/sys/class/power_supply/BAT0/capacity")
        charging = readFile("/sys/class/power_supply/ACAD/online") === "1"
        const m = readFile("/proc/net/wireless").match(/^\s*(\w+):/m)
        online = m !== null && readFile("/sys/class/net/" + m[1] + "/operstate") === "up"
    }
    function submit() {
        menu = ""
        message = ""
        if (busy) return
        busy = true
        glideIn.stop()
        glideOut.start()
        signIn.start()
    }
    property bool busy: false
    // sign in only after the sheet has gone, so the desktop cannot cut the glide off
    Timer {
        id: signIn
        interval: 720
        onTriggered: {
            if (root.preview) { root.fail(); return }
            sddm.login(root.userName, password.text, root.session)
            comeBack.start()
        }
    }
    // never leave the screen empty if no answer arrives
    Timer { id: comeBack; interval: 8000; onTriggered: { root.busy = false; glideIn.restart() } }
    function fail() {
        comeBack.stop()
        busy = false
        glideOut.stop()
        glideIn.restart()
        message = "Incorrect password"
        password.text = ""
        shake.restart()
        password.forceActiveFocus()
    }

    Connections {
        target: sddm
        function onLoginFailed() { root.fail() }
        function onLoginSucceeded() { comeBack.stop() }
    }
    Instantiator {
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
            required property string icon
        }
        onObjectAdded: (i, o) => { root.users = root.users.concat([o]); if (!root.userName) root.userName = o.name }
    }
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.now = new Date()
            if (root.now.getSeconds() % 10 === 0 || root.battery === "") root.refreshStatus()
        }
    }

    FolderListModel {
        id: photos
        folder: Qt.resolvedUrl("backgrounds")
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
        onCountChanged: root.pickPhoto()
        onStatusChanged: root.pickPhoto()
    }

    // Everything is laid out for a 1080px-high screen and scaled to fit.
    Item {
        id: stage
        height: 1080
        width: root.width * 1080 / root.height
        scale: root.height / 1080
        transformOrigin: Item.TopLeft

        // Heavily blurred copy that the glass surfaces sample from.
        Item {
            id: frost
            anchors.fill: parent
            layer.enabled: true
            MultiEffect {
                anchors.fill: parent
                source: photo
                autoPaddingEnabled: false
                blurEnabled: true; blur: 1.0; blurMax: 64
            }
        }
        // Visible background: slight blur, soft dark green overlay.
        Rectangle { anchors.fill: parent; color: root.forest }
        Image {
            id: photo
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 2560
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: photo
            autoPaddingEnabled: false
            blurEnabled: false
        }
        Rectangle {
            width: parent.width; height: parent.height
            y: root.slide
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#80000000" }
                GradientStop { position: 0.45; color: "#33000000" }
                GradientStop { position: 1.0; color: "#80000000" }
            }
            Rectangle { width: parent.width; height: 2; anchors.bottom: parent.bottom; color: "#99ffffff"; visible: root.intro < 0.999 }
        }
        MouseArea { anchors.fill: parent; onClicked: { root.menu = ""; password.forceActiveFocus() } }

        // A frosted panel. Must be a direct child of stage so it samples the right pixels.
        component Glass: Item {
            id: glass
            property real radius: 22
            default property alias content: inner.data
            RectangularShadow {
                anchors.fill: parent
                radius: glass.radius; blur: 40; offset.y: 12; color: "#66000000"
            }
            ShaderEffectSource {
                id: slice
                anchors.fill: parent
                sourceItem: frost
                sourceRect: Qt.rect(glass.x, glass.y, glass.width, glass.height)
                visible: false
            }
            Rectangle { id: mask; anchors.fill: parent; radius: glass.radius; visible: false; layer.enabled: true }
            MultiEffect {
                anchors.fill: parent
                source: slice
                maskEnabled: true; maskSource: mask
            }
            Rectangle {
                anchors.fill: parent
                radius: glass.radius
                color: "#59101014"
                border.width: 1
                border.color: "#40ffffff"
            }
            Item { id: inner; anchors.fill: parent }
        }

        component Label: Text {
            color: root.snow
            font.family: root.face
            font.pixelSize: 16
            style: Text.Raised
            styleColor: "#66000000"
        }

        component RoundButton: Rectangle {
            id: btn
            property string icon
            property string tip
            property bool active: false
            signal clicked()
            width: 46; height: 46; radius: 23
            color: hover.containsMouse || active ? "#40ffffff" : "#1affffff"
            border.width: 1
            border.color: hover.containsMouse || active || activeFocus ? root.emerald : "#33ffffff"
            activeFocusOnTab: true
            Keys.onReturnPressed: clicked()
            Keys.onSpacePressed: clicked()
            Accessible.role: Accessible.Button
            Accessible.name: tip
            Behavior on color { ColorAnimation { duration: 160 } }
            RectangularShadow {
                anchors.fill: parent; z: -1
                radius: parent.radius; blur: 18; spread: 1; color: root.emerald
                opacity: hover.containsMouse ? 0.55 : 0
                Behavior on opacity { NumberAnimation { duration: 180 } }
            }
            Image { anchors.centerIn: parent; source: btn.icon; width: 22; height: 22; sourceSize: Qt.size(44, 44) }
            MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
        }


        // Status, top right
        Glass {
            width: status.width + 32; height: 40; radius: 20
            x: stage.width - width - 28; y: 28 + root.slide
            Row {
                id: status
                anchors.centerIn: parent
                spacing: 16
                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    source: "icons/wifi.svg"; width: 20; height: 20; sourceSize: Qt.size(40, 40)
                    opacity: root.online ? 1 : 0.35
                }
                Row {
                    visible: root.battery !== ""
                    spacing: 6
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24; height: 12; radius: 3; color: "transparent"; border.color: root.snow
                        Rectangle {
                            x: 2; y: 2; height: 8; radius: 1
                            width: 20 * Math.min(100, Number(root.battery)) / 100
                            color: root.charging ? root.emerald : root.snow
                        }
                    }
                    Label { text: root.battery + "%"; font.pixelSize: 14 }
                }
                Label { text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 14; font.weight: Font.Medium }
            }
        }

        // Clock, top centre
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 80 + root.slide
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.now, "HH:mm")
                font.pixelSize: 132; font.weight: Font.ExtraLight
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.now, "dddd, d MMMM")
                font.pixelSize: 22; font.weight: Font.Light
            }
        }

        // Login card
        Glass {
            id: card
            width: 400; height: 440; radius: 28
            property real nudge: 0
            x: (stage.width - width) / 2 + nudge
            y: 360 + root.slide
            SequentialAnimation {
                id: shake
                NumberAnimation { target: card; property: "nudge"; to: -14; duration: 55 }
                NumberAnimation { target: card; property: "nudge"; to: 12; duration: 75 }
                NumberAnimation { target: card; property: "nudge"; to: -8; duration: 75 }
                NumberAnimation { target: card; property: "nudge"; to: 5; duration: 70 }
                NumberAnimation { target: card; property: "nudge"; to: 0; duration: 60 }
            }

            // Avatar: the account picture if one is set, otherwise the initial.
            Rectangle {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                y: 32
                width: 104; height: 104; radius: 52
                color: "#26ffffff"
                border.width: 2; border.color: root.emerald
                readonly property string picture: {
                    const u = root.users.length ? root.currentUser() : null
                    return u && u.icon && u.icon.indexOf("sddm/faces/.face") < 0 ? u.icon : ""
                }
                Label {
                    anchors.centerIn: parent
                    visible: pic.status !== Image.Ready
                    text: root.displayName().charAt(0).toUpperCase()
                    font.pixelSize: 44; font.weight: Font.Light
                }
                Image { id: pic; source: avatar.picture; visible: false; anchors.fill: parent; anchors.margins: 4; fillMode: Image.PreserveAspectCrop }
                Rectangle { id: round; anchors.fill: pic; radius: width / 2; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: pic; source: pic; maskEnabled: true; maskSource: round; visible: pic.status === Image.Ready }
            }

            Label {
                visible: !root.typingName
                anchors.horizontalCenter: parent.horizontalCenter
                y: 152
                width: parent.width - 48
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.displayName()
                font.pixelSize: 24; font.weight: Font.Medium
            }
            TextInput {
                id: nameField
                visible: root.typingName
                anchors.horizontalCenter: parent.horizontalCenter
                y: 152; width: 320
                horizontalAlignment: TextInput.AlignHCenter
                color: root.snow; font.family: root.face; font.pixelSize: 24
                onTextEdited: root.userName = text
                onAccepted: password.forceActiveFocus()
                KeyNavigation.tab: password
                Text { anchors.centerIn: parent; visible: nameField.text === ""; text: "Username"; color: "#88ffffff"; font: nameField.font }
            }

            Rectangle {
                x: 40; y: 208
                width: 320; height: 50; radius: 25
                color: "#59000000"
                border.width: 1
                border.color: password.activeFocus ? root.emerald : "#44ffffff"
                TextInput {
                    id: password
                    anchors { fill: parent; leftMargin: 20; rightMargin: 96 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: root.reveal ? TextInput.Normal : TextInput.Password
                    onTextChanged: if (text === "") root.reveal = false
                    color: root.snow; font.family: root.face; font.pixelSize: 17
                    selectionColor: root.emerald
                    clip: true
                    focus: true
                    onAccepted: root.submit()
                    Text { anchors.verticalCenter: parent.verticalCenter; visible: password.text === ""; text: "Password"; color: "#99ffffff"; font: password.font }
                }
                // show or hide the typed password
                Rectangle {
                    id: eye
                    anchors { right: parent.right; rightMargin: 50; verticalCenter: parent.verticalCenter }
                    width: 40; height: 40; radius: 20
                    color: peek.containsMouse || activeFocus ? "#40ffffff" : "transparent"
                    activeFocusOnTab: true
                    function toggle() { root.reveal = !root.reveal; password.forceActiveFocus() }
                    Keys.onReturnPressed: toggle()
                    Keys.onSpacePressed: toggle()
                    Accessible.role: Accessible.Button
                    Accessible.name: root.reveal ? "Hide password" : "Show password"
                    Image {
                        anchors.centerIn: parent
                        width: 22; height: 22; sourceSize: Qt.size(44, 44)
                        source: "data:image/svg+xml;utf8," + encodeURIComponent(
                            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#f5f5f7" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
                            + '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>'
                            + (root.reveal ? '<path d="M4 4l16 16"/>' : '') + '</svg>')
                    }
                    MouseArea { id: peek; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: eye.toggle() }
                }
                RoundButton {
                    anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                    width: 42; height: 42; radius: 21
                    icon: "icons/arrow.svg"; tip: "Log in"
                    onClicked: root.submit()
                }
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 272
                font.pixelSize: 14
                color: root.message ? "#ffb4a8" : "#fde68a"
                text: root.message || (keyboard.capsLock ? "Caps Lock is on" : "")
            }

            Rectangle { x: 40; y: 312; width: 320; height: 1; color: "#33ffffff" }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 348
                spacing: 28
                RoundButton { icon: "icons/settings.svg"; tip: "Settings"; active: root.menu === "settings"; onClicked: root.menu = active ? "" : "settings" }
                RoundButton { icon: "icons/user.svg"; tip: "Switch user"; active: root.menu === "users"; onClicked: root.menu = active ? "" : "users" }
                RoundButton { icon: "icons/power.svg"; tip: "Power"; active: root.menu === "power"; onClicked: root.menu = active ? "" : "power" }
            }
        }

        // Menu opened by the three round buttons
        Glass {
            id: popup
            visible: root.menu !== ""
            width: 260; radius: 18
            height: list.height + 16
            x: (stage.width - width) / 2
            property real lift: 0
            y: 696 - height + lift + root.slide
            NumberAnimation { id: rise; target: popup; property: "lift"; from: -24; to: 0; duration: 220; easing.type: Easing.OutCubic }
            onVisibleChanged: if (visible) rise.restart()
            MouseArea { anchors.fill: parent }
            Column {
                id: list
                x: 8; y: 8; width: parent.width - 16
                Repeater {
                    model: {
                        const items = []
                        if (root.menu === "power") {
                            if (sddm.canSuspend) items.push({ label: "Sleep", run: () => sddm.suspend() })
                            if (sddm.canReboot) items.push({ label: "Restart", run: () => sddm.reboot() })
                            if (sddm.canPowerOff) items.push({ label: "Shut Down", run: () => sddm.powerOff() })
                        } else if (root.menu === "users") {
                            root.users.forEach(u => items.push({
                                label: u.realName || u.name, on: !root.typingName && u.name === root.userName,
                                run: () => { root.typingName = false; root.userName = u.name }
                            }))
                            items.push({ label: "Other user…", on: root.typingName,
                                run: () => { root.typingName = true; root.userName = ""; nameField.text = "" } })
                        } else if (root.menu === "settings") {
                            for (let i = 0; i < sessions.count; i++) {
                                const s = sessions.objectAt(i)
                                items.push({ label: s.name, on: i === root.session, run: () => root.session = i })
                            }
                        }
                        return items
                    }
                    delegate: Rectangle {
                        id: entry
                        required property var modelData
                        width: list.width; height: 40; radius: 12
                        color: area.containsMouse || activeFocus ? "#40ffffff" : "transparent"
                        activeFocusOnTab: true
                        function choose() {
                            const run = modelData.run
                            root.menu = ""
                            run()
                            if (root.typingName) nameField.forceActiveFocus(); else password.forceActiveFocus()
                        }
                        Keys.onReturnPressed: choose()
                        Label { x: 14; anchors.verticalCenter: parent.verticalCenter; text: entry.modelData.label }
                        Rectangle { visible: entry.modelData.on === true; width: 8; height: 8; radius: 4; color: root.emerald; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } }
                        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: entry.choose() }
                    }
                }
            }
        }
        Instantiator {
            id: sessions
            model: sessionModel
            delegate: QtObject { required property string name }
        }
        Shortcut { sequence: "Escape"; onActivated: { root.menu = ""; password.forceActiveFocus() } }

        // Tagline, bottom left
        Glass {
            width: tagline.width + 40; height: 52; radius: 18
            x: 28; y: stage.height - height - 28 + root.slide
            Label { id: tagline; anchors.centerIn: parent; text: config.tagline || ""; font.weight: Font.Light }
        }

        // System badge, bottom right
        Glass {
            width: badge.width + 32; height: 40; radius: 20
            x: stage.width - width - 28; y: stage.height - height - 28 + root.slide
            Row {
                id: badge
                anchors.centerIn: parent
                spacing: 8
                Rectangle { width: 8; height: 8; radius: 4; color: root.emerald; anchors.verticalCenter: parent.verticalCenter }
                Label { text: config.systemName || "Linux"; font.pixelSize: 14 }
            }
        }
    }
}
