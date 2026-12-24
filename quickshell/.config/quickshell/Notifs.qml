pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Notification server: history (`list`, newest first) and the popups on screen.
Singleton {
    id: root

    property var list: []
    property bool dnd: false
    property bool panelOpen: false // the panel lists them already, no popups meanwhile
    // One entry per app, latest first: { app, items }
    readonly property var groups: byApp(list)
    readonly property var popups: panelOpen ? [] : byApp(list.filter(e => e.popup))
    function byApp(entries: var): var {
        const apps = new Map();
        for (const e of entries) {
            const app = e.notification?.appName || "Other";
            apps.has(app) ? apps.get(app).push(e) : apps.set(app, [e]);
        }
        return [...apps].map(([app, items]) => ({ app, items }));
    }

    // For the lock screen, which is another program
    IpcHandler {
        target: "notifications"
        // "Discord 3, Mail 1": names and numbers, never what they say
        function summary(): string { return root.groups.map(g => g.app.replace(/\s+/g, " ") + " " + g.items.length).join(", "); }
    }

    readonly property var tagIcons: ({ caffeine: "󰅶", "screen-filter": "󰖔", performance: "󰓅", wallpaper: "󰸉" })

    function clear(): void { for (const e of [...list]) e.notification?.dismiss(); }

    component Entry: QtObject {
        id: entry
        required property Notification notification
        property double time: Date.now()
        property bool popup: false
        property bool hovered: false

        function announce(): void {
            time = Date.now();
            popup = !root.panelOpen && (!root.dnd || notification.urgency === NotificationUrgency.Critical);
            schedule();
            if (!popup && notification.transient)
                notification.expire();
        }
        // Critical ones stay until dismissed, others wait while the mouse is on them
        function schedule(): void {
            if (popup && !hovered && notification?.urgency !== NotificationUrgency.Critical)
                timer.restart();
            else
                timer.stop();
        }
        onHoveredChanged: schedule()

        // Dismissed here or closed by its program: the server drops the object
        onNotificationChanged: {
            if (notification)
                return;
            timer.stop();
            root.list = root.list.filter(e => e !== entry);
            entry.destroy(1000); // after the leaving animation
        }

        property Timer timer: Timer {
            interval: entry.notification?.urgency === NotificationUrgency.Low ? 3000 : 5000
            onTriggered: {
                entry.popup = false;
                if (entry.notification.transient)
                    entry.notification.expire();
            }
        }
        // A program may update its notification in place (download progress)
        property Connections updates: Connections {
            target: entry.notification
            function onSummaryChanged(): void { entry.announce(); }
            function onBodyChanged(): void { entry.announce(); }
        }
    }
    Component { id: entryComponent; Entry {} }

    NotificationServer {
        keepOnReload: false
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: n => {
            // Tagged ones come from the scripts in hypr/scripts: a toast, nothing to keep
            const tag = n.hints["x-canonical-private-synchronous"];
            if (tag) {
                Toasts.show(tag, root.tagIcons[tag] ?? "󰋼", n.summary, n.body);
                return;
            }
            n.tracked = true;
            const entry = entryComponent.createObject(root, { notification: n });
            root.list = [entry, ...root.list];
            entry.announce();
        }
    }
}
