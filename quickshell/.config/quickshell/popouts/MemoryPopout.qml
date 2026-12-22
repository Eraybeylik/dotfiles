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

        InfoRow { label: "Memory"; value: Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " G" }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: Theme.track
            Rectangle { width: parent.width * Sys.memUsed / Sys.memTotal; height: 8; radius: 4; color: Theme.primary }
        }
        InfoRow { label: "Free"; value: (Sys.memTotal - Sys.memUsed).toFixed(1) + " G" }
        InfoRow { label: "Swap"; value: Sys.swapUsed.toFixed(1) + " G" }
        TopApps { Layout.fillWidth: true; Layout.topMargin: 6; kind: "memory" }
    }
}
