import QtQuick
import QtTest

TestCase {
    id: test
    name: "Settings"; when: windowShown
    width: 100; height: 100; visible: true

    function test_clicks() {
        const component = Qt.createComponent("../qml/settings.qml")
        const win = createTemporaryObject(component, test)
        verify(win); tryVerify(() => win.contentItem.width > 0); wait(50)
        for (const [name, key, value] of [["format1", "twelveHour", "true"], ["format3", "showAmPm", "false"],
                                          ["size0", "size", "60"], ["brightness0", "brightness", "35"],
                                          ["color2", "hourColor", "#f0a040"], ["color0", "hourColor", ""],
                                          ["burnIn1", "burnIn", "strong"], ["wait3", "idleSeconds", "300"], ["wait0", "autostart", "false"], ["wait2", "autostart", "true"], ["format0", "twelveHour", "false"]]) {
            const item = findChild(win.contentItem, name)
            verify(item, name)
            mouseClick(item)
            compare(win.values[key], value)
        }
        compare(win.values.leadingZero, "true")
        compare(win.values.size, "60", "other choices are kept")
        const note = findChild(win.contentItem, "note")
        const tell = extra => win.values = Object.assign({}, win.values, extra)
        tell({ problem: "Install something." })
        compare(note.text, "Install something.", "says why it will not appear by itself")
        tell({ problem: "", tool: "Hypridle", limitSeconds: "300", limit: "locks" })
        compare(note.text, "Hypridle shows it after 2.5 min."); verify(!win.warns)
        mouseClick(findChild(win.contentItem, "wait3"))
        compare(note.text, "Your screen locks after 5 min, so choose a shorter time."); verify(win.warns)
        mouseClick(findChild(win.contentItem, "wait0"))
        verify(note.text.startsWith("Off"))
        mouseClick(findChild(win.contentItem, "preview"))
    }
}
