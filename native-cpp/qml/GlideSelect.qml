import QtQuick

Item {
    id: root
    property var options: []
    property string value: ""
    property color accent: "#78a8ff"
    property string placeholder: "Choose an action"
    property bool expanded: false
    property int selectedIndex: {
        for (let i = 0; i < options.length; ++i)
            if (options[i].value === value) return i
        return -1
    }
    property string selectedLabel: selectedIndex >= 0 ? options[selectedIndex].label : placeholder
    signal selected(string value)
    implicitWidth: 250
    implicitHeight: expanded ? 48 + options.length * 38 : 44
    z: expanded ? 40 : 1

    Rectangle {
        id: trigger
        width: parent.width
        height: 42
        radius: 13
        color: "#17243a"
        border.color: root.expanded ? root.accent : "#344a69"
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.right: parent.right
            anchors.rightMargin: 38
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedLabel
            color: "#edf4ff"
            font.pixelSize: 11
            font.bold: true
            elide: Text.ElideRight
            maximumLineCount: 1
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 13
            anchors.verticalCenter: parent.verticalCenter
            text: root.expanded ? "⌃" : "⌄"
            color: root.accent
            font.pixelSize: 17
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    Rectangle {
        id: menu
        y: 48
        width: parent.width
        height: root.options.length * 38 + 8
        radius: 13
        color: "#101a2b"
        border.color: "#344a69"
        visible: root.expanded
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Rectangle {
            id: glide
            x: 5
            width: parent.width - 10
            height: 34
            radius: 9
            y: 4 + Math.max(0, root.selectedIndex) * 38
            color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.2)
            border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.38)
            Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        }
        Repeater {
            model: root.options
            delegate: Item {
                required property var modelData
                required property int index
                x: 5
                y: 4 + index * 38
                width: menu.width - 10
                height: 34
                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    color: root.selectedIndex === index ? "#ffffff" : "#b9c8df"
                    font.pixelSize: 11
                    font.bold: root.selectedIndex === index
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onEntered: glide.y = 4 + index * 38
                    onClicked: {
                        root.value = modelData.value
                        root.expanded = false
                        root.selected(modelData.value)
                    }
                }
            }
        }
    }
}
