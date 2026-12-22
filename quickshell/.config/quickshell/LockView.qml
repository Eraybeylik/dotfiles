import QtQuick
import Quickshell

// What one monitor shows while locked: the wallpaper, the clock and a terminal
// that asks for the password. `session` is the ShellRoot of lock.qml.
Item {
    id: view

    required property var session
    required property date now
    property real reveal: 0
    readonly property color green: "#5fe3a1"

    Component.onCompleted: { reveal = 1; input.forceActiveFocus(); }
    Connections {
        target: view.session
        function onLeavingChanged(): void { view.reveal = 0; }
        function onPasswordChanged(): void { input.text = view.session.password; }
        function onTyped(): void { hopping.restart(); peek.restart(); }
        function onRejected(): void { peek.stop(); shaking.restart(); }
    }
    Behavior on reveal {
        NumberAnimation {
            duration: view.session.leaving ? 300 : 650
            easing.type: Easing.BezierSpline
            easing.bezierCurve: view.session.leaving ? Theme.curveClose : Theme.curveOpen
        }
    }

    // ---- wallpaper: the small preview at once, the real one over it when it is ready ----
    Image {
        anchors.fill: parent
        source: view.session.picture ? "file://" + Quickshell.env("HOME") + "/.cache/wallpreview/" + encodeURIComponent(view.session.picture.split("/").pop()) + ".jpg" : ""
        fillMode: Image.PreserveAspectCrop
    }
    Image {
        anchors.fill: parent
        source: view.session.picture ? "file://" + view.session.picture.split("/").map(encodeURIComponent).join("/") : ""
        sourceSize.width: view.width
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }
    Rectangle { anchors.fill: parent; color: Theme.surface; opacity: 0.42 * Math.min(1, view.reveal) }

    // Typing works wherever the pointer is
    TextInput {
        id: input
        focus: true
        opacity: 0
        echoMode: TextInput.Password
        readOnly: view.session.checking || view.session.leaving
        onTextEdited: view.session.type(text)
        onAccepted: view.session.submit()
        Keys.onEscapePressed: view.session.type("")
        onActiveFocusChanged: if (!activeFocus) forceActiveFocus()
    }

    // ---- clock ----
    Column {
        anchors { right: parent.right; top: parent.top; rightMargin: 90; topMargin: 70 - 60 * (1 - view.reveal) }
        opacity: view.reveal
        Label { anchors.right: parent.right; text: Qt.formatTime(view.now, "HH:mm"); font.pixelSize: 170; font.weight: Font.Bold }
        Label { anchors.right: parent.right; text: view.now.toLocaleDateString(Qt.locale("en_US"), "dddd, d MMMM"); font.pixelSize: 24; color: Theme.textDim }
    }

    // ---- terminal ----
    Rectangle {
        id: terminal
        property real shake: 0
        x: 90 + shake
        y: parent.height - height - 90 + 80 * (1 - view.reveal)
        width: 860
        height: 430
        radius: 18
        opacity: Math.min(1, view.reveal)
        color: Qt.alpha(Theme.surface, 0.9)
        border.width: view.session.failed ? 2 : 1
        border.color: view.session.failed ? Theme.error : Theme.border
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
                model: [Theme.error, Theme.warning, view.green]
                Rectangle { required property color modelData; width: 12; height: 12; radius: 6; color: modelData }
            }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 15; text: view.session.leaving ? "tty1 - welcome back" : "tty1 - locked"; font.pixelSize: 15; color: Theme.outline }

        // Hops with every key and does not look at the password
        PixelArt {
            id: penguin
            property real hop: 0
            property bool blink: false
            x: 34
            y: 84 - hop
            source: Qt.resolvedUrl("sprites/penguin.png")
            cell: Qt.size(12, 12)
            factor: 18
            frame: view.session.leaving ? 2 : peek.running || view.session.checking || blink ? 3 : hop > 1 ? 2 : 0
            Timer { id: peek; interval: 1500 }
            Timer { interval: penguin.blink ? 140 : 2500 + Math.random() * 3000; running: true; repeat: true; onTriggered: penguin.blink = !penguin.blink }
            SequentialAnimation {
                id: hopping
                NumberAnimation { target: penguin; property: "hop"; to: 12; duration: 70; easing.type: Easing.OutQuad }
                NumberAnimation { target: penguin; property: "hop"; to: 0; duration: 110; easing.type: Easing.InQuad }
            }
        }

        Column {
            x: 296
            y: 84
            spacing: 13
            Repeater {
                model: view.session.facts
                Row {
                    id: fact
                    required property var modelData
                    required property int index
                    // Printed one line after another
                    opacity: Math.max(0, Math.min(1, view.reveal * 4 - 1.2 - index * 0.4))
                    Label { width: 190; text: fact.modelData.name; font.pixelSize: 19; color: Theme.primary }
                    Label { text: fact.modelData.value; font.pixelSize: 19 }
                }
            }
        }

        Rectangle { x: 28; y: 328; width: parent.width - 56; height: 1; color: Theme.border }

        Row {
            id: prompt
            x: 32
            y: 350
            spacing: 12
            Label { text: view.session.user + "@" + view.session.host; font.pixelSize: 21; color: view.green }
            Label { text: "password:"; font.pixelSize: 21 }
            Label { text: "*".repeat(Math.min(view.session.password.length, 30)); font.pixelSize: 21; color: Theme.primary }
            Rectangle {
                width: 12
                height: 27
                color: Theme.text
                visible: !view.session.checking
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
            textFormat: Text.PlainText
            text: view.session.checking ? "checking..." : view.session.message || (view.session.failed ? "access denied, try again" : view.session.caps ? "caps lock is on" : "")
            font.pixelSize: 15
            color: view.session.failed ? Theme.error : view.session.caps && !view.session.checking ? Theme.warning : Theme.textDim
        }
    }
}
