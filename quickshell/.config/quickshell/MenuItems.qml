pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// What the menu lists. Every entry: { key, name, detail, run } plus one of
// icon (theme icon), image (file), swatch (color) or glyph, and page extras.
// `stay` keeps the menu open, `fill` only types something into the search field.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property var pages: [
        { id: "apps", name: "Apps", glyph: "󰀻", hint: "Search apps, 12*4, 10m tea or > for commands" },
        { id: "windows", name: "Windows", glyph: "󱂬", hint: "Jump to a window" },
        { id: "clipboard", name: "Clipboard", glyph: "󰅍", hint: "Search the clipboard" },
        { id: "web", name: "Web", glyph: "󰖟", hint: "Search the web or pick a site" },
        { id: "keys", name: "Keys", glyph: "󰌌", hint: "Search shortcuts" },
        { id: "system", name: "System", glyph: "󰒓", hint: "Search actions" }
    ]

    // Started by Hyprland, so programs do not live inside the shell's service
    function run(command: string): void {
        const lua = command.replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, "\\n");
        Hyprland.dispatch(`hl.dsp.exec_cmd("${lua}")`);
    }
    function quote(s: string): string { return "'" + s.replace(/'/g, "'\\''") + "'"; }

    // ---- search ----
    function fold(s: string): string {
        return s.replace(/[ıİ]/g, "i").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }
    // 0 = no match, higher is better: name start, word start, inside, elsewhere, loose letters
    function score(item: var, q: string): int {
        const name = fold(item.name);
        if (name.startsWith(q)) return 5;
        if (name.includes(" " + q)) return 4;
        if (name.includes(q)) return 3;
        if (fold((item.detail ?? "") + " " + (item.words ?? "")).includes(q)) return 2;
        let i = 0;
        for (const ch of name) if (ch === q[i]) i++;
        return item.loose && i === q.length ? 1 : 0;
    }
    function list(page: string, query: string): var {
        if (query.startsWith(">")) { // from any page
            const themes = /^>\s*themes?\b/i;
            page = themes.test(query) ? "themes" : "commands";
            query = page === "themes" ? query.replace(themes, "") : query.slice(1);
        }
        const all = root[page];
        const q = fold(query.trim());
        if (!q)
            return all;
        const scored = all.map(item => ({ item, s: score(item, q) }));
        const good = scored.filter(e => e.s > 1);
        const found = good.length ? good : scored.filter(e => e.s === 1);
        const sorted = (page === "clipboard" || page === "keys" ? found : found.sort((a, b) => b.s - a.s)).map(e => e.item);
        const extra = page === "apps" ? answers(query.trim()) : [];
        if (extra.length)
            return [...extra, ...(good.length ? sorted : [])];
        return page === "web" || (page === "apps" && !sorted.length) ? [...sorted, webSearch(query.trim())] : sorted;
    }

    // ---- calculator and timers, on the apps page ----
    property string sum: "" // the expression `result` belongs to
    property string result: ""

    // The expression as qalc wants it, or "" when the text is no calculation
    function expression(text: string): string {
        const t = text.replace(/^=/, "").trim();
        const names = t.match(/[a-z]\w*(?=\()/gi) ?? [];
        if (!/\d/.test(t) || /\d\.\d+\.\d/.test(t) || !/[\w)%]$/.test(t) || !names.every(n => /^(sqrt|cbrt|sin|cos|tan|ln|log2|log10|abs)$/.test(n)))
            return "";
        if (!text.startsWith("=") && !names.length && !/^[(+-]*(0x|\.?\d).*([-+*\/^%]| to )/i.test(t))
            return "";
        return (names.length ? t : t.replace(/(\d),(\d)/g, "$1.$2")) // 3,5 is a number here
            .replace(/([\d.)]+)\s*%\s*of\s+/gi, "$1/100*")
            .replace(/^(.+?)\s*([+-])\s*([\d.]+)\s*%$/, "($1)*(1$2$3/100)") // 150+20% is 180
            .replace(/([\d.)]+)\s*%(?!\s*[\d(])/g, "($1/100)")
            .replace(/\b([kmgt])b\b/g, (unit, k) => (k === "k" ? k : k.toUpperCase()) + "B"); // mb means megabytes
    }
    function calculate(text: string): void {
        const wanted = expression(text.trim());
        if (!wanted || wanted === sum)
            return;
        qalc.wanted = wanted;
        if (!qalc.running)
            qalc.next();
    }
    Process {
        id: qalc
        property string wanted: ""
        property string asked: ""
        function next(): void {
            asked = wanted;
            command = ["timeout", "2", "qalc", "-t", "-m", "500", "--", asked];
            running = true;
        }
        stdout: StdioCollector {
            onStreamFinished: {
                root.result = text.trim().split("\n").pop();
                root.sum = qalc.asked;
            }
        }
        onExited: if (wanted !== asked) next()
    }
    function answers(text: string): var {
        const timer = Timers.parse(text);
        if (timer)
            return [{ key: "timer", name: `Start a timer: ${timer.label || text}`, detail: `Rings at ${Timers.clock(Date.now() + timer.ms)}`, glyph: "󰔛", run: () => Timers.start(timer.ms, timer.label) }];
        const wanted = expression(text);
        if (!wanted)
            return [];
        const value = sum === wanted ? result : "";
        const whole = /^\d{2,15}$/.test(value) ? `   0x${Number(value).toString(16).toUpperCase()}` : "";
        return [{ key: "calc", name: value || "...", detail: "Enter copies the result" + whole, glyph: "󰃬", run: value ? () => root.run(`printf %s ${root.quote(value)} | wl-copy`) : null }];
    }

    // ---- apps: pinned, then most used first ----
    property var usage: ({})
    FileView {
        id: usageFile
        path: root.home + "/.local/state/quickshell/app-usage.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.usage = JSON.parse(text() || "{}")
    }
    property var marks: ({ pinned: [], hidden: [] })
    property bool showHidden: false
    FileView {
        id: marksFile
        path: root.home + "/.local/state/quickshell/app-marks.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.marks = Object.assign({ pinned: [], hidden: [] }, JSON.parse(text() || "{}"))
    }
    // kind: pinned or hidden
    function mark(id: string, kind: string): void {
        const ids = marks[kind];
        marks = Object.assign({}, marks, { [kind]: ids.includes(id) ? ids.filter(i => i !== id) : [...ids, id] });
        marksFile.setText(JSON.stringify(marks));
    }
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && (showHidden || !marks.hidden.includes(a.id))).map(a => ({
        key: a.id,
        name: a.name,
        detail: a.genericName || a.comment,
        words: [...a.keywords].join(" "),
        icon: a.icon,
        glyph: "󰣆",
        loose: true,
        pinned: marks.pinned.includes(a.id),
        hidden: marks.hidden.includes(a.id),
        run: () => {
            root.usage = Object.assign({}, root.usage, { [a.id]: (root.usage[a.id] ?? 0) + 1 });
            usageFile.setText(JSON.stringify(root.usage));
            const command = [...a.command].map(root.quote).join(" ");
            root.run((a.workingDirectory ? `cd ${root.quote(a.workingDirectory)}; ` : "") + (a.runInTerminal ? "kitty " : "") + command);
        }
    })).sort((a, b) => b.pinned - a.pinned || (usage[b.key] ?? 0) - (usage[a.key] ?? 0) || a.name.localeCompare(b.name))

    // ---- windows, last used first, the current one at the end ----
    readonly property var windows: Hyprland.toplevels.values.filter(t => t.lastIpcObject.class !== undefined)
        .sort((a, b) => (a.lastIpcObject.focusHistoryID || 999) - (b.lastIpcObject.focusHistoryID || 999))
        .map(t => ({
            key: t.address,
            name: t.title || t.lastIpcObject.class,
            detail: t.lastIpcObject.class,
            icon: DesktopEntries.heuristicLookup(t.lastIpcObject.class)?.icon ?? "",
            glyph: "󰖯",
            toplevel: t,
            afterClose: true,
            run: () => Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${t.address}" })`)
        }))

    // ---- clipboard ----
    property var clipboard: []
    function refresh(page: string): void {
        if (page === "windows")
            Hyprland.refreshToplevels();
        else if (page === "clipboard")
            clips.running = true;
        else if (page === "keys")
            binds.running = true;
    }
    function clipDelete(item: var): void {
        clipboard = clipboard.filter(c => c !== item);
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist delete; rm -f "$XDG_RUNTIME_DIR/clip-images/$1"', "sh", item.key]);
    }
    function clipWipe(): void {
        clipboard = [];
        Quickshell.execDetached(["sh", "-c", 'cliphist wipe; rm -rf "$XDG_RUNTIME_DIR/clip-images"']);
    }
    Process {
        id: clips
        command: [Sys.scripts + "/clip-list.sh"]
        stdout: StdioCollector {
            onStreamFinished: root.clipboard = text.split("\n").filter(l => l.includes("\t")).map(line => {
                const id = line.slice(0, line.indexOf("\t"));
                const body = line.slice(id.length + 1);
                const picture = body.match(/^\[\[ binary data (.+?) (png|jpe?g|bmp|webp|gif) (\S+) \]\]$/);
                return {
                    key: id,
                    name: picture ? "Image" : body.trim(),
                    detail: picture ? `${picture[2].toUpperCase()}  ${picture[3]}  ${picture[1]}` : "",
                    image: picture ? `${Quickshell.env("XDG_RUNTIME_DIR")}/clip-images/${id}` : "",
                    swatch: /^#[0-9a-f]{6}$/i.test(body.trim()) ? body.trim() : "",
                    glyph: /^https?:\/\//.test(body) ? "󰌷" : "󰈙",
                    run: () => root.run(`cliphist decode ${id} | wl-copy`)
                };
            })
        }
    }

    // ---- web: the web apps of webapps.list, then plain sites ----
    readonly property var webGlyphs: ({ YouTube: "󰗃", WhatsApp: "󰖣", ChatGPT: "󰚩", Gmail: "󰊫", GitHub: "󰊤", Claude: "󰛄", Google: "󰊭", Reddit: "󰑍", Twitter: "󰕄" })
    readonly property string chrome: "google-chrome-stable --enable-features=UseOzonePlatform --ozone-platform=wayland "
    function site(name: string, url: string, app: bool): var {
        return {
            key: name,
            name,
            detail: app ? "Web app" : "Browser",
            glyph: webGlyphs[name] ?? "󰖟",
            run: () => root.run(root.chrome + (app ? "--app=" : "--new-window ") + root.quote(url))
        };
    }
    function webSearch(text: string): var {
        return Object.assign(site(text, "https://www.google.com/search?q=" + encodeURIComponent(text), false), { key: "search:" + text, detail: "Search Google", glyph: "󰍉" });
    }
    FileView { id: webapps; path: Quickshell.shellPath("webapps.list"); watchChanges: true; onFileChanged: reload() }
    readonly property var web: {
        const own = webapps.text().split("\n").filter(l => /^[^#|]+\|/.test(l)).map(l => site(l.split("|")[0].trim(), l.slice(l.indexOf("|") + 1).trim(), true));
        const plain = [["Google", "https://www.google.com/"], ["Reddit", "https://www.reddit.com/"], ["Twitter", "https://www.twitter.com/"]];
        return [...own, ...plain.filter(p => !own.some(o => o.name === p[0])).map(p => site(p[0], p[1], false))];
    }

    // ---- shortcuts: the descriptions in keybinds.lua ----
    property var keys: []
    readonly property var keyNames: ({ RETURN: "Enter", SPACE: "Space", TAB: "Tab", ESCAPE: "Esc", left: "←", right: "→", up: "↑", down: "↓", equal: "=", "mouse:272": "Left drag", "mouse:273": "Right drag", mouse_up: "Wheel ↑", mouse_down: "Wheel ↓", "1": "1 … 0",
        XF86AudioRaiseVolume: "Vol +", XF86AudioLowerVolume: "Vol −", XF86AudioMute: "Mute", XF86AudioMicMute: "Mic", XF86MonBrightnessUp: "Bright +", XF86MonBrightnessDown: "Bright −", XF86AudioNext: "Next", XF86AudioPrev: "Prev", XF86AudioPlay: "Play", XF86AudioPause: "Pause", XF86Calculator: "Calc" })
    Process {
        id: binds
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.keys = JSON.parse(text).filter(b => b.description).map((b, i) => {
                const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1]);
                const caps = [...mods, root.keyNames[b.key] ?? b.key];
                return { key: "k" + i, name: b.description, words: caps.join(" ") + " " + caps.join("+"), caps, glyph: "󰌌" };
            })
        }
    }

    // ---- system ----
    readonly property string scripts: "~/.config/hypr/scripts"
    // No suspend: this machine does not wake up from it, only hibernation works
    readonly property var power: [
        { key: "lock", letter: "L", name: "Lock", glyph: "󰌾", run: () => root.run(root.scripts + "/lock.sh") },
        { key: "hibernate", letter: "H", name: "Hibernate", glyph: "󰒲", run: () => root.run("loginctl lock-session && systemctl hibernate") },
        { key: "logout", letter: "E", name: "Log out", glyph: "󰍃", run: () => Hyprland.dispatch("hl.dsp.exit()") },
        { key: "reboot", letter: "R", name: "Reboot", glyph: "󰜉", run: () => root.run("systemctl reboot") },
        { key: "windows", letter: "W", name: "Windows", glyph: "󰖳", run: () => root.run("sudo /usr/local/bin/reboot-to-windows") },
        { key: "shutdown", letter: "S", name: "Shut down", glyph: "󰐥", run: () => root.run("systemctl poweroff") }
    ]
    // Waits for the menu to leave the screen
    function shot(what: string): void { run(`sleep 0.4; grimblast save ${what} - | swappy -f -`); }
    readonly property var system: [
        { key: "area", name: "Capture area", words: "screenshot", glyph: "󰩭", run: () => root.shot("area") },
        { key: "screen", name: "Capture screen", words: "screenshot", glyph: "󰹑", run: () => root.shot("screen") },
        { key: "window", name: "Capture window", words: "screenshot", glyph: "󱂬", run: () => root.shot("active") },
        { key: "ocr", name: "Copy text", words: "ocr screenshot", glyph: "󰦨", run: () => root.run(`sleep 0.4; ${root.scripts}/ocr.sh`) },
        { key: "wallpaper", name: "Wallpaper", glyph: "󰸉", run: () => root.run("qs ipc call wallpapers toggle") },
        { key: "network", name: "Network", words: "wifi vpn internet hostname nmtui", glyph: "󰖩", run: () => Nets.show("wifi") },
        { key: "caffeine", name: "Caffeine", words: "awake", glyph: "󰅶", on: Sys.caffeine, run: () => root.run(`${root.scripts}/caffeine.sh toggle`) },
        { key: "bar", name: "Bar", words: "hide show", glyph: "󰍜", run: () => root.run("qs ipc call bar toggle") },
        { key: "laptop", name: "Laptop screen", words: "monitor", glyph: "󰌢", run: () => root.run(`if hyprctl monitors -j | jq -e '.[] | select(.name == "eDP-1")' >/dev/null; then ${root.scripts}/lid.sh close; else ${root.scripts}/lid.sh open; fi`) },
        ...power,
        { key: "bios", name: "BIOS", words: "firmware uefi reboot", glyph: "󰢻", run: () => root.run("systemctl reboot --firmware-setup") }
    ]

    // ---- themes, after ">theme" ----
    FileView { id: themesFile; path: root.home + "/.config/matugen/themes.json"; watchChanges: true; onFileChanged: reload() }
    readonly property var themes: JSON.parse(themesFile.text() || "[]").map(t => ({
        key: "theme:" + t.id,
        name: t.name,
        detail: t.detail,
        swatch: t.colors.surface_container_highest,
        accent: t.colors.primary,
        glyph: "",
        checked: t.id === Theme.current,
        stay: true, // to try one after another
        run: () => root.run(`${root.scripts}/apply-theme.sh ${t.id}`)
    }))

    // ---- commands, after ">" ----
    readonly property var commands: [
        { key: "dnd", name: "Do not disturb", words: "silent notifications", glyph: "󰂛", on: Notifs.dnd, run: () => Notifs.dnd = !Notifs.dnd },
        { key: "night", name: "Night light", words: "warm filter", glyph: "󰖔", on: Sys.nightLight, run: () => root.run(`${root.scripts}/screen-filter.sh warm`) },
        { key: "ebook", name: "E-book mode", words: "gray filter", glyph: "󰂵", on: Sys.ebook, run: () => root.run(`${root.scripts}/screen-filter.sh grayscale`) },
        { key: "performance", name: "Performance mode", words: "game fast animations blur", glyph: "󰓅", on: Sys.performance, run: () => root.run(`${root.scripts}/performance.sh toggle`) },
        { key: "theme", name: "Theme", words: "colors palette", glyph: "󰏘", fill: ">theme " },
        { key: "random", name: "Random wallpaper", glyph: "󰒝", run: () => root.run("qs ipc call wallpapers random") },
        { key: "notes", name: "Sticky notes", glyph: "󰎞", run: () => root.run("qs ipc call notes toggle") },
        ...system
    ].map(c => Object.assign({ detail: c.on === undefined ? "" : c.on ? "On" : "Off" }, c))
}
