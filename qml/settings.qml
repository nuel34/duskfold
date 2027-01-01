// The settings window. It prints each choice; the duskfold command saves it.
import QtQuick

Window {
    id: win
    // The command passes the settings, and how the clock appears by itself: whether it does
    // (autostart), what is missing for it (problem), the tool that starts it, and when that
    // tool locks the screen or turns it off (limitSeconds, limit).
    readonly property var args: Qt.application.arguments
    property var values: {
        const last = args[args.length - 1]
        const s = last.startsWith("{") ? JSON.parse(last) : {}
        const start = { twelveHour: "false", showAmPm: "true", size: "100", brightness: "100",
                        hourColor: "", minuteColor: "", font: "", idleSeconds: "150", burnIn: "normal", autostart: "false" }
        const v = Object.assign(start, s)
        if (!v.leadingZero) v.leadingZero = v.twelveHour === "true" ? "false" : "true"
        // The theme's own colors count as "nothing chosen".
        if (v.hourColor === v.themeHour && v.minuteColor === v.themeMinute) v.hourColor = v.minuteColor = ""
        return v
    }
    readonly property bool warns: values.autostart === "true" && (!!values.problem || tooLate)
    readonly property bool tooLate: Number(values.limitSeconds) > 0 && Number(values.idleSeconds) >= Number(values.limitSeconds)
    readonly property string note: {
        if (values.autostart !== "true") return "Off: it only appears when you open it."
        if (values.problem) return values.problem
        if (tooLate) return "Your screen " + values.limit + " after " + minutes(values.limitSeconds) + ", so choose a shorter time."
        return values.tool ? values.tool + " shows it after " + minutes(values.idleSeconds) + "." : " "
    }
    function minutes(secs) { return secs % 30 === 0 ? secs / 60 + " min" : secs + " seconds" }

    // What the clock at the top shows.
    readonly property var shown: Object.assign({}, values, {
        hourColor: values.hourColor || values.themeHour || "",
        minuteColor: values.minuteColor || values.themeMinute || ""
    })

    function clock(label, twelve, zero, ampm) {
        return { label: label, set: { twelveHour: twelve, leadingZero: zero, showAmPm: ampm } }
    }
    function one(key, label, value) { return { label: label, set: { [key]: value } } }
    function ink(label, color) { return { label: label, ink: color, set: { hourColor: color, minuteColor: color } } }
    readonly property var fonts: {
        const installed = Qt.fontFamilies()
        return ["Adwaita Sans", "Inter", "Roboto", "Helvetica Neue", "Cantarell", "Ubuntu", "Noto Sans", "Liberation Sans", "DejaVu Sans"]
            .filter(f => installed.includes(f)).slice(0, 3)
    }
    // Each option lists the settings it changes.
    readonly property var rows: [
        { key: "format", title: "Time format", options: [
            clock("21:05", "false", "true", "true"), clock("9:05 PM", "true", "false", "true"),
            clock("09:05 PM", "true", "true", "true"), clock("9:05", "true", "false", "false")] },
        { key: "size", title: "Size", options: [one("size", "Small", "60"), one("size", "Medium", "80"), one("size", "Large", "100")] },
        { key: "brightness", title: "Brightness", options: [
            one("brightness", "Dim", "35"), one("brightness", "Medium", "65"), one("brightness", "Full", "100")] },
        { key: "color", title: "Numbers", options: [
            { label: values.themeHour ? "Theme" : "Default", set: { hourColor: "", minuteColor: "" } },
            ink("Silver", "#d2d2d4"), ink("Amber", "#f0a040"), ink("Green", "#7fc8a9"), ink("Blue", "#7aa8e0"), ink("Red", "#e06c6c")] },
        { key: "font", title: "Font", options: [one("font", "Default", "")].concat(fonts.map(f => one("font", f, f))) },
        { key: "burnIn", title: "Burn-in protection", options: [
            one("burnIn", "Normal", "normal"), one("burnIn", "Strong, for OLED screens", "strong")] },
        { key: "wait", title: "Appears after", options: [one("autostart", "Off", "false")].concat(
            [["1 min", 60], ["2½ min", 150], ["5 min", 300], ["10 min", 600], ["15 min", 900]]
                .map(o => ({ label: o[0], set: { idleSeconds: String(o[1]), autostart: "true" } }))) }
    ]
    property int current: 0   // the row the arrow keys change; the last one is the button

    visible: true
    title: "Duskfold Settings"
    width: 660; height: 688
    minimumWidth: width; maximumWidth: width; minimumHeight: height; maximumHeight: height
    color: "#000000"

    function chosen(option) { return Object.keys(option.set).every(k => values[k] === option.set[k]) }
    function choose(option) {
        for (const key in option.set)
            // A new time goes out with "autostart", which is what applies it.
            if (values[key] !== option.set[key] || "autostart" in option.set) console.log(key + "=" + option.set[key])
        values = Object.assign({}, values, option.set)
    }
    function step(by) {
        if (current >= rows.length) return
        const options = rows[current].options
        const at = options.findIndex(chosen)
        const to = Math.max(0, Math.min(options.length - 1, at + by))
        if (to !== at) choose(options[to])
    }
    function preview() { console.log("preview") }

    Column {
        anchors.centerIn: parent
        width: 612
        spacing: 10
        focus: true
        Keys.onLeftPressed: win.step(-1)
        Keys.onRightPressed: win.step(1)
        Keys.onUpPressed: win.current = Math.max(0, win.current - 1)
        Keys.onDownPressed: win.current = Math.min(win.rows.length, win.current + 1)
        Keys.onReturnPressed: win.preview()
        Keys.onEscapePressed: Qt.quit()

        // The real clock, so every choice shows at once.
        Face { width: parent.width; height: 184; preview: true; settings: win.shown }

        Repeater {
            model: win.rows.length   // a number, so choosing something doesn't rebuild the rows
            Item {
                id: section
                required property int index
                readonly property var row: win.rows[index]
                width: parent.width; height: 42
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: section.row.title
                    color: win.current === section.index ? "#ffffff" : "#8c8c90"
                    font.pixelSize: 14
                }
                Row {
                    id: choices
                    x: 140; width: parent.width - x; height: parent.height
                    spacing: 6
                    Repeater {
                        model: section.row.options.length
                        Rectangle {
                            id: option
                            required property int index
                            readonly property var modelData: section.row.options[index]
                            readonly property int count: section.row.options.length
                            objectName: section.row.key + index
                            width: (choices.width - choices.spacing * (count - 1)) / count
                            height: choices.height; radius: 8
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#222225" }
                                GradientStop { position: 1; color: "#101011" }
                            }
                            border.width: win.chosen(modelData) ? 2 : 1
                            border.color: win.chosen(modelData) ? "#d2d2d4" : "#2a2a2d"
                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                                text: option.modelData.label
                                color: option.modelData.ink || "#d2d2d4"
                                font.pixelSize: 14
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { win.current = section.index; win.choose(option.modelData) }
                            }
                        }
                    }
                }
            }
        }

        Text {
            x: 140
            objectName: "note"
            text: win.note
            color: win.warns ? "#f0a040" : "#8c8c90"; font.pixelSize: 12
        }

        Rectangle {
            objectName: "preview"
            width: parent.width; height: 42; radius: 8
            color: "#d2d2d4"
            border.width: 2; border.color: win.current === win.rows.length ? "#ffffff" : "transparent"
            Text { anchors.centerIn: parent; text: "Show full screen"; color: "#000000"; font.pixelSize: 14; font.bold: true }
            MouseArea { anchors.fill: parent; onClicked: win.preview() }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Changes are saved automatically. Close this window when you're done."
            color: "#8c8c90"; font.pixelSize: 12
        }
    }
}
