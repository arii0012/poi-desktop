import QtQuick
import QtQuick.Controls

Slider {
    id: control
    property color accentColor: palette.highlight
    implicitHeight: 28
    padding: 8
    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: 5
        radius: 3
        color: "#293950"
        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 3
            color: control.accentColor
        }
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + (control.availableHeight - height) / 2
        width: 15
        height: 15
        radius: 8
        color: control.pressed ? "#ffffff" : "#eaf2ff"
        border.width: 3
        border.color: control.accentColor
        scale: control.pressed ? 1.12 : control.hovered ? 1.05 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }
    }
}
