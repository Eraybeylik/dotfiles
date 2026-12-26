import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Networking
import qs
import qs.popouts

// Wi-Fi radio, addresses and the name of this computer.
FocusScope {
    id: root

    property string notice: ""
    readonly property string hint: "Enter save the name   Tab next page   Esc close"
    readonly property string current: file.text().trim()

    function back(): bool { return false; }
    function rename(): void {
        const name = field.text.trim();
        if (name === current)
            return;
        if (!/^(?=.{1,63}$)[a-z0-9]([a-z0-9-]*[a-z0-9])?$/i.test(name)) {
            notice = "Only letters, digits and - are allowed";
            return;
        }
        Nets.open = false; // the password dialog would open below this window
        Nets.run(["hostnamectl", "set-hostname", name], (ok, text) => Toasts.show("hostname", ok ? "󰌢" : "󰀦", ok ? "Computer renamed" : "Name not changed", ok ? name : text.split("\n")[0]));
    }

    implicitHeight: column.implicitHeight + 8
    FileView { id: file; path: "/etc/hostname"; blockLoading: true }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 10
        QuickTile {
            icon: active ? "󰖩" : "󰖪"
            label: "Wi-Fi"
            detail: active ? "on" : "off"
            active: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: addresses.implicitHeight + 24
            radius: 12
            color: Theme.card
            ColumnLayout {
                id: addresses
                x: 14
                y: 12
                width: parent.width - 28
                spacing: 8
                Repeater {
                    model: Sys.interfaces.filter(i => i.name !== "lo")
                    InfoRow { required property var modelData; label: modelData.name; value: modelData.ip }
                }
                Label { visible: !Sys.interfaces.some(i => i.name !== "lo"); text: "No addresses"; color: Theme.outline }
            }
        }
        RowLayout {
            spacing: 8
            Field { id: field; Layout.fillWidth: true; label: "Name"; text: root.current; onEdited: root.notice = ""; onSubmitted: root.rename(); Component.onCompleted: grab() }
            TextButton { visible: field.text.trim() !== root.current; text: "Save"; selected: true; implicitHeight: 38; onClicked: root.rename() }
        }
    }
}
