// The sign of a switch, in place of the glowing dot: a small pill whose knob moves to the
// right and which fills with the ambience's highlight colour while the switch is on.
//
// TextSwitch.qml and Switch.qml use it in place of their GlassItem, so it has the size and
// the properties of one. What only a glow needs is accepted and left aside.

import QtQuick 2.6
import Sailfish.Silica 1.0

SilicaItem {
    id: sign

    property bool dimmed: true
    property color color: Theme.primaryColor
    property color backgroundColor: "transparent"
    // Swings while the switch is busy
    property real brightness: 1.0
    property real radius
    property real falloffRadius
    property real ratio
    readonly property real defaultFalloffRadius: 0.15

    readonly property bool on: !dimmed
    readonly property real line: Math.max(2, Math.round(Theme.pixelRatio * 1.5))

    implicitWidth: Theme.itemSizeMedium
    implicitHeight: Theme.itemSizeMedium

    Rectangle {
        id: track

        anchors.centerIn: parent
        height: 2 * Math.round(Theme.iconSizeExtraSmall * 0.48)
        width: 2 * Math.round(height * 0.9)
        radius: height / 2
        color: sign.on ? sign.palette.highlightColor : "transparent"
        border {
            width: sign.line
            color: sign.on ? sign.palette.highlightColor : Theme.rgba(sign.color, 0.6)
        }
        Behavior on color { ColorAnimation { duration: 140 } }

        Rectangle {
            readonly property real gap: 2 * sign.line

            anchors.verticalCenter: parent.verticalCenter
            height: parent.height - 2 * gap
            width: height
            radius: height / 2
            // A little smaller while off
            scale: sign.on ? 1.0 : 0.85
            x: sign.on ? parent.width - width - gap : gap
            color: sign.on ? Theme.lightPrimaryColor : Theme.rgba(sign.color, 0.6)
            opacity: sign.brightness

            Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }
            Behavior on scale { NumberAnimation { duration: 140 } }
        }
    }
}
