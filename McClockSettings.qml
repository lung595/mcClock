import QtQuick
import qs.Common
import qs.Modules.Plugins

PluginSettings {
    id: root

    pluginId: "mcClock"

    SliderSetting {
        settingKey: "size"
        label: I18n.trFor("mcClock", "Desktop size")
        description: I18n.trFor("mcClock", "Screen pixels per texture pixel. The dashboard card fits its cell.")
        defaultValue: 8
        minimum: 1
        maximum: 32
        unit: "×"
    }

    ToggleSetting {
        settingKey: "showTime"
        label: I18n.trFor("mcClock", "Show the time")
        description: I18n.trFor("mcClock", "The time as text under the clock")
        defaultValue: false
    }

    SelectionSetting {
        settingKey: "clockFormat"
        label: I18n.trFor("mcClock", "Time format")
        options: [
            {
                label: I18n.trFor("mcClock", "Like the shell"),
                value: "shell"
            },
            {
                label: I18n.trFor("mcClock", "24 hours"),
                value: "24h"
            },
            {
                label: I18n.trFor("mcClock", "12 hours"),
                value: "12h"
            }
        ]
        defaultValue: "shell"
    }
}
