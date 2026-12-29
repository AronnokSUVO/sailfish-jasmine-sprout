// The sign of a switch, in place of the glowing dot: a small round button like those in the
// top menu. A faint circle while off; filled with the ambience's highlight colour and
// marked with a thin tick, in the line of Sailfish's icons, while on.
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
        id: button

        anchors.centerIn: parent
        width: 2 * Math.round(Theme.iconSizeExtraSmall * 0.62)
        height: width
        radius: width / 2
        color: Theme.rgba(sign.color, 0.1)
        border { width: Math.max(1, Math.round(sign.line * 0.7)); color: Theme.rgba(sign.color, 0.45) }
    }

    Rectangle {
        anchors.fill: button
        radius: width / 2
        color: sign.palette.highlightColor
        opacity: sign.on ? sign.brightness : 0.0
        scale: sign.on ? 1.0 : 0.7
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }

        // Tick of two strokes that meet at the bottom
        Item {
            id: tick

            readonly property real unit: button.width / 54

            x: 24 * unit
            y: 36 * unit

            Rectangle {
                x: -sign.line / 2
                y: -sign.line / 2
                width: 11 * tick.unit + sign.line
                height: sign.line
                radius: height / 2
                color: Theme.lightPrimaryColor
                antialiasing: true
                transform: Rotation { origin { x: sign.line / 2; y: sign.line / 2 } angle: -135 }
            }
            Rectangle {
                x: -sign.line / 2
                y: -sign.line / 2
                width: 22 * tick.unit + sign.line
                height: sign.line
                radius: height / 2
                color: Theme.lightPrimaryColor
                antialiasing: true
                transform: Rotation { origin { x: sign.line / 2; y: sign.line / 2 } angle: -49 }
            }
        }
    }
}
