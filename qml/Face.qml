// The clock face, in plain Qt Quick so every desktop can show it.
import QtQuick

Rectangle {
    id: root

    property var settings: ({})
    signal dismissed()

    readonly property bool twelveHour: settings.twelveHour === "true"
    readonly property bool showDate: settings.showDate !== "false"
    readonly property string fontFamily: settings.font || "Adwaita Sans"
    readonly property color pageColor: settings.pageColor || "#0b0d12"
    readonly property color cardColor: settings.cardColor || "#1c212b"
    readonly property color hourColor: settings.hourColor || "#e9a15b"
    readonly property color minuteColor: settings.minuteColor || "#d5dae3"
    readonly property color quietColor: settings.quietColor || "#858d9c"

    property date now: new Date()
    readonly property string digits: Qt.formatDateTime(now, twelveHour ? "hh:mm AP" : "HH:mm")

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

    // Shift a little every minute so no pixel stays lit all night.
    readonly property int minute: now.getHours() * 60 + now.getMinutes()
    readonly property real cardW: Math.min(width * 0.17, height * 0.34)

    Column {
        x: (root.width - width) / 2 + Math.sin(root.minute * 0.7) * root.width * 0.02
        y: (root.height - height) / 2 + Math.cos(root.minute * 0.45) * root.height * 0.03
        spacing: root.cardW * 0.2

        Row {
            id: row
            spacing: root.cardW * 0.07
            Repeater {
                model: [0, 1, -1, 3, 4]
                Item {
                    id: slot
                    required property int modelData
                    width: modelData < 0 ? root.cardW * 0.2 : root.cardW
                    height: root.cardW * 1.6
                    Flap {
                        visible: slot.modelData >= 0
                        anchors.fill: parent
                        digit: slot.modelData < 0 ? "" : root.digits.charAt(slot.modelData)
                        ink: slot.modelData < 2 ? root.hourColor : root.minuteColor
                    }
                }
            }
        }

        // Fills from left to right over each minute.
        Rectangle {
            width: row.width; height: Math.max(2, root.cardW * 0.015); radius: height / 2
            color: root.cardColor
            Rectangle {
                width: parent.width * root.now.getSeconds() / 59
                height: parent.height; radius: parent.radius
                color: root.hourColor
            }
        }

        Text {
            visible: root.showDate
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, "dddd d MMMM") + (root.twelveHour ? "  ·  " + root.digits.slice(6) : "")
            color: root.quietColor
            font.family: root.fontFamily
            font.pixelSize: root.cardW * 0.14
        }
    }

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
