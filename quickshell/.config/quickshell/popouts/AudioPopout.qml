import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs

// Output, microphone, their devices and per-app volume.
Item {
    id: root
    required property var bar

    readonly property var sinks: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSink)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSource)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)

    implicitWidth: 340
    implicitHeight: column.implicitHeight + 32

    PwObjectTracker { objects: [...root.sinks, ...root.sources, ...root.streams] }

    component Level: RowLayout {
        id: level
        required property PwNode node
        property string onIcon
        property string offIcon
        spacing: 8
        IconButton {
            icon: level.node?.audio?.muted ? level.offIcon : level.onIcon
            onClicked: level.node.audio.muted = !level.node.audio.muted
        }
        Slider {
            Layout.fillWidth: true
            value: level.node?.audio?.volume ?? 0
            dim: level.node?.audio?.muted ?? true
            onMoved: v => level.node.audio.volume = v
        }
        Label {
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
            text: Math.round((level.node?.audio?.volume ?? 0) * 100) + "%"
            color: Theme.textDim
        }
    }
    component Heading: Label {
        Layout.topMargin: 6
        Layout.leftMargin: 8
        font.pixelSize: 11
        color: Theme.outline
    }

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 6

        Level { node: Pipewire.defaultAudioSink; onIcon: "󰕾"; offIcon: "󰝟" }
        Level { node: Pipewire.defaultAudioSource; onIcon: "󰍬"; offIcon: "󰍭" }

        Heading { text: "Output"; visible: root.sinks.length > 1 }
        Repeater {
            model: root.sinks.length > 1 ? root.sinks : []
            TextButton {
                required property PwNode modelData
                Layout.fillWidth: true
                text: modelData.description || modelData.name
                selected: modelData === Pipewire.defaultAudioSink
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }

        Heading { text: "Microphone"; visible: root.sources.length > 1 }
        Repeater {
            model: root.sources.length > 1 ? root.sources : []
            TextButton {
                required property PwNode modelData
                Layout.fillWidth: true
                text: modelData.description || modelData.name
                selected: modelData === Pipewire.defaultAudioSource
                onClicked: Pipewire.preferredDefaultAudioSource = modelData
            }
        }

        Heading { text: "Apps"; visible: root.streams.length > 0 }
        Repeater {
            model: root.streams
            ColumnLayout {
                id: app
                required property PwNode modelData
                spacing: 0
                Label {
                    Layout.leftMargin: 8
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: app.modelData.properties["application.name"] || app.modelData.name
                }
                Level { node: app.modelData; onIcon: "󰕾"; offIcon: "󰝟" }
            }
        }

        TextButton {
            Layout.fillWidth: true
            Layout.topMargin: 6
            text: "Sound settings"
            onClicked: { Quickshell.execDetached(["pavucontrol"]); root.bar.dismiss(); }
        }
    }
}
