pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Countdown timers started from the menu ("10m tea"). They survive a restart.
Singleton {
    id: root

    property var list: [] // { label, end }, the next one first
    property var ringing: [] // run out, not answered yet
    property double now: Date.now()

    // "10m tea", "1h30m", "90 sn", "1,5 saat": { ms, label } or null
    function parse(text: string): var {
        const units = { h: 3600, sa: 3600, saat: 3600, m: 60, dk: 60, min: 60, s: 1, sn: 1, sec: 1 };
        let rest = text.trim(), seconds = 0, part;
        while ((part = rest.match(/^(\d+(?:[.,]\d+)?)\s*(saat|sa|h|min|dk|m|sec|sn|s)(?![a-zçğıöşü])\s*/i) ?? rest.match(/^(\d+)(h|m)(?=\d)/i))) {
            seconds += Number(part[1].replace(",", ".")) * units[part[2].toLowerCase()];
            rest = rest.slice(part[0].length);
        }
        return seconds > 0 && seconds <= 86400 ? { ms: seconds * 1000, label: rest.trim() } : null;
    }
    // Minutes are enough until the last one
    function left(end: double): string {
        const s = Math.max(0, Math.ceil((end - now) / 1000));
        if (s <= 60)
            return s + " s";
        const m = Math.ceil(s / 60);
        return m < 60 ? m + " min" : `${Math.floor(m / 60)} h ${m % 60} min`;
    }
    function clock(end: double): string { return Qt.formatTime(new Date(end), "HH:mm"); }

    function start(ms: double, label: string): void {
        now = Date.now();
        save([...list, { label: label || "Timer", end: now + ms }].sort((a, b) => a.end - b.end));
    }
    function cancel(timer: var): void { save(list.filter(t => t !== timer)); }
    function done(timer: var): void { ringing = ringing.filter(t => t !== timer); }
    function snooze(timer: var): void { done(timer); start(300000, timer.label); }
    function save(timers: var): void {
        list = timers;
        store.setText(JSON.stringify(timers));
    }

    FileView {
        id: store
        path: Quickshell.env("HOME") + "/.local/state/quickshell/timers.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.list = JSON.parse(text() || "[]")
    }
    Timer {
        interval: 1000
        running: root.list.length > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = Date.now();
            const done = root.list.filter(t => t.end <= root.now);
            if (!done.length)
                return;
            root.save(root.list.filter(t => t.end > root.now));
            root.ringing = [...root.ringing, ...done];
            Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]);
        }
    }
}
