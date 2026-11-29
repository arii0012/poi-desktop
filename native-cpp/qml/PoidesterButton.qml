import QtQuick
import QtQuick.Controls

Button {
    id: control
    property color accentColor: palette.highlight
    implicitHeight: 40
    implicitWidth: Math.max(92, contentItem.implicitWidth + leftPadding + rightPadding)
    leftPadding: 15
    rightPadding: 15
    topPadding: 9
    bottomPadding: 9
    hoverEnabled: true
    scale: down ? 0.975 : 1
    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
    background: Rectangle {
        radius: 12
        color: !control.enabled ? "#263246"
            : control.down ? Qt.darker(control.accentColor, 1.35)
            : control.checked || control.highlighted ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.25)
            : control.hovered ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.16)
            : Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.10)
        border.width: control.flat ? 0 : 1
        border.color: control.enabled ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, control.hovered ? 0.85 : 0.42) : "#344155"
        Behavior on color { ColorAnimation { duration: 130 } }
    }
    contentItem: Text {
        text: control.text
        font: control.font
        color: !control.enabled ? "#718098" : control.palette.buttonText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        maximumLineCount: 1
    }
}
