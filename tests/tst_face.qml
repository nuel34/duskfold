// Run: qmltestrunner -input tests   (add QT_QPA_PLATFORM=offscreen for no window)
import QtQuick
import QtTest
import "../qml"

Item {
    width: 1280; height: 720

    Component { id: faceComponent; Face { width: 1280; height: 720 } }
    SignalSpy { id: spy; signalName: "dismissed" }

    TestCase {
        name: "Face"; when: windowShown
        property var face

        function init() {
            face = createTemporaryObject(faceComponent, parent)
            spy.target = face; spy.clear()
        }
        function test_key() { keyClick(Qt.Key_A); compare(spy.count, 1) }
        function test_click() { mouseClick(face, 300, 300); verify(spy.count >= 1) }
        function test_wheel() { mouseWheel(face, 300, 300, 0, 120); verify(spy.count >= 1) }
        function test_mouse() {
            mouseMove(face, 300, 300); mouseMove(face, 304, 300)
            compare(spy.count, 0, "a tiny nudge is ignored")
            mouseMove(face, 360, 300); verify(spy.count >= 1)
        }
        function test_formats() {
            face.now = new Date(2026, 0, 2, 15, 4, 0)
            compare(face.digits, "15:04")
            face.settings = { twelveHour: "true" }
            compare(face.digits, " 3:04")
            face.now = new Date(2026, 0, 2, 0, 4, 0)
            compare(face.digits, "12:04")
        }
    }
}
