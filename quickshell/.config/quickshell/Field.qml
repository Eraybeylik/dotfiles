import QtQuick

// Text field with its name in front. `secret` hides the text behind an eye button.
Rectangle {
    id: root

    property alias label: name.text
    property alias text: input.text
    property string hint: ""
    property bool secret: false
    property bool shown: false
    property bool chained: false // Tab goes to the next field instead of the next page
    signal edited
    signal submitted

    function grab(): void { input.forceActiveFocus(); }

    implicitWidth: 200
    implicitHeight: 38
    radius: 10
    color: Theme.card
    border.width: 1
    border.color: input.activeFocus ? Theme.primary : Theme.border
    Behavior on border.color { ColorFade {} }

    MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: root.grab() }
    Label { id: name; x: 12; anchors.verticalCenter: parent.verticalCenter; width: text ? 76 : 0; font.pixelSize: 12; color: Theme.outline }
    TextInput {
        id: input
        anchors { left: name.right; right: eye.visible ? eye.left : parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        clip: true
        activeFocusOnTab: root.chained
        color: Theme.text
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimary
        font.family: Theme.font
        font.pixelSize: 13
        echoMode: root.secret && !root.shown ? TextInput.Password : TextInput.Normal
        onTextEdited: root.edited()
        // With Ctrl it belongs to the page
        Keys.onReturnPressed: event => event.modifiers & Qt.ControlModifier ? event.accepted = false : root.submitted()
        Keys.onEnterPressed: event => event.modifiers & Qt.ControlModifier ? event.accepted = false : root.submitted()
        Label { visible: !parent.text; text: root.hint; color: Theme.outline }
    }
    IconButton {
        id: eye
        visible: root.secret
        anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
        implicitWidth: 30
        implicitHeight: 30
        icon: root.shown ? "󰈈" : "󰈉"
        onClicked: root.shown = !root.shown
    }
}
