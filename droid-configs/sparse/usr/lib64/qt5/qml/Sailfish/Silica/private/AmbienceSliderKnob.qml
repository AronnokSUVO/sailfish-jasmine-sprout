// The knob of a slider, solid like the one in the top menu instead of glowing.
// Slider.qml uses it in place of a GlassItem, so it has the size and the properties of one.

import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: knob

    property bool dimmed
    property color color: Theme.primaryColor
    property color backgroundColor: "transparent"
    property real brightness: 1.0
    property real radius
    property real falloffRadius
    property real ratio
    readonly property real defaultFalloffRadius: 0.15

    implicitWidth: Theme.itemSizeMedium
    implicitHeight: Theme.itemSizeMedium

    Rectangle {
        anchors.centerIn: parent
        width: Theme.iconSizeSmall
        height: width
        radius: width / 2
        color: knob.color
    }
}
