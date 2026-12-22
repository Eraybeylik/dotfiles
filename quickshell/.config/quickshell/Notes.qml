pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The sticky notes, newest first. Saved shortly after every change.
Singleton {
    id: root

    readonly property ListModel list: ListModel {} // { body, tint, time }
    readonly property var tints: [Theme.warning, Theme.primary, Theme.tertiary, Theme.error, Theme.textDim]
    property var removed: null // the last deleted note, for undo

    function add(): void {
        if (!list.count || list.get(0).body.trim())
            list.insert(0, { body: "", tint: list.count ? (list.get(0).tint + 1) % tints.length : 0, time: Date.now() });
    }
    function edit(i: int, body: string): void {
        if (list.get(i).body === body)
            return;
        list.set(i, { body, time: Date.now() });
        saving.restart();
    }
    function paint(i: int, tint: int): void {
        list.setProperty(i, "tint", tint);
        saving.restart();
    }
    function remove(i: int): void {
        const note = list.get(i);
        if (note.body.trim())
            removed = { index: i, note: { body: note.body, tint: note.tint, time: note.time } };
        list.remove(i);
        saving.restart();
    }
    function restore(): void {
        list.insert(Math.min(removed.index, list.count), removed.note);
        removed = null;
        saving.restart();
    }
    // Drops the empty notes and writes what is still waiting
    function tidy(): void {
        for (let i = list.count - 1; i >= 0; i--)
            if (!list.get(i).body.trim())
                list.remove(i);
        if (saving.running) {
            saving.stop();
            save();
        }
    }
    function save(): void {
        const notes = Array.from({ length: list.count }, (_, i) => list.get(i)).filter(n => n.body.trim());
        store.setText(JSON.stringify(notes.map(n => ({ body: n.body, tint: n.tint, time: n.time })), null, 1));
    }

    Timer { id: saving; interval: 500; onTriggered: root.save() }
    FileView {
        id: store
        path: Quickshell.env("HOME") + "/.local/state/quickshell/notes.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        const text = store.text();
        try {
            for (const n of JSON.parse(text || "[]"))
                list.append({ body: String(n.body), tint: n.tint % tints.length || 0, time: n.time });
        } catch (error) {
            console.warn("notes.json is damaged, kept as notes.json.broken:", error);
            Quickshell.execDetached(["cp", "--backup=numbered", store.path, store.path + ".broken"]);
        }
    }
}
