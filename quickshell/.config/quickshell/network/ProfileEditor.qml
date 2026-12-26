import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

// Settings of one saved connection. Anything beyond these opens nm-connection-editor.
ColumnLayout {
    id: root

    required property var page // SavedPage
    required property var profile
    property bool fixed: false
    property bool dirty: false

    function touch(): void {
        dirty = true;
        page.notice = "";
    }
    function save(): void {
        if (!dirty)
            return;
        const ip = address.text.trim(), dnsList = dns.text.trim().split(/[\s,]+/).join(",");
        if (fixed && !/^\d+(\.\d+){3}\/\d+$/.test(ip)) {
            page.notice = "The address needs its prefix, like 192.168.1.50/24";
            return;
        }
        page.change(profile.uuid, ["modify", "uuid", profile.uuid,
            "ipv4.method", fixed ? "manual" : "auto", "ipv4.addresses", fixed ? ip : "", "ipv4.gateway", fixed ? gateway.text.trim() : "",
            "ipv4.dns", dnsList, "ipv4.ignore-auto-dns", dnsList ? "yes" : "no"], () => {
            dirty = false;
            if (profile.active) // new addresses only count after connecting again
                page.change(profile.uuid, ["up", "uuid", profile.uuid], null);
        });
    }

    spacing: 8
    Component.onCompleted: Nets.nmcli(["-g", "ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns", "connection", "show", "uuid", profile.uuid], (ok, text) => {
        if (!ok || !root)
            return;
        const values = text.split("\n");
        fixed = values[0] === "manual";
        address.text = values[1] ?? "";
        gateway.text = values[2] ?? "";
        dns.text = values[3] ?? "";
        if (!profile.vpn)
            (fixed ? address : dns).grab();
    })

    RowLayout {
        spacing: 8
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: root.profile.active ? "Disconnect" : "Connect"; onClicked: root.page.connect(root.profile) }
        TextButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            text: (root.profile.auto ? "󰄬 " : "") + "Automatic"
            onClicked: root.page.change(root.profile.uuid, ["modify", "uuid", root.profile.uuid, "connection.autoconnect", root.profile.auto ? "no" : "yes"], null)
        }
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: root.page.forgetting === root.profile.uuid ? "Really?" : "Forget"; onClicked: root.page.forget(root.profile) }
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "More..."; onClicked: { Quickshell.execDetached(["nm-connection-editor", "--edit=" + root.profile.uuid]); Nets.open = false; } }
    }
    RowLayout {
        visible: !root.profile.vpn
        spacing: 8
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "Address from the router"; selected: !root.fixed; onClicked: { root.fixed = false; root.touch(); } }
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "Fixed address"; selected: root.fixed; onClicked: { root.fixed = true; root.touch(); address.grab(); } }
    }
    Field { id: address; visible: root.fixed && !root.profile.vpn; Layout.fillWidth: true; label: "Address"; hint: "192.168.1.50/24"; chained: true; onEdited: root.touch(); onSubmitted: root.save() }
    Field { id: gateway; visible: root.fixed && !root.profile.vpn; Layout.fillWidth: true; label: "Gateway"; hint: "192.168.1.1"; chained: true; onEdited: root.touch(); onSubmitted: root.save() }
    RowLayout {
        visible: !root.profile.vpn
        spacing: 8
        Field { id: dns; Layout.fillWidth: true; label: "DNS"; hint: "from the router"; chained: true; onEdited: root.touch(); onSubmitted: root.save() }
        TextButton { visible: root.dirty; text: "Save"; selected: true; implicitHeight: 38; onClicked: root.save() }
    }
}
