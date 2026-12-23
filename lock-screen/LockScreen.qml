import QtQuick
import QtQuick.Effects
import org.kde.plasma.private.sessions

// Glass lock screen, matching the login theme. The wallpaper is the one set in Screen Locking.
Item {
    id: root
    // properties and signals kscreenlocker expects
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false

    implicitWidth: 800
    implicitHeight: 600

    readonly property color snow: "#f5f5f7"
    readonly property string face: "Inter"
    readonly property real s: height / 1080
    property date now: new Date()
    property real intro: 0
    property bool reveal: false
    readonly property real slide: -(1 - intro) * 1080
    NumberAnimation { id: glideOut; target: root; property: "intro"; to: 0; duration: 700; easing.type: Easing.InCubic }
    property bool leaving: false
    // unlocking is driven by a plain timer, so it happens even if the animation does not
    Timer { id: quitTimer; interval: 750; onTriggered: Qt.quit() }
    function leave() {
        if (leaving) return
        leaving = true
        glideIn.stop()
        glideOut.start()
        quitTimer.start()
    }
    NumberAnimation { id: glideIn; target: root; property: "intro"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }
    property string pending: ""
    property bool noPrompt: false

    function submit() {
        if (noPrompt) { leave(); return }
        notification = ""
        if (authenticator.pamTimeout) { pending = password.text; return }
        authenticator.respond(password.text)
    }

    Component.onCompleted: { glideIn.start(); authenticator.startAuthenticating() }
    onViewVisibleChanged: if (viewVisible && !leaving) glideIn.restart()

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind !== 0) return
            root.notification = "Unlocking failed"
            password.text = ""
            root.clearPassword()
            shake.restart()
            authenticator.startAuthenticating()
        }
        function onSucceeded() {
            authenticator.stopAuthenticating()
            if (authenticator.hadPrompt) root.leave()
            else root.noPrompt = true
        }
        function onInfoMessageChanged() { root.notification = authenticator.infoMessage }
        function onErrorMessageChanged() { root.notification = authenticator.errorMessage }
        function onPromptForSecretChanged() { password.forceActiveFocus() }
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && root.pending !== "") {
                authenticator.respond(root.pending)
                root.pending = ""
            }
        }
    }
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            root.now = new Date()
            if (!authenticator.unlocked && !root.leaving) authenticator.startAuthenticating()
        }
    }
    SessionManagement {
        id: session
        onAboutToSuspend: password.text = ""
    }

    // blurred copy of the wallpaper that the glass panels sample from
    MultiEffect {
        id: frost
        anchors.fill: parent
        source: wallpaper
        visible: false
        autoPaddingEnabled: false
        blurEnabled: true; blur: 1.0; blurMax: 64
    }
    Rectangle {
        width: parent.width; height: parent.height
        y: root.slide * root.s
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#80000000" }
            GradientStop { position: 0.45; color: "#33000000" }
            GradientStop { position: 1.0; color: "#80000000" }
        }
        Rectangle { width: parent.width; height: 2; anchors.bottom: parent.bottom; color: "#99ffffff"; visible: root.intro < 0.999 }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: if (root.Window.window) root.Window.window.requestActivate()
        onClicked: password.forceActiveFocus()
    }

    component Glass: Item {
        id: glass
        property real radius: 22
        default property alias content: inner.data
        RectangularShadow { anchors.fill: parent; radius: glass.radius; blur: 40; offset.y: 12; color: "#66000000" }
        ShaderEffectSource {
            id: slice
            anchors.fill: parent
            sourceItem: frost
            sourceRect: Qt.rect(glass.x * root.s, glass.y * root.s, glass.width * root.s, glass.height * root.s)
            visible: false
        }
        Rectangle { id: mask; anchors.fill: parent; radius: glass.radius; visible: false; layer.enabled: true }
        MultiEffect { anchors.fill: parent; source: slice; maskEnabled: true; maskSource: mask }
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
    component Pill: Rectangle {
        id: pill
        property string text
        signal clicked()
        width: 132; height: 44; radius: 22
        color: hover.containsMouse || activeFocus ? "#40ffffff" : "#1affffff"
        border.width: 1
        border.color: hover.containsMouse || activeFocus ? "#ffffff" : "#33ffffff"
        activeFocusOnTab: true
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()
        Behavior on color { ColorAnimation { duration: 160 } }
        Label { anchors.centerIn: parent; text: pill.text; font.pixelSize: 14 }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.clicked() }
    }

    Item {
        id: stage
        height: 1080
        width: root.width / root.s
        scale: root.s
        transformOrigin: Item.TopLeft

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 80 + root.slide
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 132; font.weight: Font.ExtraLight }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(root.now, "dddd, d MMMM"); font.pixelSize: 22; font.weight: Font.Light }
        }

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
                NumberAnimation { target: card; property: "nudge"; to: 0; duration: 70 }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 32; width: 104; height: 104; radius: 52
                color: "#26ffffff"
                border.width: 2; border.color: "#ffffff"
                Label { anchors.centerIn: parent; visible: pic.status !== Image.Ready; text: kscreenlocker_userName.charAt(0).toUpperCase(); font.pixelSize: 44; font.weight: Font.Light }
                Image { id: pic; anchors.fill: parent; anchors.margins: 4; visible: false; fillMode: Image.PreserveAspectCrop
                        source: kscreenlocker_userImage !== "" ? "file://" + kscreenlocker_userImage : "" }
                Rectangle { id: round; anchors.fill: pic; radius: width / 2; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: pic; source: pic; maskEnabled: true; maskSource: round; visible: pic.status === Image.Ready }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 152
                text: kscreenlocker_userName
                font.pixelSize: 24; font.weight: Font.Medium
            }
            Rectangle {
                x: 40; y: 208
                width: 320; height: 50; radius: 25
                color: "#59000000"
                border.width: 1
                border.color: password.activeFocus ? "#ffffff" : "#44ffffff"
                TextInput {
                    id: password
                    anchors { fill: parent; leftMargin: 20; rightMargin: 96 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: root.reveal ? TextInput.Normal : TextInput.Password
                    onTextChanged: if (text === "") root.reveal = false
                    color: root.snow; font.family: root.face; font.pixelSize: 17
                    clip: true
                    focus: true
                    onAccepted: root.submit()
                    Keys.onEscapePressed: text = ""
                    Text { anchors.verticalCenter: parent.verticalCenter; visible: password.text === ""; text: root.noPrompt ? "Press Enter to unlock" : "Password"; color: "#99ffffff"; font: password.font }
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
                        source: root.reveal ? "eye-off.svg" : "eye.svg"
                    }
                    MouseArea { id: peek; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: eye.toggle() }
                }
                Rectangle {
                    anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                    width: 42; height: 42; radius: 21
                    color: go.containsMouse ? "#40ffffff" : "#1affffff"
                    border.width: 1; border.color: go.containsMouse ? "#ffffff" : "#33ffffff"
                    Label { anchors.centerIn: parent; text: "→"; font.pixelSize: 20 }
                    MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.submit() }
                }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 274
                width: parent.width - 40
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: 14
                color: "#ffb4a8"
                text: root.notification
            }
            Rectangle { x: 40; y: 324; width: 320; height: 1; color: "#33ffffff" }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 356
                spacing: 20
                Pill { text: "Sleep"; visible: session.canSuspend; onClicked: session.suspend() }
                Pill { text: "Switch User"; visible: session.canSwitchUser; onClicked: session.switchUser() }
            }
        }

        Glass {
            width: tagline.width + 40; height: 52; radius: 18
            x: 28; y: stage.height - height - 28 + root.slide
            Label { id: tagline; anchors.centerIn: parent; text: "Quiet mind, clean system."; font.weight: Font.Light }
        }
        Glass {
            width: badge.width + 40; height: 40; radius: 20
            x: stage.width - width - 28; y: stage.height - height - 28 + root.slide
            Label { id: badge; anchors.centerIn: parent; text: "Arch Linux"; font.pixelSize: 14 }
        }
    }
}
