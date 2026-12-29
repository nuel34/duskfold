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
        function test_percent() {
            compare(face.brightness, 1)
            face.settings = { size: "60", brightness: "junk" }
            compare(face.sizeFactor, 0.6); compare(face.brightness, 1)
            face.settings = { brightness: "0" }
            compare(face.brightness, 0.15, "never fully black")
        }
        function test_fits_data() {
            return [[1366, 768], [3840, 2160], [3440, 1440], [5120, 1440], [1280, 1024], [1080, 1920], [1440, 2560], [768, 1024], [1000, 1000]]
                .map(s => ({ tag: s.join("x"), w: s[0], h: s[1] }))
        }
        function test_fits(data) {
            face.settings = { twelveHour: "true" }
            face.width = data.w; face.height = data.h
            wait(20)
            const col = Array.from(face.children).find(c => c.spacing !== undefined)
            // Room left at the furthest point of the drift
            verify((data.w - col.width) / 2 > data.w * 0.02)
            verify((data.h - col.height) / 2 > data.h * 0.03)
            compare(face.stacked, data.h > data.w)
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
