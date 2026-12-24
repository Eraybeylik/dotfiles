pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Weather from open-meteo.com (no key). The city is typed in by hand and kept outside the
// repository; nothing is asked before there is one, and only while a panel shows it.
Singleton {
    id: root

    property var place: null // { name, latitude, longitude }
    property var now: null
    property var days: []
    property double updated: 0
    property bool failed: false
    property bool unknown: false // the typed city was not found
    readonly property bool searching: search.running

    function refresh(): void {
        if (place && !fetch.running && Date.now() - updated > 1800000)
            fetch.running = true;
    }
    function choose(city: string): void {
        if (!city.trim() || search.running)
            return;
        unknown = false;
        search.command = [...curl, "--get", "--data-urlencode", "name=" + city.trim(), "https://geocoding-api.open-meteo.com/v1/search?count=1"];
        search.running = true;
    }
    function look(code: int, day: bool): var {
        if (code === 0) return { glyph: day ? "󰖙" : "󰖔", text: day ? "Sunny" : "Clear" };
        if (code <= 2) return { glyph: day ? "󰖕" : "󰼱", text: "Partly cloudy" };
        if (code === 3) return { glyph: "󰖐", text: "Cloudy" };
        if (code <= 48) return { glyph: "󰖑", text: "Fog" };
        if (code <= 57) return { glyph: "󰖗", text: "Drizzle" };
        if (code <= 67) return { glyph: code >= 65 ? "󰖖" : "󰖗", text: code >= 65 ? "Heavy rain" : "Rain" };
        if (code <= 77) return { glyph: "󰖘", text: "Snow" };
        if (code <= 82) return { glyph: "󰖖", text: "Showers" };
        if (code <= 86) return { glyph: "󰖘", text: "Snow showers" };
        return { glyph: "󰖓", text: "Thunderstorm" };
    }

    readonly property var curl: ["curl", "-sf", "--max-time", "10"]

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/quickshell/weather.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try {
            place = JSON.parse(file.text());
        } catch (e) {} // no city yet
    }

    Process {
        id: search
        stdout: StdioCollector {
            onStreamFinished: {
                const hit = JSON.parse(text || "{}").results?.[0];
                root.unknown = !hit;
                if (!hit)
                    return;
                // Two decimals are about a kilometre, enough for a forecast
                root.place = { name: hit.name, latitude: Number(hit.latitude.toFixed(2)), longitude: Number(hit.longitude.toFixed(2)) };
                file.setText(JSON.stringify(root.place));
                root.updated = 0;
                root.refresh();
            }
        }
    }
    Process {
        id: fetch
        command: [...root.curl, `https://api.open-meteo.com/v1/forecast?latitude=${root.place?.latitude}&longitude=${root.place?.longitude}`
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset&forecast_days=7&timezone=auto"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.failed = !text;
                if (!text)
                    return;
                const d = JSON.parse(text), t = d.daily;
                const round = v => Math.round(v) || 0; // no "-0"
                root.now = {
                    degrees: round(d.current.temperature_2m), feels: round(d.current.apparent_temperature),
                    humidity: d.current.relative_humidity_2m, wind: round(d.current.wind_speed_10m),
                    look: root.look(d.current.weather_code, d.current.is_day === 1),
                    sunrise: t.sunrise[0].slice(11), sunset: t.sunset[0].slice(11)
                };
                root.days = t.time.map((day, i) => ({
                    name: i ? Qt.formatDate(new Date(day + "T12:00"), "ddd") : "Today",
                    high: round(t.temperature_2m_max[i]), low: round(t.temperature_2m_min[i]),
                    rain: t.precipitation_probability_max[i] ?? 0, look: root.look(t.weather_code[i], true)
                }));
                root.updated = Date.now();
            }
        }
    }
}
