// For every other desktop, on Wayland or X11: a fullscreen window per screen.
import QtQuick
import QtQml

// Older Qt 6 versions only accept a window here, so this one stays hidden.
Window {
    id: app
    visible: false
    readonly property var settings: {
        const last = Qt.application.arguments[Qt.application.arguments.length - 1]
        return last.startsWith("{") ? JSON.parse(last) : {}
    }

    property Instantiator windows: Instantiator {
        model: Qt.application.screens
        delegate: Window {
            required property var modelData
            screen: modelData
            transientParent: null
            x: modelData.virtualX; y: modelData.virtualY
            width: modelData.width; height: modelData.height
            title: "Duskfold"
            color: "black"
            flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
            Component.onCompleted: { showFullScreen(); raise(); requestActivate() }

            Face {
                anchors.fill: parent
                settings: app.settings
                onDismissed: Qt.quit()
            }
        }
    }
}
