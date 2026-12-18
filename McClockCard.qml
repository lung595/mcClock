import QtQuick
import qs.Modules.Plugins

DashCardComponent {
    id: root

    MinecraftClock {
        anchors.fill: parent
        live: root.live
        showTime: root.pluginData.showTime ?? false
        clockFormat: root.pluginData.clockFormat ?? "shell"
        textColor: root.contentColor
    }
}
