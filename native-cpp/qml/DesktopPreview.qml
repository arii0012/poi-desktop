import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property bool editMode: false
    property string selectedPath: ""
    function tr(ru,en) { return language === "ru" ? ru : en }
    function initials(name) {
        const words = name.trim().split(/\\s+/)
        return words.length > 1 ? (words[0][0] + words[1][0]).toUpperCase() : name.slice(0,2).toUpperCase()
    }
    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#0c1423"
        border.color: "#31445f"
        clip: true
        Rectangle {
            anchors.fill: parent
            opacity: 0.42
            gradient: Gradient {
                GradientStop { position: 0; color: "#1d3150" }
                GradientStop { position: 0.5; color: "#111b30" }
                GradientStop { position: 1; color: "#17142b" }
            }
        }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 3
                    Text { text: root.tr("ПРЕДПРОСМОТР РАБОЧЕГО СТОЛА ПК","PC DESKTOP PREVIEW"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
                    Text { text: root.tr("Так будет выглядеть твой компьютер","Your desktop, reimagined"); color: "#f2f6ff"; font.pixelSize: 22; font.bold: true }
                    Text { text: root.tr("Дважды нажми на ярлык, чтобы открыть приложение. Список берётся из меню «Пуск».","Double-click a shortcut to launch it. Apps are discovered from the Windows Start Menu."); color: "#9badc8"; font.pixelSize: 10 }
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: root.editMode ? root.tr("Готово","Done") : root.tr("Настроить значки","Configure icons")
                    onClicked: root.editMode = !root.editMode
                }
            }
            Item { Layout.fillWidth: true; Layout.fillHeight: true
                Rectangle {
                    id: monitor
                    width: Math.min(parent.width * 0.92, parent.height * 1.68)
                    height: Math.min(parent.height * 0.88, width * 0.62)
                    anchors.centerIn: parent
                    radius: 19
                    color: "#05080f"
                    border.width: 5
                    border.color: "#7c8da7"
                    transform: [
                        Rotation { origin.x: monitor.width/2; origin.y: monitor.height/2; axis.x: 1; axis.y: 0; axis.z: 0; angle: monitorMouse.containsMouse ? (monitorMouse.mouseY/monitor.height-0.5)*-3 : 0 },
                        Rotation { origin.x: monitor.width/2; origin.y: monitor.height/2; axis.x: 0; axis.y: 1; axis.z: 0; angle: monitorMouse.containsMouse ? (monitorMouse.mouseX/monitor.width-0.5)*4 : 0 }
                    ]
                    Behavior on scale { NumberAnimation { duration: 180 } }
                    Rectangle {
                        id: screen
                        anchors.fill: parent
                        anchors.margins: 7
                        radius: 12
                        clip: true
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#12294a" }
                            GradientStop { position: 0.55; color: "#1a2851" }
                            GradientStop { position: 1; color: "#351e49" }
                        }
                        Rectangle {
                            width: parent.width * 0.8; height: parent.height * 0.8
                            x: parent.width * 0.1; y: parent.height * 0.08
                            radius: width/2
                            color: root.accent
                            opacity: 0.13
                            scale: 1.1
                        }
                        Text {
                            anchors.left: parent.left; anchors.top: parent.top
                            anchors.margins: 17
                            text: Qt.formatDateTime(new Date(), "dddd, d MMMM")
                            color: "#eaf2ff"; font.pixelSize: 13; font.bold: true
                        }
                        Text {
                            anchors.right: parent.right; anchors.top: parent.top
                            anchors.margins: 17
                            text: Qt.formatTime(new Date(), "hh:mm")
                            color: "#f5f8ff"; font.pixelSize: 16; font.bold: true
                        }
                        GridView {
                            id: appGrid
                            anchors.left: parent.left; anchors.right: parent.right
                            anchors.top: parent.top; anchors.bottom: taskbar.top
                            anchors.margins: 16
                            anchors.topMargin: 56
                            cellWidth: 94; cellHeight: 90
                            clip: true
                            model: root.editMode ? systemIntegration.allDesktopApplications : systemIntegration.desktopApplications
                            delegate: Item {
                                required property var modelData
                                width: appGrid.cellWidth; height: appGrid.cellHeight
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 5
                                    width: 43; height: 43; radius: 13
                                    color: modelData.visible === false ? "#354052" : Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.22)
                                    border.color: modelData.visible === false ? "#526078" : root.accent
                                    Text { anchors.centerIn: parent; text: root.initials(modelData.name); color: "#f3f7ff"; font.pixelSize: 13; font.bold: true }
                                    Rectangle { anchors.right: parent.right; anchors.top: parent.top; width: 11; height: 11; radius: 6; color: "#79d7aa"; visible: modelData.visible === false && root.editMode }
                                }
                                Text {
                                    anchors.top: parent.top; anchors.topMargin: 54
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width-5
                                    text: modelData.name
                                    color: "#eef4ff"; font.pixelSize: 9
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onEntered: root.selectedPath = modelData.path
                                    onClicked: {
                                        if (root.editMode)
                                            systemIntegration.setDesktopApplicationVisible(modelData.path, !modelData.visible)
                                        else
                                            root.selectedPath = modelData.path
                                    }
                                    onDoubleClicked: if (!root.editMode) systemIntegration.launchDesktopApplication(modelData.path)
                                }
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: appGrid.count === 0
                                width: parent.width * 0.7
                                text: root.tr("Ярлыки не найдены. Добавь программы в меню «Пуск» или проверь настройки.","No Start Menu shortcuts found. Add shortcuts to Start Menu or check Windows settings.")
                                color: "#d0dbee"; font.pixelSize: 12; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
                            }
                        }
                        Rectangle {
                            id: taskbar
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                            height: 38
                            color: "#a20b1425"
                            Row {
                                anchors.centerIn: parent; spacing: 13
                                Text { text: "⊞"; color: root.accent; font.pixelSize: 20; font.bold: true }
                                Text { text: "⌕"; color: "#dbe6f8"; font.pixelSize: 17 }
                                Text { text: "◈"; color: "#dbe6f8"; font.pixelSize: 17 }
                                Text { text: "▣"; color: "#dbe6f8"; font.pixelSize: 17 }
                            }
                        }
                    }
                    MouseArea {
                        id: monitorMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                    }
                }
                Rectangle {
                    width: monitor.width * 0.22; height: 25
                    anchors.horizontalCenter: monitor.horizontalCenter
                    anchors.top: monitor.bottom
                    gradient: Gradient { GradientStop { position: 0; color: "#8b9bb3" } GradientStop { position: 1; color: "#35445a" } }
                    radius: 5
                }
                Rectangle {
                    width: monitor.width * 0.34; height: 12
                    anchors.horizontalCenter: monitor.horizontalCenter
                    anchors.top: monitor.bottom
                    anchors.topMargin: 21
                    radius: 6; color: "#64758d"
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: root.editMode ? root.tr("Нажимай на значки, чтобы скрыть или вернуть их на рабочий стол.","Click icons to hide or restore them on the desktop.") : root.tr("Это интерактивный макет ПК, а не отдельный виртуальный компьютер.","This is an interactive PC desktop mock-up, not a separate virtual machine."); color: "#91a4c0"; font.pixelSize: 10; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                Text { text: root.tr("Ярлыков: ","Shortcuts: ") + systemIntegration.desktopApplications.length; color: root.accent; font.pixelSize: 10; font.bold: true }
            }
        }
    }
}
