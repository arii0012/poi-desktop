import QtQuick
import QtQuick.Controls

ComboBox {
    id: control
    property color accentColor: palette.highlight
    implicitHeight: 40
    leftPadding: 12
    rightPadding: 34
    hoverEnabled: true
    delegate: ItemDelegate {
        id: itemDelegate
        required property int index
        width: control.width - 10
        height: 36
        highlighted: control.highlightedIndex === index
        contentItem: Text {
            text: control.textAt(itemDelegate.index)
            color: itemDelegate.highlighted ? "#ffffff" : "#c5d3e7"
            font.pixelSize: 11
            font.bold: itemDelegate.highlighted
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            radius: 8
            color: itemDelegate.highlighted ? Qt.rgba(control.accentColor.r, control.accentColor.g, control.accentColor.b, 0.22) : "transparent"
        }
    }
    indicator: Text {
        x: control.width - width - 13
        y: control.topPadding + (control.availableHeight - height) / 2
        text: control.popup.visible ? "⌃" : "⌄"
        color: control.accentColor
        font.pixelSize: 16
    }
    contentItem: Text {
        leftPadding: 0
        rightPadding: 4
        text: control.displayText
        color: "#edf4ff"
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: 11
        color: "#101a2b"
        border.width: control.activeFocus || control.popup.visible ? 1.5 : 1
        border.color: control.activeFocus || control.popup.visible ? control.accentColor : "#344a69"
    }
    popup: Popup {
        y: control.height + 4
        width: control.width
        implicitHeight: Math.min(contentItem.implicitHeight + 10, 280)
        padding: 5
        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            ScrollIndicator.vertical: ScrollIndicator { }
        }
        background: Rectangle {
            radius: 12
            color: "#101a2b"
            border.color: "#3a5273"
            border.width: 1
        }
    }
}
