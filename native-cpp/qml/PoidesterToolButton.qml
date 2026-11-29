import QtQuick
import QtQuick.Controls

ToolButton {
    id: control
    property color accentColor: palette.highlight
    implicitWidth: 34
    implicitHeight: 34
    padding: 4
    hoverEnabled: true
    background: Rectangle {
        radius: 10
        color: control.down ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.3)
            : control.hovered ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.18)
            : "transparent"
        border.width: control.hovered ? 1 : 0
        border.color: Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.5)
        Behavior on color { ColorAnimation { duration: 130 } }
    }
    contentItem: Text {
        text: control.text
        color: control.palette.buttonText
        font: control.font
        font.pixelSize: 15
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
