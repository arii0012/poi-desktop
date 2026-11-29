import QtQuick
import QtQuick.Controls

Switch {
    id: control
    property color accentColor: palette.highlight
    spacing: 10
    indicator: Rectangle {
        implicitWidth: 38
        implicitHeight: 22
        x: control.mirrored ? control.width - width : 0
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: 11
        color: control.checked ? control.accentColor : "#293950"
        border.color: control.checked ? Qt.lighter(control.accentColor, 1.18) : "#526784"
        Rectangle {
            x: control.checked ? parent.width - width - 3 : 3
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            radius: 8
            color: "#f7faff"
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
    contentItem: Text {
        text: control.text
        font: control.font
        color: control.enabled ? "#dce7f8" : "#74839b"
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + control.spacing
    }
}
