import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.DBus 2.0
import com.jolla.settings 1.0

// Android on/off in the top menu. Follows waydroid-session.service through systemd's signals, without polling.
SettingsToggle {
    id: root

    name: "Android"
    icon.source: "image://theme/icon-m-file-apk"

    checked: unit.activeState === "active" || unit.activeState === "activating"
    busy: unit.activeState === "deactivating"
    onToggled: manager.call(checked ? "StopUnit" : "StartUnit", ["waydroid-session.service", "replace"])

    DBusInterface {
        id: manager

        bus: DBus.SessionBus
        service: "org.freedesktop.systemd1"
        path: "/org/freedesktop/systemd1"
        iface: "org.freedesktop.systemd1.Manager"
        // systemd sends a unit's changes only if a program has asked for them
        Component.onCompleted: call("Subscribe", undefined)
    }

    DBusInterface {
        id: unit

        property string activeState

        bus: DBus.SessionBus
        service: "org.freedesktop.systemd1"
        path: "/org/freedesktop/systemd1/unit/waydroid_2dsession_2eservice"
        iface: "org.freedesktop.systemd1.Unit"
        propertiesEnabled: true
    }
}
