// Battery for the status bar, in the colours of the current ambience:
// outline like the clock, charge in the ambience's highlight colour. The tip points
// left and the battery is as high as the Wi-Fi icon next to it.
// Nothing moves here all the time, so it costs no power while the screen is on.

import QtQuick 2.6
import Sailfish.Silica 1.0
import org.nemomobile.systemsettings 1.0
import Nemo.Mce 1.0

Item {
    id: battery

    property color color: Theme.primaryColor
    readonly property int charge: Math.max(0, Math.min(100, batteryStatus.chargePercentage))
    readonly property bool charging: batteryStatus.chargerStatus === BatteryStatus.Connected
    readonly property bool low: !charging && (batteryStatus.status === BatteryStatus.Low
                                              || batteryStatus.status === BatteryStatus.Empty)
    readonly property real line: Math.max(2, Math.round(Theme.pixelRatio * 1.5))

    width: body.x + body.width
    height: Theme.iconSizeExtraSmall

    BatteryStatus { id: batteryStatus }
    McePowerSaveMode { id: powerSave }

    Rectangle {
        id: body
        x: cap.width + Math.round(battery.line / 2)
        anchors.verticalCenter: parent.verticalCenter
        height: 2 * Math.round(Theme.iconSizeExtraSmall * 0.43)
        width: 2 * Math.round(height * 0.69)
        radius: height * 0.32
        color: "transparent"
        border { width: battery.line; color: battery.low ? Theme.errorColor : battery.color }
        opacity: powerSave.active ? 0.6 : 1.0

        Rectangle {
            readonly property real gap: 2 * battery.line
            readonly property real room: body.width - 2 * gap
            // Empties from the tip, like a real one
            x: body.width - gap - width
            y: gap
            height: body.height - 2 * gap
            // Never thinner than high at the start, so that the round ends stay round
            width: battery.charge === 0 ? 0 : Math.max(height * 0.5, Math.round(room * battery.charge / 100))
            radius: Math.min(width, height) * 0.25
            color: battery.low ? Theme.errorColor : Theme.highlightColor
        }
    }

    Rectangle {
        id: cap
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        width: battery.line
        height: Math.round(body.height * 0.36)
        radius: width / 2
        color: body.border.color
        opacity: body.opacity
    }

    Canvas {
        id: bolt
        visible: battery.charging
        anchors.centerIn: body
        height: Math.round(body.height * 1.1)
        width: Math.round(height * 0.7)
        onPaint: {
            var c = getContext("2d")
            c.clearRect(0, 0, width, height)
            c.beginPath()
            c.moveTo(width * 0.62, height * 0.06)
            c.lineTo(width * 0.14, height * 0.56)
            c.lineTo(width * 0.46, height * 0.56)
            c.lineTo(width * 0.38, height * 0.94)
            c.lineTo(width * 0.86, height * 0.44)
            c.lineTo(width * 0.54, height * 0.44)
            c.closePath()
            c.fillStyle = battery.color
            // The dark or light edge keeps the bolt readable on the charge
            c.strokeStyle = Theme.colorScheme === Theme.LightOnDark ? "black" : "white"
            c.lineWidth = battery.line
            c.lineJoin = "round"
            c.stroke()
            c.fill()
        }
        Connections {
            target: battery
            onColorChanged: bolt.requestPaint()
        }
    }
}
