import QtQuick
import QtQuick.Controls

ScrollBar {
    id: control
    width: 8
    padding: 2
    minimumSize: 0.045
    policy: ScrollBar.AsNeeded
    background: Rectangle {
        color: "transparent"
        radius: 4
    }
    contentItem: Rectangle {
        radius: 4
        color: control.pressed ? "#9abaff"
            : control.hovered ? "#6f9ee8"
            : "#49617f"
        opacity: control.active ? 0.9 : 0.42
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on color { ColorAnimation { duration: 130 } }
    }
}
