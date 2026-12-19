import QtQuick
import qs.Common
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    readonly property int clockScale: pluginData.size ?? 8

    readonly property int minClockSize: Theme.iconSizeLarge + Theme.spacingL * 2

    minWidth: minClockSize
    minHeight: minClockSize
    property real defaultWidth: 16 * clockScale / Screen.devicePixelRatio + Theme.spacingL * 2
    property real defaultHeight: defaultWidth + ((pluginData.showTime ?? false) ? Theme.fontSizeLarge * 2 : 0)

    Rectangle {
        anchors.fill: parent
        radius: Theme.cornerRadiusXL
        color: Theme.foregroundColor(Theme.hostSurface, false)
    }

    MinecraftClock {
        anchors.fill: parent
        anchors.margins: Theme.spacingL
        live: root.visible && (root.Window.window?.visible ?? false)
        maxScale: root.clockScale
        showTime: root.pluginData.showTime ?? false
        clockFormat: root.pluginData.clockFormat ?? "shell"
    }
}
