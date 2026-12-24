pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    property MprisPlayer chosen: null // picked by hand on the music page
    readonly property var usable: Mpris.players.values.filter(p => p.trackTitle && p.playbackState !== MprisPlaybackState.Stopped)
    readonly property MprisPlayer current: usable.find(p => p === chosen) ?? usable.find(p => p.isPlaying) ?? usable[0] ?? null
    readonly property bool playing: current?.isPlaying ?? false

    // Drop YouTube noise like "(Official Video)", "[Lyrics]", "(4K)"
    function clean(title: string): string {
        return title.replace(/\s*[(\[][^)\]]*(official|video|audio|lyric|clip|visuali[sz]er|hd|4k|mv)[^)\]]*[)\]]/gi, "").trim();
    }
}
