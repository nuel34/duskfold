// The clock face, in plain Qt Quick so every desktop can show it.
import QtQuick

Rectangle {
    id: root

    property var settings: ({})
    signal dismissed()

    readonly property bool twelveHour: settings.twelveHour === "true"
    readonly property real sizeFactor: percent(settings.size, 30)
    readonly property real brightness: percent(settings.brightness, 15)
    readonly property string fontFamily: settings.font || "Adwaita Sans"
    readonly property color pageColor: settings.pageColor || "#0b0d12"
    readonly property color cardColor: settings.cardColor || "#1c212b"
    readonly property color hourColor: settings.hourColor || "#e9a15b"
    readonly property color minuteColor: settings.minuteColor || "#d5dae3"
    readonly property color quietColor: settings.quietColor || "#858d9c"

    // "80" becomes 0.8. Anything missing or odd means 100%.
    function percent(value, lowest) {
        const n = Number(value || 100)
        return isNaN(n) ? 1 : Math.max(lowest, Math.min(100, n)) / 100
    }

    property date now: new Date()
    // Always five characters; a one-digit hour in 12-hour time leaves the first flap blank.
    readonly property string digits: twelveHour
        ? String(now.getHours() % 12 || 12).padStart(2, " ") + Qt.formatDateTime(now, ":mm")
        : Qt.formatDateTime(now, "HH:mm")

    color: pageColor

    // Wakes just after each second starts, so it never drifts.
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.now = new Date()
            interval = 1005 - root.now.getMilliseconds()
        }
    }

    // Half of a digit's card: the top or the bottom of the same picture.
    component Half: Item {
        id: half
        property string digit
        property color ink
        property bool upper: true
        property real shade: 0
        width: parent.width
        height: parent.height / 2
        y: upper ? 0 : height
        clip: true

        Rectangle {
            width: half.width
            height: half.height * 2
            y: half.upper ? 0 : -half.height
            radius: width * 0.09
            color: root.cardColor
            Text {
                anchors.centerIn: parent
                text: half.digit
                color: half.ink
                font.family: root.fontFamily
                font.weight: Font.Black
                font.pixelSize: parent.height * 0.72
            }
        }
        Rectangle { anchors.fill: parent; color: root.pageColor; opacity: half.shade }
    }

    // One digit. The old top half falls to the fold, then the new bottom half lands.
    component Flap: Item {
        id: flap
        property string digit
        property color ink
        property string from: digit
        property string to: digit
        property real turn: 180

        onDigitChanged: {
            if (to === "" || to === digit) { from = to = digit; return }
            from = to
            to = digit
            fold.restart()
        }
        NumberAnimation {
            id: fold
            target: flap; property: "turn"
            from: 0; to: 180; duration: 650
            easing.type: Easing.InOutQuad
        }

        Half { digit: flap.to; ink: flap.ink }
        Half { digit: flap.turn < 180 ? flap.from : flap.to; ink: flap.ink; upper: false }
        Half {
            id: falling
            visible: flap.turn < 90
            digit: flap.from; ink: flap.ink
            shade: flap.turn / 90 * 0.6
            layer.enabled: visible; layer.smooth: true
            // Squashing toward the fold looks like turning, without spilling onto the next digit.
            transform: Scale { origin.y: falling.height; yScale: Math.abs(Math.cos(flap.turn * Math.PI / 180)) }
        }
        Half {
            id: landing
            visible: flap.turn >= 90 && flap.turn < 180
            digit: flap.to; ink: flap.ink; upper: false
            shade: (180 - flap.turn) / 90 * 0.6
            layer.enabled: visible; layer.smooth: true
            // Squashing toward the fold looks like turning, without spilling onto the next digit.
            transform: Scale { origin.y: 0; yScale: Math.abs(Math.cos(flap.turn * Math.PI / 180)) }
        }
        // The fold
        Rectangle {
            width: parent.width; height: Math.max(2, parent.height * 0.008)
            anchors.centerIn: parent
            color: root.pageColor
        }
    }

    // Creep around so no pixel stays lit all night: one pixel at a time, a few
    // times a minute at most, over a loop of about two hours. Too slow to notice.
    readonly property real hoursPassed: now.getTime() / 3600000
    readonly property int driftX: Math.round(Math.sin(hoursPassed * Math.PI) * width * 0.02)
    readonly property int driftY: Math.round(Math.cos(hoursPassed * Math.PI * 1.3) * height * 0.03)
    readonly property bool stacked: height > width
    readonly property real cardW: sizeFactor * (stacked
        ? Math.min(width * 0.38, height * 0.22)
        : Math.min(width * 0.19, height * 0.45))

    Column {
        x: Math.round((root.width - width) / 2) + root.driftX
        y: Math.round((root.height - height) / 2) + root.driftY
        spacing: root.cardW * 0.1

        // Hours and minutes: side by side, or stacked on a vertical screen.
        Grid {
            id: row
            columns: root.stacked ? 1 : 2
            spacing: root.cardW * (root.stacked ? 0.2 : 0.34)
            Repeater {
                model: [0, 3]
                Row {
                    id: pair
                    required property int modelData
                    spacing: root.cardW * 0.07
                    Repeater {
                        model: 2
                        Flap {
                            required property int index
                            width: root.cardW; height: root.cardW * 1.6
                            digit: root.digits.charAt(pair.modelData + index)
                            ink: pair.modelData === 0 ? root.hourColor : root.minuteColor
                        }
                    }
                }
            }
        }

        Text {
            visible: root.twelveHour
            anchors.right: row.right
            text: root.now.getHours() < 12 ? "AM" : "PM"
            color: root.quietColor
            font.family: root.fontFamily
            font.weight: Font.Bold
            font.pixelSize: root.cardW * 0.14
        }
    }

    // Dims everything, whatever the theme's colors are.
    Rectangle { anchors.fill: parent; color: "black"; opacity: 1 - root.brightness }

    // Any key, click, scroll, touch or real mouse movement closes it.
    Item { focus: true; Keys.onPressed: root.dismissed() }
    MouseArea {
        property point start: Qt.point(-1, -1)
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        cursorShape: Qt.BlankCursor
        onPressed: root.dismissed()
        onWheel: root.dismissed()
        onPositionChanged: mouse => {
            if (start.x < 0) start = Qt.point(mouse.x, mouse.y)
            else if (Math.hypot(mouse.x - start.x, mouse.y - start.y) > 12) root.dismissed()
        }
    }
}
