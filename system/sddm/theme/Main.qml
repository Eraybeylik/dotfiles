import QtQuick

// Login screen: the same terminal as the Quickshell lock screen (LockView.qml).
// SDDM provides sddm, config, userModel, sessionModel, keyboard and primaryScreen.
Rectangle {
    id: root

    property date now: new Date()
    property real reveal: 0
    // Every monitor has its own window and only one of them gets the keys. The
    // terminal is on that one, so what is typed is always what is seen.
    readonly property bool typingHere: Window.active || (primaryScreen && Qt.application.state !== Qt.ApplicationActive)
    property bool failed: false // the last answer was wrong, until the next key
    property bool checking: false
    property bool leaving: false
    property string message: ""
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property int userIndex: Math.max(0, userModel.lastIndex)
    readonly property string sessionName: sessions.count > sessionIndex ? sessions.itemAt(sessionIndex).name : ""
    readonly property string user: users.count > userIndex ? users.itemAt(userIndex).name : userModel.lastUser
    // The theme "mono" has no color of its own, so the penguin has none either
    readonly property bool mono: Qt.color(config.primary).hsvSaturation === 0
    readonly property color green: mono ? "#9ccc8f" : "#5fe3a1"
    readonly property color amber: "#e5c07b"

    color: config.surface

    component Label: Text {
        color: config.text
        font.family: "GeistMono Nerd Font"
        font.weight: Font.Medium
        textFormat: Text.PlainText
    }
    component Link: Label {
        id: link
        signal clicked
        color: area.containsMouse ? config.primary : config.text
        MouseArea { id: area; anchors { fill: parent; margins: -6 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: link.clicked() }
    }

    function nextSession(): void { sessionIndex = (sessionIndex + 1) % sessions.count; }
    function submit(): void {
        if (checking || leaving)
            return;
        checking = true;
        message = "";
        sddm.login(user, input.text, sessionIndex);
    }

    onTypingHereChanged: if (!typingHere) input.text = ""
    Component.onCompleted: input.forceActiveFocus()
    // The window opened last has the keyboard at first: take it to the main monitor
    Timer { interval: 250; running: true; onTriggered: { if (primaryScreen) root.Window.window.requestActivate(); root.reveal = 1; } }
    Behavior on reveal { NumberAnimation { duration: root.leaving ? 300 : 650; easing.type: Easing.OutCubic } }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Connections {
        target: sddm
        function onLoginSucceeded(): void { root.leaving = true; root.reveal = 0; }
        function onLoginFailed(): void {
            root.checking = false;
            input.text = "";
            root.failed = true;
            peek.stop();
            shaking.restart();
        }
        function onInformationMessage(message: string): void { root.message = message; }
    }

    // Models can only be read through delegates
    Repeater { id: sessions; model: sessionModel; Item { required property string name } }
    Repeater { id: users; model: userModel; Item { required property string name } }

    // A click takes the terminal to this monitor
    TapHandler { onTapped: root.Window.window.requestActivate() }

    // ---- wallpaper ----
    Image { anchors.fill: parent; source: "wallpaper.jpg"; fillMode: Image.PreserveAspectCrop }
    Rectangle { anchors.fill: parent; color: config.surface; opacity: 0.42 * root.reveal }

    // Typing works wherever the pointer is
    TextInput {
        id: input
        focus: true
        opacity: 0
        echoMode: TextInput.Password
        readOnly: root.checking || root.leaving
        onTextEdited: { root.failed = false; root.message = ""; hopping.restart(); peek.restart(); }
        onAccepted: root.submit()
        Keys.onEscapePressed: text = ""
        Keys.onPressed: event => { if (event.key === Qt.Key_F1) root.nextSession(); }
        onActiveFocusChanged: if (!activeFocus) forceActiveFocus()
    }

    // ---- clock ----
    Column {
        anchors { right: parent.right; top: parent.top; rightMargin: 90; topMargin: 70 - 60 * (1 - root.reveal) }
        opacity: root.reveal
        Label { anchors.right: parent.right; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 170; font.weight: Font.Bold }
        Label { anchors.right: parent.right; text: root.now.toLocaleDateString(Qt.locale("en_US"), "dddd, d MMMM"); font.pixelSize: 24; color: config.textDim }
    }

    // ---- terminal, only on the monitor that has the keyboard ----
    Rectangle {
        id: terminal
        property real shake: 0
        visible: root.typingHere
        x: 90 + shake
        y: parent.height - height - 90 + 80 * (1 - root.reveal)
        width: 860
        height: 430
        radius: 18
        opacity: root.reveal
        color: Qt.alpha(config.surface, 0.9)
        border.width: root.failed ? 2 : 1
        border.color: root.failed ? config.error : config.border
        Behavior on border.color { ColorAnimation { duration: 200 } }

        SequentialAnimation {
            id: shaking
            loops: 3
            NumberAnimation { target: terminal; property: "shake"; to: 14; duration: 45 }
            NumberAnimation { target: terminal; property: "shake"; to: -14; duration: 80 }
            NumberAnimation { target: terminal; property: "shake"; to: 0; duration: 45 }
        }

        Row {
            x: 22
            y: 20
            spacing: 9
            Repeater {
                model: [config.error, root.amber, root.green]
                Rectangle { required property color modelData; width: 12; height: 12; radius: 6; color: modelData }
            }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 15; text: root.leaving ? "tty1 - welcome" : "tty1 - login"; font.pixelSize: 15; color: config.outline }

        // Hops with every key and does not look at the password
        Image {
            id: penguin
            property real hop: 0
            property bool blink: false
            readonly property int frame: root.leaving ? 2 : peek.running || root.checking || blink ? 3 : hop > 1 ? 2 : 0
            x: 34
            y: 84 - hop
            width: 216
            height: 216
            source: root.mono ? "penguin-mono.png" : "penguin.png"
            sourceClipRect: Qt.rect(frame * 12, 0, 12, 12)
            smooth: false
            Timer { id: peek; interval: 1500 }
            Timer { interval: penguin.blink ? 140 : 2500 + Math.random() * 3000; running: true; repeat: true; onTriggered: penguin.blink = !penguin.blink }
            SequentialAnimation {
                id: hopping
                NumberAnimation { target: penguin; property: "hop"; to: 12; duration: 70; easing.type: Easing.OutQuad }
                NumberAnimation { target: penguin; property: "hop"; to: 0; duration: 110; easing.type: Easing.InQuad }
            }
        }

        component Fact: Row {
            property string name
            property int line
            // Printed one line after another
            opacity: Math.max(0, Math.min(1, root.reveal * 4 - 1.2 - line * 0.4))
            Label { width: 190; text: parent.name; font.pixelSize: 19; color: config.primary }
        }
        Column {
            x: 296
            y: 84
            spacing: 13
            Fact { name: "host"; line: 0; Label { text: sddm.hostName; font.pixelSize: 19 } }
            Fact {
                name: "user"
                line: 1
                Link { text: root.user; font.pixelSize: 19; onClicked: root.userIndex = (root.userIndex + 1) % Math.max(1, users.count) }
            }
            Fact {
                name: "session"
                line: 2
                Link { text: root.sessionName; font.pixelSize: 19; onClicked: root.nextSession() }
                Label { text: sessions.count > 1 ? "   F1" : ""; font.pixelSize: 19; color: config.outline }
            }
            Fact {
                name: "keyboard"
                line: 3
                Link {
                    text: keyboard.layouts[keyboard.currentLayout]?.longName ?? "default"
                    font.pixelSize: 19
                    onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % Math.max(1, keyboard.layouts.length)
                }
            }
            Fact {
                name: "power"
                line: 4
                spacing: 0
                Link { text: "reboot"; font.pixelSize: 19; onClicked: sddm.reboot() }
                Label { text: "   "; font.pixelSize: 19 }
                Link { text: "shut down"; font.pixelSize: 19; onClicked: sddm.powerOff() }
            }
        }

        Rectangle { x: 28; y: 328; width: parent.width - 56; height: 1; color: config.border }

        Row {
            x: 32
            y: 350
            spacing: 12
            Label { text: root.user + "@" + sddm.hostName; font.pixelSize: 21; color: root.mono ? config.text : root.green }
            Label { text: "password:"; font.pixelSize: 21 }
            Label { text: "*".repeat(Math.min(input.text.length, 30)); font.pixelSize: 21; color: config.primary }
            Rectangle {
                width: 12
                height: 27
                color: config.text
                visible: !root.checking
                SequentialAnimation on opacity {
                    running: true
                    loops: Animation.Infinite
                    PropertyAction { value: 1 }
                    PauseAnimation { duration: 600 }
                    PropertyAction { value: 0 }
                    PauseAnimation { duration: 500 }
                }
            }
        }
        Label {
            x: 32
            y: 388
            width: parent.width - 64
            elide: Text.ElideRight
            text: root.checking ? "checking..." : root.message || (root.failed ? "access denied, try again" : keyboard.capsLock ? "caps lock is on" : "")
            font.pixelSize: 15
            color: root.failed ? config.error : keyboard.capsLock && !root.checking ? root.amber : config.textDim
        }
    }
}
