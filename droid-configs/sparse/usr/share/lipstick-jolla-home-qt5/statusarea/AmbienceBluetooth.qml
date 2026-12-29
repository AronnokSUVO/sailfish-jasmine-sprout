// Bluetooth for the status bar: just the sign, in the line and height of the icons next
// to it. Like them it is an outline in the colour of the clock, filled with the
// ambience's highlight colour. Two dots beside it mean that a device is connected.

import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Lipstick 1.0

Item {
    id: bluetooth

    property color color: Theme.primaryColor
    readonly property bool connected: bluetoothStatus.connected
    readonly property color fill: Theme.highlightColor
    readonly property real line: Math.max(2, Math.round(Theme.pixelRatio * 1.5))

    width: sign.width
    height: Theme.iconSizeExtraSmall
    opacity: bluetoothStatus.connected || bluetoothStatus.enabled ? 1.0 : 0.0
    Behavior on opacity { FadeAnimation {} }

    BluetoothStatus { id: bluetoothStatus }

    onColorChanged: sign.requestPaint()
    onFillChanged: sign.requestPaint()
    onConnectedChanged: sign.requestPaint()

    Canvas {
        id: sign

        readonly property real dots: bluetooth.connected ? 3 * bluetooth.line : 0

        anchors.centerIn: parent
        // As high as the battery and the Wi-Fi icon
        height: 2 * Math.round(Theme.iconSizeExtraSmall * 0.43)
        width: 2 * Math.round(height * 0.36 + dots)
        onWidthChanged: requestPaint()

        onPaint: {
            var c = getContext("2d")
            var line = bluetooth.line
            var x = width / 2, y = height / 2
            var h = (height - line) / 2, w = (width - line) / 2 - dots
            c.clearRect(0, 0, width, height)
            c.lineWidth = line
            c.lineJoin = "round"
            c.lineCap = "round"

            // The two halves on the right hold the colour
            c.fillStyle = bluetooth.fill
            c.beginPath()
            c.moveTo(x, y - h)
            c.lineTo(x + w, y - h / 2)
            c.lineTo(x, y)
            c.lineTo(x + w, y + h / 2)
            c.lineTo(x, y + h)
            c.closePath()
            c.fill()

            c.strokeStyle = bluetooth.color
            c.beginPath()
            c.moveTo(x - w, y - h / 2)
            c.lineTo(x + w, y + h / 2)
            c.lineTo(x, y + h)
            c.lineTo(x, y - h)
            c.lineTo(x + w, y - h / 2)
            c.lineTo(x - w, y + h / 2)
            c.stroke()

            if (dots > 0) {
                var place = w + 2 * line
                c.beginPath()
                c.arc(x - place, y, line, 0, 2 * Math.PI)
                c.fill()
                c.beginPath()
                c.arc(x + place, y, line, 0, 2 * Math.PI)
                c.fill()
            }
        }
    }
}
