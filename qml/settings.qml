// The settings window. It prints the choice; the duskfold command saves it.
import QtQuick

Window {
    id: win
    property bool twelveHour: Qt.application.arguments[Qt.application.arguments.length - 1] === "true"
    visible: true
    title: "Duskfold Settings"
    width: 420; height: 200
    minimumWidth: width; maximumWidth: width; minimumHeight: height; maximumHeight: height
    color: "#0b0d12"

    function choose(value) { twelveHour = value; console.log("twelveHour=" + value) }

    Column {
        anchors.centerIn: parent
        spacing: 20
        focus: true
        Keys.onLeftPressed: win.choose(true)
        Keys.onRightPressed: win.choose(false)
        Keys.onEscapePressed: Qt.quit()
        Keys.onReturnPressed: Qt.quit()

        Text { text: "Clock format"; color: "#d5dae3"; font.pixelSize: 18 }
        Row {
            spacing: 12
            Repeater {
                model: [{ label: "12-hour", sample: "3:04 PM", value: true }, { label: "24-hour", sample: "15:04", value: false }]
                Rectangle {
                    id: option
                    required property var modelData
                    readonly property bool chosen: win.twelveHour === modelData.value
                    objectName: modelData.label
                    width: 170; height: 84; radius: 10
                    color: "#1c212b"
                    border.width: 2; border.color: chosen ? "#e9a15b" : "transparent"
                    Column {
                        anchors.centerIn: parent; spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: option.modelData.label; color: "#d5dae3"; font.pixelSize: 18; font.bold: true }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: option.modelData.sample; color: "#858d9c"; font.pixelSize: 14 }
                    }
                    MouseArea { anchors.fill: parent; onClicked: win.choose(option.modelData.value) }
                }
            }
        }
    }
}
