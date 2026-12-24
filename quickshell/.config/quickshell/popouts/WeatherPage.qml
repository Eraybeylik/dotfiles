import QtQuick
import QtQuick.Layouts
import qs

ColumnLayout {
    id: root
    property bool changing: !Weather.place

    spacing: 12
    Connections {
        target: Weather
        function onPlaceChanged(): void { root.changing = false; }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 150
        radius: Theme.radius
        color: Theme.card

        // ---- current weather ----
        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            visible: !root.changing
            spacing: 22
            Label { text: Weather.now?.look.glyph ?? "󰖐"; font.pixelSize: 84; color: Theme.primary }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Label { text: Weather.now ? Weather.now.degrees + "°" : "..."; font.pixelSize: 44; font.weight: Font.Bold }
                Label { text: Weather.now ? Weather.now.look.text + ", feels like " + Weather.now.feels + "°" : Weather.failed ? "No connection" : ""; color: Theme.textDim }
            }
            GridLayout {
                visible: Weather.now !== null
                columns: 4
                columnSpacing: 10
                rowSpacing: 12
                Repeater {
                    model: Weather.now ? ["󰖎", Weather.now.humidity + "%", "󰖜", Weather.now.sunrise, "󰖝", Weather.now.wind + " km/h", "󰖛", Weather.now.sunset] : []
                    Label {
                        required property string modelData
                        required property int index
                        Layout.rightMargin: index % 4 === 1 ? 14 : 0
                        text: modelData
                        font.pixelSize: index % 2 ? 13 : 18
                        color: index % 2 ? Theme.text : Theme.outline
                    }
                }
            }
            ColumnLayout {
                Layout.leftMargin: 10
                Label { Layout.alignment: Qt.AlignHCenter; Layout.maximumWidth: 140; text: Weather.place?.name ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; font.weight: Font.Bold }
                TextButton { Layout.alignment: Qt.AlignHCenter; text: "Change city"; onClicked: root.changing = true }
            }
        }

        // ---- choosing a city ----
        ColumnLayout {
            anchors.centerIn: parent
            visible: root.changing
            spacing: 10
            Rectangle {
                implicitWidth: 360
                implicitHeight: 44
                radius: 12
                color: Theme.track
                border.width: 1
                border.color: city.activeFocus ? Theme.primary : Theme.border
                TextInput {
                    id: city
                    anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.onPrimary
                    font.family: Theme.font
                    font.pixelSize: 14
                    onVisibleChanged: if (visible) forceActiveFocus()
                    onAccepted: Weather.choose(text)
                    Component.onCompleted: if (visible) forceActiveFocus()
                    Label { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: "City, then Enter"; font.pixelSize: 14; color: Theme.outline }
                }
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: Weather.searching ? "Searching..." : Weather.unknown ? "Not found" : "Only the name and the place of the city go to open-meteo.com"
                font.pixelSize: 11
                color: Weather.unknown ? Theme.error : Theme.outline
            }
        }
    }

    // ---- next days ----
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 8
        Repeater {
            model: Weather.days
            Rectangle {
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: Theme.radius
                color: index ? Theme.card : Qt.alpha(Theme.primary, 0.16)
                Column {
                    anchors.centerIn: parent
                    spacing: 7
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.name; color: index ? Theme.textDim : Theme.primary }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.look.glyph; font.pixelSize: 30 }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.high + "°"; font.pixelSize: 15; font.weight: Font.Bold }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.low + "°"; color: Theme.outline }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: "󰖌 " + modelData.rain + "%"; font.pixelSize: 11; color: modelData.rain >= 50 ? Theme.primary : Theme.outline }
                }
            }
        }
    }
}
