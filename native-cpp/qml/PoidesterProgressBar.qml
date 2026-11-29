import QtQuick
import QtQuick.Controls

ProgressBar {
    id: control
    implicitHeight: 7
    background: Rectangle {
        radius: 4
        color: "#293950"
    }
    contentItem: Item {
        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 4
            gradient: Gradient {
                GradientStop { position: 0; color: control.palette.highlight }
                GradientStop { position: 1; color: Qt.lighter(control.palette.highlight, 1.28) }
            }
        }
    }
}
