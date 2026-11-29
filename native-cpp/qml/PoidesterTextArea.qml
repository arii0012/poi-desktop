import QtQuick
import QtQuick.Controls

TextArea {
    id: control
    property color accentColor: palette.highlight
    implicitWidth: 180
    implicitHeight: 96
    padding: 12
    color: "#eaf1ff"
    placeholderTextColor: "#7185a3"
    selectionColor: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.42)
    selectedTextColor: "#ffffff"
    selectByMouse: true
    background: Rectangle {
        radius: 11
        color: "#101a2b"
        border.width: control.activeFocus ? 1.5 : 1
        border.color: control.activeFocus ? control.accentColor : "#344a69"
        Behavior on border.color { ColorAnimation { duration: 140 } }
    }
}
