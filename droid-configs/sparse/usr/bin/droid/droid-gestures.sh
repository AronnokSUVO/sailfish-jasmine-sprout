#!/bin/sh
# Going back in a more familiar way, in all Sailfish apps:
# - a swipe from the left edge goes back while there is a page to go back to; it goes
#   home on an app's first page. The right edge always goes home, as before.
# - a short quick swipe is enough, except in dialogs, where input could get lost
# - pages move faster, and after a swipe they carry on at the speed of the finger
# - no glowing dot at the edge (PageStackGlassIndicator.qml)
#
# Changed copies lie over Sailfish's files, so the files themselves stay untouched. It is
# all or nothing: if an update changes a line that is needed here, all originals stay.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

silica=/usr/lib64/qt5/qml/Sailfish/Silica
stack=$silica/PageStack.qml
sign=$silica/private/PageStackGlassIndicator.qml
home=/usr/share/lipstick-jolla-home-qt5/compositor.qml
own=/usr/share/droid-gestures/PageStackGlassIndicator.qml
new=/run/droid-gestures

grep -q " $stack " /proc/mounts && exit 0

stop() {
    echo "$1; the gestures stay as they are" >&2
    rm -rf "$new"
    exit 1
}

for f in "$stack" "$sign" "$home" "$own"; do
    [ -f "$f" ] || stop "$f is missing"
done
rm -rf "$new"
mkdir -p "$new" || exit 1

# once FILE LINE: the line must be there exactly once
once() {
    [ "$(grep -cxF -- "$2" "$1")" = 1 ] || stop "$1 is not the expected one ($2)"
}

release='            } else if (_leftFlickDifference > _flickThreshold) {'
place='    property Item _incompleteSnapbackAnimationTarget'
normal='    property int _transitionDuration: 400'
duration='        var duration = _transitionDuration'
curve='        easing.type: Easing.InOutQuad'
pop='                    slideAnimation.duration = _calculateDuration(0, dragOffset, transitionLength)'
popcurve='                    slideAnimation.easing.type = transitionPartner.dragOffset === 0 ? Easing.InOutQuad : Easing.OutQuad'
left='                leftEnabled: !Desktop.startupWizardRunning'

once "$stack" "$release"
once "$stack" "$place"
once "$stack" "$normal"
once "$stack" "$duration"
once "$stack" "$curve"
once "$stack" "$pop"
once "$stack" "$popcurve"
once "$home" "$left"

awk -v release="$release" -v place="$place" -v normal="$normal" -v duration="$duration" \
    -v curve="$curve" -v pop="$pop" -v popcurve="$popcurve" '
    $0 == normal { print "    property int _transitionDuration: 270"; next }
    $0 == duration {
        print "        if (Math.abs(distance) < transitionLength / 2) {"
        print "            return 170"
        print "        }"
    }
    $0 == curve { print "        easing.type: Easing.OutCubic"; next }
    $0 == pop {
        print "                    slideAnimation.duration = transitionPartner.dragOffset === 0"
        print "                            ? _calculateDuration(0, dragOffset, transitionLength)"
        print "                            : _durationAfterDrag(dragOffset, transitionLength)"
        next
    }
    $0 == popcurve {
        print "                    slideAnimation.easing.type = transitionPartner.dragOffset === 0 ? Easing.InOutQuad : Easing.OutCubic"
        next
    }
    $0 == release { print "            } else if (_dragMeansBack()) {"; next }
    $0 == place {
        while ((getline line < "/dev/stdin") > 0) print line
        print ""
    }
    { print }
' "$stack" > "$new/PageStack.qml" <<'QML' || stop "PageStack.qml"
    // How fast the finger was just before it let go, in pixels per millisecond.
    // Below zero it was on its way back to the edge.
    property var _dragSamples: []
    property real _backDrag: _leftFlickDifference
    on_BackDragChanged: {
        if (!pressed || _backDrag <= 0) {
            _dragSamples = []
            return
        }
        var now = Date.now()
        _dragSamples.push({ "time": now, "drag": _backDrag })
        while (now - _dragSamples[0].time > 100) {
            _dragSamples.shift()
        }
    }

    function _dragSpeed() {
        var now = Date.now()
        var recent = _dragSamples.filter(function (sample) { return now - sample.time <= 100 })
        if (recent.length < 2) {
            return 0
        }
        var first = recent[0]
        var last = recent[recent.length - 1]
        return last.time > first.time ? (last.drag - first.drag) / (last.time - first.time) : 0
    }

    // In pixels per millisecond of a screen with pixel ratio 1
    property real _releaseSpeed
    // In dialogs the whole way, so that nothing typed gets lost
    readonly property real _backThreshold: _flickThreshold * (_dialogAtTop ? 1.0 : 0.75)

    function _dragMeansBack() {
        _releaseSpeed = _dragSpeed() / Theme.pixelRatio
        if (_leftFlickDifference > _backThreshold) {
            return _releaseSpeed > -0.2
        }
        return !_dialogAtTop && _leftFlickDifference > _flickThreshold * 0.28 && _releaseSpeed > 0.4
    }

    // The rest of the way at the speed of the finger, but never slow
    function _durationAfterDrag(distance, length) {
        var speed = Math.max(_releaseSpeed * Theme.pixelRatio, length / 240)
        return Math.max(130, Math.min(240, Math.abs(distance) / speed))
    }

    // Tells the home screen that a swipe from the left edge belongs to this window
    Item {
        property var stackWindow
        readonly property bool goesBack: root.backNavigation && root.horizontalNavigationStyle

        function update() {
            if (!stackWindow) {
                return
            }
            if (goesBack) {
                stackWindow.flags |= Qt.BypassWindowManagerHint
            } else if (stackWindow.flags & Qt.BypassWindowManagerHint) {
                stackWindow.flags &= ~Qt.BypassWindowManagerHint
            }
        }

        onGoesBackChanged: update()
        onWindowChanged: {
            stackWindow = window
            update()
        }
    }
QML

# 4 is Qt.BypassWindowManagerHint as the home screen sees it
awk -v left="$left" '
    { print }
    $0 == left {
        print "                             && !(appLayerItem.active && !root.deviceIsLocked"
        print "                                  && topmostWindow && topmostWindow.window && topmostWindow.window.surface"
        print "                                  && (topmostWindow.window.surface.windowFlags & 4))"
    }
' "$home" > "$new/compositor.qml" || stop "compositor.qml"

cp "$own" "$new/PageStackGlassIndicator.qml" || stop "PageStackGlassIndicator.qml"

# Only the expected number of lines may be new
more() {
    [ $(($(wc -l < "$new/$1") - $(wc -l < "$2"))) -eq "$3" ] || stop "$1 has an unexpected length"
}
more PageStack.qml "$stack" 74
more compositor.qml "$home" 3
chmod 755 "$new"
chmod 644 "$new"/*

mount --bind "$new/PageStack.qml" "$stack" &&
mount --bind "$new/PageStackGlassIndicator.qml" "$sign" &&
mount --bind "$new/compositor.qml" "$home" && exit 0

for f in "$stack" "$sign" "$home"; do
    umount "$f" 2>/dev/null
done
stop "Laying the files over the originals failed"
