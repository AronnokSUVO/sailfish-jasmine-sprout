// Bluetooth for the status bar, drawn like the battery: the sign in the colour of the
// clock, inside an outline that fills with the ambience's highlight colour while a
// device is connected.

import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Lipstick 1.0

Item {
    id: bluetooth

    property color color: Theme.primaryColor
    readonly property bool connected: bluetoothStatus.connected
    readonly property real line: Math.max(2, Math.round(Theme.pixelRatio * 1.5))

    width: body.width
    height: Theme.iconSizeExtraSmall
    opacity: bluetoothStatus.connected || bluetoothStatus.enabled ? 1.0 : 0.0
    Behavior on opacity { FadeAnimation {} }

    BluetoothStatus { id: bluetoothStatus }

    onColorChanged: sign.requestPaint()

    Rectangle {
        id: body

        anchors.centerIn: parent
        height: 2 * Math.round(Theme.iconSizeExtraSmall * 0.37)
        width: 2 * Math.round(height * 0.4)
        radius: height * 0.32
        color: "transparent"
        border { width: bluetooth.line; color: bluetooth.color }

        Rectangle {
            visible: bluetooth.connected
            anchors { fill: parent; margins: bluetooth.line }
            radius: parent.radius - bluetooth.line
            color: Theme.highlightColor
            opacity: 0.6
        }

        Canvas {
            id: sign

            anchors.fill: parent
            onPaint: {
                var c = getContext("2d")
                var x = width / 2, y = height / 2
                var h = height * 0.29, w = h * 0.52
                c.clearRect(0, 0, width, height)
                c.beginPath()
                c.moveTo(x - w, y - h / 2)
                c.lineTo(x + w, y + h / 2)
                c.lineTo(x, y + h)
                c.lineTo(x, y - h)
                c.lineTo(x + w, y - h / 2)
                c.lineTo(x - w, y + h / 2)
                c.lineWidth = Math.max(1.5, bluetooth.line * 0.7)
                c.lineJoin = "round"
                c.lineCap = "round"
                c.strokeStyle = bluetooth.color
                c.stroke()
            }
        }
    }
}
