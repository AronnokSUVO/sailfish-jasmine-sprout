// Wi-Fi for the status bar, drawn like the battery next to it: an outline in the
// colour of the clock, filled from the bottom with the ambience's highlight colour,
// as far as the signal reaches. Painted only when something changes.

import QtQuick 2.6
import Sailfish.Silica 1.0
import Connman 0.2
import org.nemomobile.lipstick 0.1
import com.jolla.lipstick 0.1

Item {
    id: wifi

    property color color: Theme.primaryColor
    property bool updatesEnabled: true
    // Mobile data and the shared connection keep Sailfish's own icons
    readonly property bool shown: wlanStatus.enabled && !tethering.enabled
                                  && (wlanStatus.connected || !mobileDataStatus.connected)
    readonly property bool connecting: !wlanStatus.connected && networkManager.connectingWifi
    readonly property int strength: networkManager.connectedWifi ? networkManager.connectedWifi.strength : 0
    // The same steps as Sailfish's own icon
    readonly property int level: connecting ? connectingLevel
                                            : !wlanStatus.connected ? 0
                                            : strength >= 59 ? 4 : strength >= 55 ? 3 : strength >= 50 ? 2 : 1
    property int connectingLevel
    readonly property real line: Math.max(2, Math.round(Theme.pixelRatio * 1.5))
    readonly property color fill: Theme.highlightColor

    width: canvas.width
    height: Theme.iconSizeExtraSmall
    visible: shown
    opacity: wlanStatus.connected || connecting ? 1.0 : 0.6

    TetheringStatus { id: tethering }
    WlanStatus { id: wlanStatus }
    MobileDataStatus { id: mobileDataStatus }
    NetworkManager { id: networkManager }

    Timer {
        interval: 250
        repeat: true
        running: wifi.connecting && wifi.visible && wifi.updatesEnabled
        onTriggered: wifi.connectingLevel = (wifi.connectingLevel + 1) % 5
    }

    onColorChanged: canvas.requestPaint()
    onFillChanged: canvas.requestPaint()
    onLevelChanged: canvas.requestPaint()

    Canvas {
        id: canvas

        anchors.centerIn: parent
        width: 2 * Math.round(height * 0.64)
        // As high as the battery
        height: 2 * Math.round(Theme.iconSizeExtraSmall * 0.43)

        function fan(c, x, y, radius) {
            var half = Math.PI * 0.255
            c.beginPath()
            c.moveTo(x, y)
            c.arc(x, y, radius, -Math.PI / 2 - half, -Math.PI / 2 + half, false)
            c.closePath()
        }

        onPaint: {
            var c = getContext("2d")
            var line = wifi.line
            var round = line * 2      // rounds the corners like those of the battery
            var x = width / 2
            c.clearRect(0, 0, width, height)
            c.lineJoin = "round"

            // Outline: a wide rounded fan with a smaller one cut out of it
            var y = height - round
            var radius = height - 2 * round
            c.lineWidth = 2 * round
            c.fillStyle = wifi.color
            c.strokeStyle = wifi.color
            fan(c, x, y, radius)
            c.fill()
            c.stroke()
            c.globalCompositeOperation = "destination-out"
            c.lineWidth = 2 * (round - line)
            c.fill()
            c.stroke()
            c.globalCompositeOperation = "source-over"

            // Signal, with the same gap to the outline as in the battery
            if (wifi.level > 0) {
                c.fillStyle = wifi.fill
                fan(c, x, y - line * 0.3, radius * [0, 0.45, 0.65, 0.82, 1][wifi.level])
                c.fill()
            }
        }
    }
}
