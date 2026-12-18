import QtQuick
import Quickshell
import qs.Common
import qs.DCommon.Widgets
import qs.Services
import "ClockMath.js" as ClockMath

// The clock sprite shared by the desktop widget and the dash card. It draws the
// largest whole multiple of 16 device pixels that fits, capped at maxScale.
Item {
    id: root

    // fixed: a hot reload or enable can give the surface an empty pluginId
    readonly property string pluginId: "mcClock"
    property bool live: false
    property int maxScale: 64
    property bool showTime: false
    property string clockFormat: "shell"
    property color textColor: Theme.surfaceText

    readonly property string status: PluginService.globalVars[pluginId]?.status ?? "checking"
    readonly property string assetDir: Paths.strip(Paths.cache) + "/plugins/mcClock"
    readonly property real dpr: Screen.devicePixelRatio
    readonly property bool use24: clockFormat === "24h" || (clockFormat !== "12h" && SettingsData.use24HourClock)
    readonly property int pixelScale: Math.max(1, Math.min(maxScale, Math.floor(Math.min(width, height - (timeText.visible ? timeText.height + Theme.spacingXS : 0)) * dpr / 16)))
    property int frame: -1

    function sync() {
        const now = new Date();
        frame = ClockMath.frameAt(now);
        frameTimer.interval = ClockMath.msToNextFrame(now);
        frameTimer.restart();
    }

    onLiveChanged: {
        if (live)
            sync();
    }
    Component.onCompleted: {
        if (live)
            sync();
    }

    Timer {
        id: frameTimer
        running: root.live
        onTriggered: root.sync()
    }

    // the frame timer counts monotonic time, which stops during suspend
    Connections {
        target: SessionService
        enabled: root.live
        function onSessionResumed() {
            root.sync();
        }
    }

    SystemClock {
        id: clock
        enabled: root.live && root.showTime
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.spacingXS
        visible: root.status === "ready"

        Image {
            // Whole device pixels per texel, so nearest filtering gives square, even pixels.
            width: 16 * root.pixelScale / root.dpr
            height: width
            anchors.horizontalCenter: parent.horizontalCenter
            source: root.status === "ready" && root.frame >= 0 ? "file://" + root.assetDir + "/clock_" + String(root.frame).padStart(2, "0") + ".png" : ""
            smooth: false
            mipmap: false
        }

        StyledText {
            id: timeText
            visible: root.showTime
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date?.toLocaleTimeString(Qt.locale(), root.use24 ? "HH:mm" : "h:mm AP") ?? ""
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Theme.fontWeightMedium
            color: root.textColor
        }
    }

    Column {
        anchors.centerIn: parent
        width: parent.width
        spacing: Theme.spacingS
        visible: root.status !== "ready"

        DLoadingIndicator {
            anchors.horizontalCenter: parent.horizontalCenter
            size: Theme.iconSizeLarge
            visible: root.status !== "failed"
            running: visible && root.live
        }

        StyledText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.status === "failed" ? I18n.trFor(root.pluginId, "Download failed") : I18n.trFor(root.pluginId, "Downloading the clock from Mojang…")
            font.pixelSize: Theme.fontSizeSmall
            color: root.textColor
        }

        DButton {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.status === "failed"
            text: I18n.trFor(root.pluginId, "Retry")
            iconName: "refresh"
            variant: "tonal"
            onClicked: PluginService.pluginDaemonInstances[root.pluginId]?.retry()
        }
    }
}
