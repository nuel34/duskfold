// The settings window. It prints each choice; the duskfold command saves it.
import QtQuick

Window {
    id: win
    property var values: {
        const last = Qt.application.arguments[Qt.application.arguments.length - 1]
        const s = last.startsWith("{") ? JSON.parse(last) : {}
        return { twelveHour: s.twelveHour || "false", size: s.size || "100", brightness: s.brightness || "100" }
    }
    readonly property var rows: [
        { key: "twelveHour", title: "Clock format", options: [["12-hour", "true"], ["24-hour", "false"]] },
        { key: "size", title: "Size", options: [["Small", "60"], ["Medium", "80"], ["Large", "100"]] },
        { key: "brightness", title: "Brightness", options: [["Dim", "35"], ["Medium", "65"], ["Full", "100"]] }
    ]
    property int current: 0   // the row the arrow keys change; the last one is Preview

    visible: true
    title: "Duskfold Settings"
    width: 460; height: 390
    minimumWidth: width; maximumWidth: width; minimumHeight: height; maximumHeight: height
    color: "#0b0d12"

    function choose(key, value) {
        const next = Object.assign({}, values)
        next[key] = value
        values = next
        console.log(key + "=" + value)
    }
    function step(by) {
        if (current >= rows.length) return
        const row = rows[current]
        const at = row.options.findIndex(o => o[1] === values[row.key])
        const to = Math.max(0, Math.min(row.options.length - 1, at + by))
        if (to !== at) choose(row.key, row.options[to][1])
    }
    function preview() { console.log("preview") }

    Column {
        anchors.centerIn: parent
        width: 400
        spacing: 18
        focus: true
        Keys.onLeftPressed: win.step(-1)
        Keys.onRightPressed: win.step(1)
        Keys.onUpPressed: win.current = Math.max(0, win.current - 1)
        Keys.onDownPressed: win.current = Math.min(win.rows.length, win.current + 1)
        Keys.onReturnPressed: win.preview()
        Keys.onEscapePressed: Qt.quit()

        Repeater {
            model: win.rows
            Column {
                id: section
                required property var modelData
                required property int index
                width: parent.width
                spacing: 8
                Text {
                    text: section.modelData.title
                    color: win.current === section.index ? "#e9a15b" : "#d5dae3"
                    font.pixelSize: 15
                }
                Row {
                    spacing: 8
                    Repeater {
                        model: section.modelData.options
                        Rectangle {
                            id: option
                            required property var modelData
                            objectName: section.modelData.key + modelData[1]
                            width: (section.width - 8 * (section.modelData.options.length - 1)) / section.modelData.options.length
                            height: 46; radius: 8
                            color: "#1c212b"
                            border.width: 2
                            border.color: win.values[section.modelData.key] === modelData[1] ? "#e9a15b" : "transparent"
                            Text { anchors.centerIn: parent; text: option.modelData[0]; color: "#d5dae3"; font.pixelSize: 15 }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { win.current = section.index; win.choose(section.modelData.key, option.modelData[1]) }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            objectName: "preview"
            width: parent.width; height: 46; radius: 8
            color: "#e9a15b"
            border.width: 2; border.color: win.current === win.rows.length ? "#ffffff" : "transparent"
            Text { anchors.centerIn: parent; text: "Preview"; color: "#0b0d12"; font.pixelSize: 15; font.bold: true }
            MouseArea { anchors.fill: parent; onClicked: win.preview() }
        }
    }
}
