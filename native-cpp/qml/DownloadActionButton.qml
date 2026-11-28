import QtQuick

Item {
    id: root
    property string label: "Download"
    property string successLabel: "Downloaded"
    property color accent: "#6d9cff"
    property bool success: false
    property bool busy: false
    signal clicked()
    implicitWidth: 168
    implicitHeight: 44

    Rectangle {
        id: plate
        anchors.fill: parent
        radius: 13
        color: mouse.containsMouse ? Qt.lighter(root.accent, 1.18) : Qt.darker(root.accent, 1.28)
        border.width: 1
        border.color: Qt.lighter(root.accent, 1.28)
        Behavior on color { ColorAnimation { duration: 180 } }
        Row {
            anchors.centerIn: parent
            spacing: 10
            Rectangle {
                width: 27
                height: 27
                radius: 9
                color: "#25ffffff"
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    anchors.centerIn: parent
                    text: root.busy ? "…" : root.success ? "✓" : "↓"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.success ? root.successLabel : root.label
                color: "white"
                font.pixelSize: 12
                font.bold: true
            }
        }
        scale: mouse.pressed ? 0.965 : mouse.containsMouse ? 1.025 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: !root.busy
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
