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
        for (const [name, key, value] of [["twelveHourtrue", "twelveHour", "true"], ["size60", "size", "60"],
                                          ["brightness35", "brightness", "35"], ["twelveHourfalse", "twelveHour", "false"]]) {
            const item = findChild(win.contentItem, name)
            verify(item, name)
            mouseClick(item)
            compare(win.values[key], value)
        }
        compare(win.values.size, "60", "other choices are kept")
        mouseClick(findChild(win.contentItem, "preview"))
    }
}
