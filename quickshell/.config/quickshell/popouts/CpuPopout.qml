import QtQuick
import QtQuick.Layouts
import qs

Item {
    implicitWidth: 300
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 8

        InfoRow { label: "Processor"; value: Math.round(Sys.cpu * 100) + "%" }
        Sparkline { Layout.fillWidth: true; values: Sys.cpuHistory; ceiling: 1 }
        InfoRow { visible: Sys.temperature > 0; label: "Temperature"; value: Sys.temperature + " °C"; valueColor: Sys.temperature >= 85 ? Theme.error : Theme.text }
        TopApps { Layout.fillWidth: true; Layout.topMargin: 6; kind: "cpu" }
    }
}
