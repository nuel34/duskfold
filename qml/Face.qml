// The clock face, in plain Qt Quick so every desktop can show it.
import QtQuick

Rectangle {
    id: root

    property var settings: ({})
    property bool preview: false   // part of the settings window: ignore keys and mouse
    signal dismissed()

    readonly property bool twelveHour: settings.twelveHour === "true"
    // Unless chosen, only 24-hour time has a leading zero: 09:05, but 9:05 PM.
    readonly property bool leadingZero: settings.leadingZero ? settings.leadingZero === "true" : !twelveHour
    readonly property bool showAmPm: twelveHour && settings.showAmPm !== "false"
    readonly property real sizeFactor: percent(settings.size, 30)
    readonly property real brightness: percent(settings.brightness, 15)
    readonly property string fontFamily: settings.font || ownFont.name || "Adwaita Sans"
    readonly property color pageColor: settings.pageColor || "#000000"
    readonly property color cardColor: settings.cardColor || "#121213"
    readonly property color hourColor: settings.hourColor || "#e9a15b"
    readonly property color minuteColor: settings.minuteColor || "#d5dae3"
    readonly property color quietColor: settings.quietColor || "#8c8c90"

    // "80" becomes 0.8. Anything missing or odd means 100%.
    function percent(value, lowest) {
        const n = Number(value || 100)
        return isNaN(n) ? 1 : Math.max(lowest, Math.min(100, n)) / 100
    }

    property date now: new Date()
    // What each card says. AM or PM follows the hour after a space.
    readonly property string hours: {
        const h = twelveHour ? now.getHours() % 12 || 12 : now.getHours()
        return String(h).padStart(leadingZero ? 2 : 1, "0")
            + (showAmPm ? (now.getHours() < 12 ? " AM" : " PM") : "")
    }
    readonly property string minutes: String(now.getMinutes()).padStart(2, "0")

    color: pageColor

    // Wakes just after each second starts, so it never drifts.
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.now = new Date()
            interval = 1005 - root.now.getMilliseconds()
        }
    }

    // Comes with Duskfold, so the clock looks the same on every computer.
    FontLoader { id: ownFont; source: "fonts/texgyreheroscn-bold.otf" }

    // Measures the font, so any font fills the card and sits centered on the fold.
    TextMetrics {
        id: metrics
        font.family: root.fontFamily
        font.weight: Font.ExtraBold
        font.pixelSize: 100
        text: "00"
    }
    readonly property real digitHeight: Math.max(1, metrics.tightBoundingRect.height) / 100
    // As wide as 88% of the card, unless that makes the numbers too tall.
    readonly property real digitSize: Math.min(0.74 / digitHeight, 88 / Math.max(1, metrics.advanceWidth))
    // Wide fonts come out short, so those are drawn up to 25% taller. Narrow ones keep their shape.
    readonly property real stretch: Math.max(1, Math.min(1.25, 0.7 / (digitHeight * digitSize)))
    readonly property real digitMiddle: (metrics.tightBoundingRect.y + metrics.tightBoundingRect.height / 2) / 100

    // Half of a card: the top or the bottom of the same picture.
    component Half: Item {
        id: half
        property string label   // "15", or "3 PM"
        property color ink
        property bool upper: true
        property real shade: 0
        width: parent.width
        height: parent.height / 2
        y: upper ? 0 : height
        clip: true

        Rectangle {
            id: card
            width: half.width
            height: half.height * 2
            y: half.upper ? 0 : -half.height
            radius: width * 0.08
            // Each half is lit from above, like a smooth flap.
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.lighter(root.cardColor, 1.35) }
                GradientStop { position: 0.499; color: Qt.darker(root.cardColor, 1.25) }
                GradientStop { position: 0.501; color: root.cardColor }
                GradientStop { position: 1; color: Qt.darker(root.cardColor, 2) }
            }
            // Where the ink of this number is. Digits such as 1 have uneven space around them.
            TextMetrics { id: shape; font: digits.font; text: digits.text }
            Text {
                id: digits
                x: (card.width - shape.tightBoundingRect.width) / 2 - shape.tightBoundingRect.x
                y: card.height / 2 - baselineOffset - root.digitMiddle * font.pixelSize
                text: half.label.split(" ")[0]
                color: half.ink
                font.family: root.fontFamily
                font.weight: Font.ExtraBold
                font.pixelSize: Math.max(1, card.height * root.digitSize)
                // Qt's usual text drawing goes jagged at this size. Curves stay sharp, but need
                // Qt 6.7; older versions get the finest setting of the usual one.
                renderType: Text.CurveRendering ?? Text.QtRendering
                renderTypeQuality: Text.VeryHighRenderTypeQuality
                transform: Scale { origin.y: card.height / 2 - digits.y; yScale: root.stretch }
            }
            Text {
                x: card.width * 0.06
                y: card.height * 0.95 - height
                text: half.label.split(" ")[1] || ""
                color: root.quietColor
                font.family: root.fontFamily
                font.weight: Font.Bold
                font.pixelSize: Math.max(1, card.height * 0.06)
            }
            // The reflection: a faint sheen over the card and its number.
            Rectangle {
                anchors.fill: parent
                radius: card.radius
                gradient: Gradient {
                    GradientStop { position: 0; color: "#14ffffff" }
                    GradientStop { position: 0.34; color: "#06ffffff" }
                    GradientStop { position: 0.499; color: "#00ffffff" }
                    GradientStop { position: 0.501; color: "#0cffffff" }
                    GradientStop { position: 0.7; color: "#00ffffff" }
                }
            }
            Rectangle { anchors.fill: parent; radius: card.radius; color: root.pageColor; opacity: half.shade }
        }
    }

    // One card. The old top half falls to the fold, then the new bottom half lands.
    component Flap: Item {
        id: flap
        property string label
        property color ink
        property string from: label
        property string to: label
        property real turn: 180

        onLabelChanged: {
            if (to === "" || to === label) { from = to = label; return }
            from = to
            to = label
            fold.restart()
        }
        NumberAnimation {
            id: fold
            target: flap; property: "turn"
            from: 0; to: 180; duration: 650
            easing.type: Easing.InOutQuad
        }

        Half { label: flap.to; ink: flap.ink }
        Half { label: flap.turn < 180 ? flap.from : flap.to; ink: flap.ink; upper: false }
        Half {
            id: falling
            visible: flap.turn < 90
            label: flap.from; ink: flap.ink
            shade: flap.turn / 90 * 0.6
            layer.enabled: visible; layer.smooth: true
            // Squashing toward the fold looks like turning, without spilling onto the next card.
            transform: Scale { origin.y: falling.height; yScale: Math.abs(Math.cos(flap.turn * Math.PI / 180)) }
        }
        Half {
            id: landing
            visible: flap.turn >= 90 && flap.turn < 180
            label: flap.to; ink: flap.ink; upper: false
            shade: (180 - flap.turn) / 90 * 0.6
            layer.enabled: visible; layer.smooth: true
            // Squashing toward the fold looks like turning, without spilling onto the next card.
            transform: Scale { origin.y: 0; yScale: Math.abs(Math.cos(flap.turn * Math.PI / 180)) }
        }
        // The fold
        Rectangle {
            width: parent.width; height: Math.max(1, parent.height * 0.008)
            anchors.centerIn: parent
            color: root.pageColor
        }
    }

    // Open exactly centered, then creep around the center one pixel at a time, so nothing
    // burns in. On a 1080p screen that is up to about 10 pixels, too few to notice. Strong
    // protection goes up to about 70, nearly the width of a digit's strokes.
    readonly property bool strong: settings.burnIn === "strong"
    property date opened: new Date()
    readonly property real hoursPassed: Math.max(0, now.getTime() - opened.getTime()) / 3600000
    readonly property int driftX: Math.round(Math.sin(hoursPassed * Math.PI) * width * (strong ? 0.04 : 0.005))
    readonly property int driftY: Math.round(Math.sin(hoursPassed * Math.PI * 1.3) * height * (strong ? 0.06 : 0.01))
    readonly property bool stacked: height > width
    readonly property real cardW: sizeFactor * (stacked
        ? Math.min(width * 0.8, height * 0.4)
        : Math.min(width * 0.4, height * 0.78))

    // Hours and minutes: side by side, or stacked on a vertical screen.
    Grid {
        x: Math.round((root.width - width) / 2) + root.driftX
        y: Math.round((root.height - height) / 2) + root.driftY
        columns: root.stacked ? 1 : 2
        spacing: root.cardW * 0.07
        Flap { width: root.cardW; height: root.cardW; label: root.hours; ink: root.hourColor }
        Flap { width: root.cardW; height: root.cardW; label: root.minutes; ink: root.minuteColor }
    }

    // Dims everything, whatever the theme's colors are.
    Rectangle { anchors.fill: parent; color: "black"; opacity: 1 - root.brightness }

    // Any key, click, scroll, touch or real mouse movement closes it.
    Item { focus: !root.preview; Keys.onPressed: root.dismissed() }
    MouseArea {
        enabled: !root.preview; visible: enabled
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
