import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property color value: "#6e9fff"
    property string language: "ru"
    property color surface: "#101a2b"
    property color borderColor: "#344a69"
    property color accent: "#78a8ff"
    property color textColor: "#eaf1ff"
    property color mutedColor: "#8194af"
    property real hue: 0.58
    property real saturation: 0.72
    property real brightness: 0.98
    property color previewColor: Qt.hsva(hue, saturation, brightness, 1)
    property color hueColor: Qt.hsva(hue, 1, 1, 1)
    signal colorPicked(color selectedColor)

    function tr(ru, en) { return language === "ru" ? ru : en }
    function syncFromValue() {
        var h = value.hsvHue
        hue = h < 0 ? 0 : h
        saturation = Math.max(0, value.hsvSaturation)
        brightness = Math.max(0, value.hsvValue)
        if (hexField) hexField.text = value.toString().toUpperCase()
    }
    function updateSV(x, y, w, h) {
        saturation = Math.max(0, Math.min(1, x / Math.max(1, w)))
        brightness = 1 - Math.max(0, Math.min(1, y / Math.max(1, h)))
    }
    function updateHue(x, w) {
        hue = Math.max(0, Math.min(1, x / Math.max(1, w)))
    }
    function commit() {
        colorPicked(previewColor)
        if (hexField) hexField.text = previewColor.toString().toUpperCase()
    }

    Component.onCompleted: syncFromValue()
    onValueChanged: syncFromValue()

    Rectangle {
        anchors.fill: parent
        radius: 15
        color: root.surface
        border.color: root.borderColor
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 9

        Text {
            text: root.tr("ВЫБОР ЦВЕТА", "COLOR PICKER")
            color: root.textColor
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 1.1
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: width > 470 ? 2 : 1
            columnSpacing: 14
            rowSpacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredHeight: 132
                radius: 10
                clip: true
                color: root.hueColor

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#ffffff" }
                        GradientStop { position: 1; color: "#00ffffff" }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#00000000" }
                        GradientStop { position: 1; color: "#ff000000" }
                    }
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, root.saturation * parent.width - width / 2))
                    y: Math.max(0, Math.min(parent.height - height, (1 - root.brightness) * parent.height - height / 2))
                    width: 15
                    height: 15
                    radius: 8
                    color: "transparent"
                    border.width: 2
                    border.color: "white"
                    Rectangle {
                        anchors.centerIn: parent
                        width: 5
                        height: 5
                        radius: 3
                        color: root.previewColor
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    preventStealing: true
                    onPressed: function(mouse) { root.updateSV(mouse.x, mouse.y, width, height) }
                    onPositionChanged: function(mouse) {
                        if (pressed) root.updateSV(mouse.x, mouse.y, width, height)
                    }
                    onReleased: root.commit()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                Text {
                    text: root.tr("ОТТЕНОК", "HUE")
                    color: root.mutedColor
                    font.pixelSize: 9
                    font.bold: true
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 18
                    radius: 9
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#ff0000" }
                        GradientStop { position: 0.17; color: "#ffff00" }
                        GradientStop { position: 0.33; color: "#00ff00" }
                        GradientStop { position: 0.50; color: "#00ffff" }
                        GradientStop { position: 0.67; color: "#0000ff" }
                        GradientStop { position: 0.83; color: "#ff00ff" }
                        GradientStop { position: 1.0; color: "#ff0000" }
                    }
                    Rectangle {
                        x: Math.max(0, Math.min(parent.width - width, root.hue * parent.width - width / 2))
                        y: -3
                        width: 9
                        height: 24
                        radius: 5
                        color: "white"
                        border.color: "#17243a"
                        border.width: 1
                    }
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true
                        onPressed: function(mouse) { root.updateHue(mouse.x, width) }
                        onPositionChanged: function(mouse) {
                            if (pressed) root.updateHue(mouse.x, width)
                        }
                        onReleased: root.commit()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Rectangle {
                        width: 34
                        height: 34
                        radius: 9
                        color: root.previewColor
                        border.color: "#ffffff66"
                    }
                    PoidesterTextField {
                        id: hexField
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        placeholderText: "#RRGGBB"
                        color: root.textColor
                        selectByMouse: true
                        font.pixelSize: 11
                        onAccepted: {
                            var parsed = Qt.color(text)
                            if (parsed.a > 0) root.colorPicked(parsed)
                            else root.syncFromValue()
                        }
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: root.tr("HEX · можно ввести код вручную", "HEX · enter a value manually")
                    color: root.mutedColor
                    font.pixelSize: 9
                    wrapMode: Text.WordWrap
                }
                PoidesterButton {
                    Layout.fillWidth: true
                    text: root.tr("Применить цвет", "Apply color")
                    palette.button: root.accent
                    palette.buttonText: "#ffffff"
                    onClicked: root.commit()
                }
            }
        }
    }
}