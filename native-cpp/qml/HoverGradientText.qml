import QtQuick

Item {
    id: root
    property string text: "POIDESTER"
    property int fontSize: 14
    property bool hovered: false
    property real pointerX: 0
    property real phase: 0
    property real maxScale: 1.32
    implicitWidth: letters.implicitWidth
    implicitHeight: fontSize * 1.8
    Row {
        id: letters
        anchors.centerIn: parent
        spacing: 0
        Repeater {
            model: root.text.length
            delegate: Text {
                required property int index
                text: root.text.charAt(index)
                color: Qt.hsva((root.phase + index * 0.025) % 1, 0.56, 1.0, 1.0)
                font.pixelSize: root.fontSize
                font.bold: true
                font.letterSpacing: 1.5
                transformOrigin: Item.Bottom
                scale: root.hovered ? Math.max(1.0, root.maxScale - Math.abs(letters.x + x + width/2 - root.pointerX)/58) : 1.0
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                Behavior on color { ColorAnimation { duration: 260 } }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onPositionChanged: root.pointerX = mouse.x
    }
    Timer { interval: 45; repeat: true; running: root.visible; onTriggered: root.phase = (root.phase + 0.0025) % 1 }
}