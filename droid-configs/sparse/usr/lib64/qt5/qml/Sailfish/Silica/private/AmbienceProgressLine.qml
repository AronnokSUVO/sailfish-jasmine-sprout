// The line of a loading bar, solid like the sliders instead of glowing.
// ProgressBar.qml uses it in place of a GlassItem, so it has the properties of one and keeps
// the empty margin at both ends that a glow needs. While the length of the work is unknown
// ("dashed"), a short piece glides to and fro.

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
    property bool dashed
    property real dashMargin
    property real dashLength
    property real dashOffset
    readonly property real defaultFalloffRadius: 0.15

    Item {
        id: groove

        readonly property real pieceWidth: Math.round(width * 0.3)
        readonly property real travel: Math.max(0, width - pieceWidth)

        x: Math.round(line.height / 2)
        width: Math.max(0, line.width - 2 * x)
        height: Math.round(Theme.paddingSmall * 0.75)
        anchors.verticalCenter: parent.verticalCenter

        // The movement reads its distance only when it starts
        onTravelChanged: if (glide.running) glide.restart()

        Rectangle {
            id: piece

            width: line.dashed ? groove.pieceWidth : groove.width
            height: parent.height
            radius: height / 2
            color: line.dimmed ? Theme.rgba(line.color, 0.3) : line.color
        }

        SequentialAnimation {
            id: glide

            running: line.dashed && line.visible && groove.travel > 0 && Qt.application.active
            loops: Animation.Infinite
            onRunningChanged: if (!running && !line.dashed) piece.x = 0

            XAnimator { target: piece; from: 0; to: groove.travel; duration: 1000; easing.type: Easing.InOutQuad }
            XAnimator { target: piece; from: groove.travel; to: 0; duration: 1000; easing.type: Easing.InOutQuad }
        }
    }
}
