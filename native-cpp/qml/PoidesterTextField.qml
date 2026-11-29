import QtQuick
import QtQuick.Controls

TextField {
    id: control
    property color accentColor: palette.highlight
    implicitHeight: 40
    leftPadding: 13
    rightPadding: 13
    topPadding: 8
    bottomPadding: 8
    color: "#edf4ff"
    placeholderTextColor: "#7185a3"
    selectionColor: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.45)
    selectedTextColor: "#ffffff"
    background: Rectangle {
        radius: 11
        color: control.enabled ? "#101a2b" : "#182337"
        border.width: control.activeFocus ? 1.5 : 1
        border.color: control.activeFocus ? control.accentColor : "#344a69"
        Behavior on border.color { ColorAnimation { duration: 140 } }
    }
}
