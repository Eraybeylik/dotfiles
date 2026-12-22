import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

// One notification. Click runs its default action, a sideways drag dismisses it.
Item {
    id: root

    required property var entry
    property bool showApp: true
    property bool solid: false // popup: own glass background
    property date now: new Date()
    property bool expanded: false

    // Kept while the card animates out after the notification is gone
    readonly property Notification n: entry?.notification ?? null
    readonly property bool critical: n?.urgency === NotificationUrgency.Critical
    readonly property string picture: {
        if (!n)
            return "";
        if (n.image)
            return n.image;
        const icon = n.appIcon || n.desktopEntry;
        return /^(\/|file:|image:)/.test(icon) ? icon : icon ? Quickshell.iconPath(icon, true) : "";
    }

    function ago(): string {
        const m = Math.floor((now - (entry?.time ?? now)) / 60000);
        return m < 1 ? "now" : m < 60 ? m + " min" : m < 1440 ? Math.floor(m / 60) + " h" : Math.floor(m / 1440) + " d";
    }

    implicitHeight: card.height

    Rectangle {
        id: card
        width: parent.width
        height: column.implicitHeight + 24
        radius: Theme.radius
        color: root.solid ? Theme.glass : hover.hovered ? Theme.hover : Theme.card
        border.width: root.solid || root.critical ? 1 : 0
        border.color: root.critical ? Theme.error : Theme.border
        opacity: 1 - Math.min(0.8, Math.abs(x) / width)
        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on x { enabled: !drag.active; NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveOpen } }

        HoverHandler {
            id: hover
            onHoveredChanged: if (root.entry) root.entry.hovered = hovered
        }
        DragHandler {
            id: drag
            yAxis.enabled: false
            onActiveChanged: {
                if (active)
                    return;
                if (Math.abs(card.x) > 110)
                    root.n?.dismiss();
                else
                    card.x = 0;
            }
        }
        TapHandler {
            onTapped: {
                const action = root.n?.actions.find(a => a.identifier === "default");
                if (action)
                    action.invoke();
                else
                    root.expanded = !root.expanded;
            }
        }

        ColumnLayout {
            id: column
            x: 12
            y: 12
            width: parent.width - 24
            spacing: 8

            RowLayout {
                spacing: 12

                ClippingRectangle {
                    Layout.alignment: Qt.AlignTop
                    implicitWidth: 40
                    implicitHeight: 40
                    radius: 10
                    color: root.picture ? "transparent" : Theme.hover
                    Label { anchors.centerIn: parent; visible: !root.picture; text: root.critical ? "󰀦" : "󰂚"; font.pixelSize: 20; color: root.critical ? Theme.error : Theme.primary }
                    Image {
                        anchors.fill: parent
                        source: root.picture
                        sourceSize: Qt.size(96, 96)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    RowLayout {
                        Label {
                            Layout.fillWidth: true
                            text: root.showApp ? root.n?.appName ?? "" : root.n?.summary ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.pixelSize: root.showApp ? 11 : 13
                            font.weight: root.showApp ? Font.Medium : Font.Bold
                            color: root.showApp ? Theme.outline : Theme.text
                        }
                        Label { text: root.ago(); font.pixelSize: 11; color: Theme.outline }
                        Label {
                            Layout.leftMargin: 4
                            text: "󰅖"
                            font.pixelSize: 14
                            color: closeMouse.containsMouse ? Theme.text : Theme.outline
                            MouseArea { id: closeMouse; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.n?.dismiss() }
                        }
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: root.showApp && text
                        text: root.n?.summary ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.weight: Font.Bold
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: text
                        // No <img>: a web page must not make the shell fetch anything
                        text: (root.n?.body ?? "").replace(/<img[^>]*>/gi, "").replace(/\n/g, "<br>")
                        textFormat: Text.StyledText
                        linkColor: Theme.primary
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                        maximumLineCount: root.expanded ? 12 : 3
                        color: Theme.textDim
                        onLinkActivated: link => { if (/^https?:/.test(link)) Qt.openUrlExternally(link); }
                    }
                }
            }

            RowLayout {
                readonly property var buttons: (root.n?.actions ?? []).filter(a => a.identifier !== "default" && a.text)
                visible: buttons.length > 0
                spacing: 6
                Repeater {
                    model: parent.buttons
                    TextButton {
                        required property NotificationAction modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
}
