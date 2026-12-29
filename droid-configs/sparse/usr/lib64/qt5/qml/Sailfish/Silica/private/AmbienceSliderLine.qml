// The line of a slider, solid like the one in the top menu instead of glowing.
// Slider.qml uses it in place of a GlassItem, so it has the properties of one and keeps the
// empty margin at both ends that a glow needs.

import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: line

    property bool dimmed
    property color color: Theme.primaryColor
    property color backgroundColor: "transparent"
    property real brightness: 1.0
    property real radius
    property real falloffRadius
    property real ratio
    readonly property real defaultFalloffRadius: 0.15

    Rectangle {
        x: Theme.paddingMedium
        width: Math.max(0, parent.width - 2 * x)
        height: Math.round(Theme.paddingSmall * 0.75)
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2
        color: line.dimmed ? Theme.rgba(line.color, 0.3) : line.color
    }
}
