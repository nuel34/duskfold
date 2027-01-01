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
            verify((data.w - col.width) / 2 > data.w * 0.04)
            verify((data.h - col.height) / 2 > data.h * 0.06)
            compare(face.stacked, data.h > data.w)
        }
        function test_drift_is_gentle() {
            face.width = 3840; face.height = 2160
            const start = new Date(2026, 0, 2, 15, 0, 0).getTime()
            face.opened = face.now = new Date(start)
            compare(face.driftX, 0, "opens centered"); compare(face.driftY, 0, "opens centered")
            let last = null, low = 0, high = 0, biggest = 0
            for (let s = 0; s < 4 * 3600; s++) {
                face.now = new Date(start + s * 1000)
                if (last) biggest = Math.max(biggest, Math.abs(face.driftX - last[0]), Math.abs(face.driftY - last[1]))
                last = [face.driftX, face.driftY]
                low = Math.min(low, face.driftX); high = Math.max(high, face.driftX)
            }
            compare(biggest, 1, "never more than one pixel at a time")
            verify(low <= -19 && high >= 19, "still covers the whole range")
            face.settings = { burnIn: "strong" }
            face.now = new Date(start + 1800 * 1000)
            verify(face.driftX > 150, "strong protection goes further")
            face.now = new Date(start + 5400 * 1000); verify(face.driftX < -150)
            face.now = new Date(start); compare(face.driftX, 0, "and opens centered too")
        }
        function test_fonts() {
            compare(face.fontFamily, "TeX Gyre Heros Cn", "the included font loads")
            compare(face.stretch, 1, "and keeps its shape")
            face.settings = { font: "Adwaita Sans" }
            compare(face.fontFamily, "Adwaita Sans")
        }
        function test_preview_ignores_input() {
            face.preview = true
            keyClick(Qt.Key_A); mouseClick(face, 300, 300)
            compare(spy.count, 0)
        }
        function test_formats() {
            const at = (h, settings) => {
                face.now = new Date(2026, 0, 2, h, 4, 0)
                face.settings = settings
                return face.hours + ":" + face.minutes
            }
            compare(at(15, {}), "15:04")
            compare(at(9, {}), "09:04")
            compare(at(9, { leadingZero: "false" }), "9:04")
            compare(at(15, { twelveHour: "true" }), "3 PM:04")
            compare(at(0, { twelveHour: "true" }), "12 AM:04")
            compare(at(15, { twelveHour: "true", leadingZero: "true" }), "03 PM:04")
            compare(at(15, { twelveHour: "true", showAmPm: "false" }), "3:04")
        }
    }
}
