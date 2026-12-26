import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

// Saved connections of every kind: connect, edit, forget.
FocusScope {
    id: root

    property string opened: "" // uuid of the connection being edited
    property string busy: "" // uuid
    property string forgetting: "" // uuid, asks once more
    property string notice: ""
    readonly property string hint: opened ? "Enter save   Esc back   Ctrl+Enter connect" : "Enter edit   Ctrl+Enter connect   Ctrl+Del forget   Esc close"

    function back(): bool {
        if (!opened && !forgetting)
            return false;
        opened = forgetting = notice = "";
        list.forceActiveFocus();
        return true;
    }
    function toggle(p: var): void {
        const fold = p.uuid === opened;
        back();
        notice = "";
        if (!fold)
            opened = p.uuid;
    }
    // Runs nmcli for one connection and tells what went wrong
    function change(uuid: string, args: var, then: var): void {
        busy = uuid;
        notice = "";
        Nets.nmcli(["connection", ...args], (ok, text) => {
            busy = "";
            notice = ok ? "" : text.split("\n")[0];
            Nets.load();
            if (ok)
                then?.();
        });
    }
    function connect(p: var): void { change(p.uuid, [p.active ? "down" : "up", "uuid", p.uuid], null); }
    function forget(p: var): void {
        if (forgetting !== p.uuid) {
            forgetting = p.uuid;
            notice = `Once more to forget ${p.name}`;
            return;
        }
        back();
        change(p.uuid, ["delete", "uuid", p.uuid], null);
    }

    implicitHeight: list.implicitHeight + 42

    NetList {
        id: list
        width: parent.width
        height: parent.height - 42
        empty: "No saved connections"
        rows: Nets.profiles
        key: "uuid"
        onMarkedChanged: if (root.forgetting) root.forgetting = root.notice = ""
        Keys.onPressed: event => {
            const p = currentItem?.modelData;
            const ctrl = event.modifiers & Qt.ControlModifier;
            if (!p)
                return;
            event.accepted = true;
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                ctrl ? root.connect(p) : root.toggle(p);
            else if (event.key === Qt.Key_Delete && ctrl)
                root.forget(p);
            else
                event.accepted = false;
        }

        delegate: NetRow {
            id: row
            required property var modelData
            required property int index
            width: list.width
            icon: modelData.glyph
            name: modelData.name
            detail: modelData.kind + (modelData.auto ? "   automatic" : "") + (modelData.used ? "   " + Qt.formatDate(new Date(modelData.used * 1000), "d MMM yyyy") : "   never used")
            status: root.busy === modelData.uuid ? "working..." : modelData.active ? "connected" : ""
            active: modelData.active
            selected: ListView.isCurrentItem
            open: root.opened === modelData.uuid
            onHovered: at => { if (!root.opened) list.hover(index, at); }
            onChosen: { list.mark(index); root.toggle(modelData); }
            drawer: ProfileEditor { page: root; profile: row.modelData }
        }
    }
    TextButton {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        text: "New connection"
        onClicked: { Quickshell.execDetached(["nm-connection-editor", "--create"]); Nets.open = false; }
    }
}
