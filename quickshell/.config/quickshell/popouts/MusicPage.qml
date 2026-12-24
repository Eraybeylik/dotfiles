import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs

Item {
    id: root
    readonly property MprisPlayer player: Players.current

    ColumnLayout {
        anchors.centerIn: parent
        visible: !root.player
        spacing: 8
        Label { Layout.alignment: Qt.AlignHCenter; text: "󰝛"; font.pixelSize: 40; color: Theme.outline }
        Label { text: "Nothing playing"; color: Theme.outline }
    }

    ColumnLayout {
        anchors.fill: parent
        visible: root.player
        spacing: 14

        RowLayout {
            Layout.fillHeight: false
            Layout.preferredHeight: 224
            spacing: 18
            ClippingRectangle {
                implicitWidth: 224
                implicitHeight: 224
                radius: 16
                color: Theme.card
                Label { anchors.centerIn: parent; text: "󰝚"; font.pixelSize: 60; color: Theme.outline }
                Image {
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    sourceSize: Qt.size(448, 448)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { Fade { duration: Theme.fadeSlow } }
                }
            }
            ColumnLayout {
                Layout.fillHeight: true
                spacing: 10
                // Only with more than one player open
                RowLayout {
                    visible: Players.usable.length > 1
                    spacing: 8
                    Repeater {
                        model: Players.usable
                        TextButton {
                            required property MprisPlayer modelData
                            implicitHeight: 28
                            text: modelData.identity
                            selected: modelData === root.player
                            onClicked: Players.chosen = modelData
                        }
                    }
                }
                Media { active: true; art: false; big: true; Layout.fillWidth: true; Layout.fillHeight: true }
            }
        }
        Spectrum {
            Layout.fillWidth: true
            Layout.fillHeight: true
            active: Players.playing
        }
    }
}
