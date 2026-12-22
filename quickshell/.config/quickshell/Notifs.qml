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
    readonly property var popups: panelOpen ? [] : list.filter(e => e.popup)
    // One entry per app, latest first: { app, items }
    readonly property var groups: {
        const byApp = new Map();
        for (const e of list) {
            const app = e.notification?.appName || "Other";
            byApp.has(app) ? byApp.get(app).push(e) : byApp.set(app, [e]);
        }
        return [...byApp].map(([app, items]) => ({ app, items }));
    }

    // For the lock screen, which is another program
    IpcHandler {
        target: "notifications"
        function count(): int { return root.list.length; }
    }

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
            n.tracked = true;
            // Same tag means "replace the last one" (caffeine, screen filter)
            const tag = n.hints["x-canonical-private-synchronous"];
            if (tag)
                for (const e of root.list.filter(e => e.notification?.hints["x-canonical-private-synchronous"] === tag))
                    e.notification.dismiss();
            const entry = entryComponent.createObject(root, { notification: n });
            root.list = [entry, ...root.list];
            entry.announce();
        }
    }
}
