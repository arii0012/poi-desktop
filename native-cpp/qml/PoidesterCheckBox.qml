import QtQuick
import QtQuick.Controls

CheckBox {
    id: control
    property color accentColor: palette.highlight
    spacing: 9
    indicator: Rectangle {
        implicitWidth: 18
        implicitHeight: 18
        x: control.text ? (control.mirrored ? control.width - width : 0) : 0
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: 5
        color: control.checked ? control.accentColor : "#111c2e"
        border.width: 1
        border.color: control.checked ? control.accentColor : "#526784"
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 4
            rotation: -45
            color: "transparent"
            visible: control.checked
            border.color: "#ffffff"
            border.width: 1.8
            Rectangle { width: 2; height: 5; anchors.left: parent.left; anchors.bottom: parent.bottom; color: "white" }
            Rectangle { width: 8; height: 2; anchors.left: parent.left; anchors.bottom: parent.bottom; color: "white" }
        }
    }
    contentItem: Text {
        text: control.text
        font: control.font
        color: control.enabled ? "#dce7f8" : "#74839b"
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + control.spacing
        wrapMode: Text.WordWrap
    }
}
