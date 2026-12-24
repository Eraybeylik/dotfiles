import QtQuick
import qs

// The big panel behind the clock.
Item {
    id: root
    required property var bar
    property string page: "home"
    readonly property var pages: [
        { id: "home", name: "Home", glyph: "󰋜" },
        { id: "performance", name: "Performance", glyph: "󰓅" },
        { id: "music", name: "Music", glyph: "󰝚" },
        { id: "weather", name: "Weather", glyph: "󰖕" }
    ]
    property int direction: 1

    function go(id: string): void {
        if (id === page)
            return;
        const at = name => pages.findIndex(p => p.id === name);
        direction = at(id) > at(page) ? 1 : -1;
        page = id;
    }

    implicitWidth: 900
    implicitHeight: 428
    Component.onCompleted: { Weather.refresh(); Disks.refresh(); }

    Tabs {
        id: tabs
        x: 16
        y: 16
        width: parent.width - 32
        pages: root.pages
        current: root.page
        onPicked: id => root.go(id)
    }
    Loader {
        id: body
        y: tabs.y + tabs.height + 12
        width: tabs.width
        height: root.height - y - 16
        sourceComponent: ({ home: home, performance: performance, music: music, weather: weather })[root.page]
        onLoaded: enter.restart()
        x: 16 + shift
        property real shift: 0
        ParallelAnimation {
            id: enter
            Fade { target: body; property: "opacity"; from: 0; to: 1; duration: Theme.fadeSlow }
            Move { target: body; property: "shift"; from: 40 * root.direction; to: 0; duration: Theme.moveFast }
        }
    }
    Component { id: home; HomePage { onOpen: page => root.go(page) } }
    Component { id: performance; PerformancePage {} }
    Component { id: music; MusicPage {} }
    Component { id: weather; WeatherPage {} }
}
