import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color surface: root.panelFill
    property color borderColor: "#344a69"
    property real themeRadius: appSettings.theme === "liquid-glass" || appSettings.theme === "liquid" ? Math.max(22, appSettings.cornerRadius)
        : appSettings.theme === "black-aura" ? Math.max(10, appSettings.cornerRadius * 0.78)
        : appSettings.cornerRadius
    property color panelFill: appSettings.cardStyle === "solid" ? Qt.lighter(root.surface, 1.08)
        : appSettings.cardStyle === "outline" ? Qt.rgba(root.surface.r, root.surface.g, root.surface.b, 0.12)
        : Qt.rgba(root.surface.r, root.surface.g, root.surface.b, appSettings.surfaceOpacity)
    property real colorHue: 0.58
    property real colorSaturation: 0.72
    property real colorValue: 0.98
    property color previewAccent: Qt.hsva(colorHue, colorSaturation, colorValue, 1)
    function tr(ru, en) { return language === "ru" ? ru : en }
    function commitAccent() {
        appSettings.accentColor = previewAccent
        accentHex.text = previewAccent.toString().toUpperCase()
    }
    Component.onCompleted: {
        colorHue = appSettings.accentColor.hsvHue
        colorSaturation = appSettings.accentColor.hsvSaturation
        colorValue = appSettings.accentColor.hsvValue
        accentHex.text = appSettings.accentColor.toString().toUpperCase()
    }
    Connections {
        target: appSettings
        function onAppearanceChanged() {
            root.colorHue = appSettings.accentColor.hsvHue
            root.colorSaturation = appSettings.accentColor.hsvSaturation
            root.colorValue = appSettings.accentColor.hsvValue
            accentHex.text = appSettings.accentColor.toString().toUpperCase()
        }
    }

    Flickable {
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: studioColumn.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: PoidesterScrollBar { }

        ColumnLayout {
            id: studioColumn
            width: parent.width
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: root.tr("СТУДИЯ ВНЕШНЕГО ВИДА", "APPEARANCE STUDIO"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.7 }
                    Text { text: root.tr("Настрой интерфейс под себя", "Shape the interface your way"); color: "#f4f7ff"; font.pixelSize: 24; font.bold: true }
                    Text { text: root.tr("Изменения применяются сразу и сохраняются автоматически.", "Changes apply instantly and are saved automatically."); color: "#91a4c0"; font.pixelSize: 11; wrapMode: Text.WordWrap }
                }
                Rectangle {
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 112
                    visible: root.width > 700
                    radius: root.themeRadius
                    color: appSettings.theme === "black-aura" ? Qt.darker(root.surface, 1.28) : root.panelFill
                    border.color: root.borderColor
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Aa"; color: root.accent; font.pixelSize: 35; font.bold: true }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Масштаб " + Math.round(appSettings.interfaceScale * 100) + "%", "Scale " + Math.round(appSettings.interfaceScale * 100) + "%"); color: "#b7c7dc"; font.pixelSize: 10 }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 166
                radius: root.themeRadius + (appSettings.theme === "liquid-glass" ? 2 : 0)
                color: Qt.darker(root.surface, 1.12)
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("ЖИВОЙ ПРЕДПРОСМОТР", "LIVE PREVIEW"); color: "#8fa4c4"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.4 }
                        Item { Layout.fillWidth: true }
                        Text { text: root.tr("Пример карточки", "Sample card"); color: "#7185a3"; font.pixelSize: 9 }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: root.themeRadius
                        color: root.panelFill
                        border.color: root.accent
                        border.width: 1
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12
                            Rectangle {
                                width: 42; height: 42; radius: Math.max(8, appSettings.cornerRadius * 0.65)
                                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.2)
                                Text { anchors.centerIn: parent; text: "✦"; color: root.accent; font.pixelSize: 20 }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                Text { text: root.tr("Рабочее пространство", "Workspace"); color: "#f3f6ff"; font.pixelSize: 13 * appSettings.interfaceScale; font.bold: true }
                                Text { text: root.tr("Так будут выглядеть элементы интерфейса", "This is how interface elements will look"); color: "#9aabc4"; font.pixelSize: 10 * appSettings.interfaceScale; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            }
                            Rectangle {
                                Layout.preferredWidth: 72; Layout.preferredHeight: 32
                                radius: Math.max(6, appSettings.cornerRadius * 0.55)
                                color: root.accent
                                Text { anchors.centerIn: parent; text: "Apply"; color: "white"; font.pixelSize: 10; font.bold: true }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: width > 560 ? 478 : 620
                radius: 18
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 12
                    Text { text: root.tr("ТЕМА И АКЦЕНТ", "THEME & ACCENT"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: width > 620 ? 5 : 2
                        columnSpacing: 9; rowSpacing: 9
                        Repeater {
                            model: [
                                {id:"liquid-glass",name:"Liquid Glass",color:"#70d9ff"},
                                {id:"black-aura",name:"Black Aura",color:"#9b78ff"},
                                {id:"midnight",name:"Midnight",color:"#58b8e8"},
                                {id:"aurora",name:"Aurora",color:"#42cfa8"},
                                {id:"neon",name:"Neon",color:"#e17cff"},
                                {id:"minimal",name:"Minimal",color:"#c4d2e6"},
                                {id:"sunset",name:"Sunset",color:"#ff9a68"},
                                {id:"arctic",name:"Arctic",color:"#8bdcff"},
                                {id:"graphite",name:"Graphite",color:"#b7e36a"},
                                {id:"rose",name:"Rose",color:"#f08bb4"},
                                {id:"oceanic",name:"Oceanic",color:"#5fd7d0"}
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; height: 34; radius: 10
                                property bool selectedTheme: appSettings.theme === modelData.id || (modelData.id === "liquid-glass" && appSettings.theme === "liquid")
                                color: selectedTheme ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.2) : root.panelFill
                                border.width: selectedTheme ? 2 : 1
                                border.color: selectedTheme ? root.accent : root.borderColor
                                Text { anchors.centerIn: parent; text: modelData.name; color: "#e8effb"; font.pixelSize: 10; font.bold: parent.selectedTheme }
                                MouseArea { anchors.fill: parent; onClicked: {
                                    appSettings.theme = modelData.id
                                    appSettings.accentColor = modelData.color
                                    appSettings.cardStyle = modelData.id === "black-aura" ? "solid" : "glass"
                                    appSettings.surfaceOpacity = modelData.id === "liquid-glass" ? 0.82 : modelData.id === "black-aura" ? 0.96 : 0.90
                                    appSettings.cornerRadius = modelData.id === "liquid-glass" ? 24 : modelData.id === "black-aura" ? 12 : 18
                                    appSettings.navigationStyle = modelData.id === "black-aura" ? "gooey" : "glass"
                                    appSettings.uiDensity = modelData.id === "black-aura" ? "compact" : "comfortable"
                                } }
                            }
                        }
                    }
                    Text { text: root.tr("СВОЙ ЦВЕТ АКЦЕНТА", "CUSTOM ACCENT COLOR"); color: "#dce7f8"; font.pixelSize: 10; font.bold: true }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: width > 560 ? 2 : 1
                        columnSpacing: 14
                        rowSpacing: 12
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 250
                            Layout.preferredHeight: 126
                            radius: 12
                            clip: true
                            color: root.previewAccent
                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "#ffffff" }
                                    GradientStop { position: 1; color: Qt.rgba(1,1,1,0) }
                                }
                            }
                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0; color: Qt.rgba(0,0,0,0) }
                                    GradientStop { position: 1; color: "#000000" }
                                }
                            }
                            Rectangle {
                                x: root.colorSaturation * (parent.width - width) - width / 2
                                y: (1 - root.colorValue) * (parent.height - height) - height / 2
                                width: 14; height: 14; radius: 7
                                color: "transparent"; border.width: 2; border.color: "white"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPositionChanged: function(mouse) {
                                    root.colorSaturation = Math.max(0, Math.min(1, mouse.x / width))
                                    root.colorValue = 1 - Math.max(0, Math.min(1, mouse.y / height))
                                }
                                onPressed: function(mouse) {
                                    root.colorSaturation = Math.max(0, Math.min(1, mouse.x / width))
                                    root.colorValue = 1 - Math.max(0, Math.min(1, mouse.y / height))
                                }
                                onReleased: root.commitAccent()
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            spacing: 8
                            Text { text: root.tr("Оттенок", "Hue"); color: "#a9bad1"; font.pixelSize: 10 }
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 20
                                radius: 10
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#ff0000" }
                                    GradientStop { position: 0.17; color: "#ffff00" }
                                    GradientStop { position: 0.33; color: "#00ff00" }
                                    GradientStop { position: 0.50; color: "#00ffff" }
                                    GradientStop { position: 0.67; color: "#0000ff" }
                                    GradientStop { position: 0.83; color: "#ff00ff" }
                                    GradientStop { position: 1.0; color: "#ff0000" }
                                }
                                Rectangle { x: root.colorHue * (parent.width - width); y: -3; width: 8; height: 26; radius: 4; color: "white"; border.color: "#17243a"; border.width: 1 }
                                MouseArea {
                                    anchors.fill: parent
                                    onPositionChanged: function(mouse) { root.colorHue = Math.max(0, Math.min(1, mouse.x / width)) }
                                    onPressed: function(mouse) { root.colorHue = Math.max(0, Math.min(1, mouse.x / width)) }
                                    onReleased: root.commitAccent()
                                }
                            }
                            PoidesterTextField {
                                id: accentHex
                                Layout.fillWidth: true
                                placeholderText: "#70D9FF"
                                color: "#edf4ff"
                                selectByMouse: true
                                onAccepted: {
                                    const parsed = Qt.color(text)
                                    if (parsed.a > 0) appSettings.accentColor = parsed
                                }
                            }
                            PoidesterButton {
                                Layout.fillWidth: true
                                text: root.tr("Применить цвет", "Apply color")
                                onClicked: root.commitAccent()
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 126
                radius: 18
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 10
                    Text { text: root.tr("ПЛОТНОСТЬ ИНТЕРФЕЙСА", "INTERFACE DENSITY"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    Text { text: root.tr("Меняет высоту пунктов боковой панели.", "Changes the height of sidebar navigation items."); color: "#91a4c0"; font.pixelSize: 10 }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: [
                                {id:"compact",ru:"Компактно",en:"Compact",hint:"38 px"},
                                {id:"comfortable",ru:"Обычно",en:"Comfort",hint:"44 px"},
                                {id:"spacious",ru:"Свободно",en:"Spacious",hint:"50 px"}
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; Layout.preferredHeight: 42
                                radius: 10
                                color: appSettings.uiDensity === modelData.id ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.2) : "#17243a"
                                border.width: appSettings.uiDensity === modelData.id ? 2 : 1
                                border.color: appSettings.uiDensity === modelData.id ? root.accent : root.borderColor
                                Column {
                                    anchors.centerIn: parent; spacing: 2
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.language === "ru" ? modelData.ru : modelData.en; color: "#edf3ff"; font.pixelSize: 10; font.bold: true }
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.hint; color: "#91a4c0"; font.pixelSize: 8 }
                                }
                                MouseArea { anchors.fill: parent; onClicked: appSettings.uiDensity = modelData.id }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 128
                radius: 18
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 9
                    Text { text: root.tr("СТИЛЬ ПОВЕРХНОСТЕЙ", "SURFACE TREATMENT"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    Text { text: root.tr("Меняет оформление панелей и карточек во всём интерфейсе.", "Changes panels and cards throughout the interface."); color: "#91a4c0"; font.pixelSize: 10 }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 8
                        Repeater {
                            model: [
                                {id:"glass",ru:"Стекло",en:"Glass",hint:"Soft / translucent"},
                                {id:"solid",ru:"Плотный",en:"Solid",hint:"Opaque / bold"},
                                {id:"outline",ru:"Контур",en:"Outline",hint:"Thin / airy"}
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; Layout.preferredHeight: 48
                                radius: 11
                                color: appSettings.cardStyle === modelData.id ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.2) : "#17243a"
                                border.width: appSettings.cardStyle === modelData.id ? 2 : 1
                                border.color: appSettings.cardStyle === modelData.id ? root.accent : root.borderColor
                                Column {
                                    anchors.centerIn: parent; spacing: 2
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.language === "ru" ? modelData.ru : modelData.en; color: "#edf3ff"; font.pixelSize: 10; font.bold: true }
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.hint; color: "#91a4c0"; font.pixelSize: 8 }
                                }
                                MouseArea { anchors.fill: parent; onClicked: appSettings.cardStyle = modelData.id }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 112
                radius: 18
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 9
                    Text { text: root.tr("СТИЛЬ НАВИГАЦИИ", "NAVIGATION STYLE"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    Text { text: root.tr("Стеклянное меню, док, плавающие пилюли или gooey-переход.", "Glass menu, dock, floating pills or gooey transitions."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 7
                        Repeater {
                            model: [{id:"glass",label:"Glass"},{id:"dock",label:"Dock"},{id:"pill",label:"Pill"},{id:"gooey",label:"Gooey"}]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; Layout.preferredHeight: 34; radius: 12
                                color: appSettings.navigationStyle === modelData.id ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.25) : "#17243a"
                                border.color: appSettings.navigationStyle === modelData.id ? root.accent : root.borderColor
                                Text { anchors.centerIn: parent; text: modelData.label; color: "#edf3ff"; font.pixelSize: 10; font.bold: appSettings.navigationStyle === modelData.id }
                                MouseArea { anchors.fill: parent; onClicked: appSettings.navigationStyle = modelData.id }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 246
                radius: 18
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 12
                    Text { text: root.tr("ГЕОМЕТРИЯ И ПРОЗРАЧНОСТЬ", "GEOMETRY & TRANSPARENCY"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout { Layout.preferredWidth: 150; spacing: 2
                            Text { text: root.tr("Скругление", "Corner radius"); color: "#e3ecfa"; font.pixelSize: 11; font.bold: true }
                            Text { text: appSettings.cornerRadius + " px"; color: root.accent; font.pixelSize: 10 }
                        }
                        PoidesterSlider { Layout.fillWidth: true; from: 8; to: 30; stepSize: 1; value: appSettings.cornerRadius; onMoved: appSettings.cornerRadius = Math.round(value) }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout { Layout.preferredWidth: 150; spacing: 2
                            Text { text: root.tr("Прозрачность панелей", "Panel opacity"); color: "#e3ecfa"; font.pixelSize: 11; font.bold: true }
                            Text { text: Math.round(appSettings.surfaceOpacity * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                        }
                        PoidesterSlider { Layout.fillWidth: true; from: 0.55; to: 1.0; stepSize: 0.01; value: appSettings.surfaceOpacity; onMoved: appSettings.surfaceOpacity = value }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout { Layout.preferredWidth: 150; spacing: 2
                            Text { text: root.tr("Масштаб интерфейса", "Interface scale"); color: "#e3ecfa"; font.pixelSize: 11; font.bold: true }
                            Text { text: Math.round(appSettings.interfaceScale * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                        }
                        PoidesterSlider { Layout.fillWidth: true; from: 0.85; to: 1.15; stepSize: 0.01; value: appSettings.interfaceScale; onMoved: appSettings.interfaceScale = value }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Компактный", "Compact"); color: "#8094b1"; font.pixelSize: 9 }
                        Item { Layout.fillWidth: true }
                        Text { text: root.tr("Крупный", "Large"); color: "#8094b1"; font.pixelSize: 9 }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                PoidesterButton {
                    text: root.tr("Сбросить оформление", "Reset appearance")
                    onClicked: {
                        appSettings.theme = "liquid"
                        appSettings.accentColor = "#78a8ff"
                        appSettings.cornerRadius = 18
                        appSettings.surfaceOpacity = 0.82
                        appSettings.interfaceScale = 1.0
                        appSettings.uiDensity = "comfortable"
                        appSettings.cardStyle = "glass"
                    }
                }
            }
        }
    }
}
