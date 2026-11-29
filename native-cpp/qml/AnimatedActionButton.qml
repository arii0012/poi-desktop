import QtQuick

Item {
    id: root
    property string text: "Work with us"
    property color accent: "#35105f"
    property color textColor: "#eadcff"
    property bool hovered: false
    signal clicked()
    implicitWidth: 190
    implicitHeight: 42
    scale: pressedArea.pressed ? 0.97 : 1.0
    Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
    Rectangle {
        anchors.fill: parent
        radius: height/2
        color: root.accent
        border.color: Qt.lighter(root.accent,1.35)
        border.width: 1
        clip: true
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.hovered ? parent.height * 1.65 : 0
            radius: parent.radius
            color: "#ffffff"
            opacity: 0.16
            Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        }
        Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.textColor
            font.pixelSize: 11
            font.bold: true
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            maximumLineCount: 1
        }
    }
    MouseArea {
        id: pressedArea
        anchors.fill: parent
        hoverEnabled: true
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.clicked()
    }
}