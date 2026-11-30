import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property int cornerRadius: 18
    property bool editMode: false
    property bool orbitMode: false
    property real orbitPhase: 0
    property string selectedPath: ""
    property string selectedName: ""
    property bool selectedShortcutOnDesktop: false
    property string shortcutStatus: ""
    Timer { interval: 34; repeat: true; running: root.visible && root.orbitMode; onTriggered: root.orbitPhase = (root.orbitPhase + 0.8) % 360 }
    function tr(ru,en) { return language === "ru" ? ru : en }
    function initials(name) {
        const words = name.trim().split(/\s+/)
        return words.length > 1 ? (words[0][0] + words[1][0]).toUpperCase() : name.slice(0,2).toUpperCase()
    }
    Rectangle {
        anchors.fill: parent; radius: root.cornerRadius + 4; color: Qt.darker(root.surface, 1.28); border.color: root.borderColor; clip: true
        Rectangle { anchors.fill: parent; opacity: 0.42; gradient: Gradient { GradientStop { position: 0; color: Qt.lighter(root.surface, 1.24) } GradientStop { position: 0.55; color: Qt.darker(root.surface, 1.08) } GradientStop { position: 1; color: Qt.darker(root.surface, 1.22) } } }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 14
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 3
                    Text { text: root.tr("ПРЕДПРОСМОТР РАБОЧЕГО СТОЛА ПК","PC DESKTOP PREVIEW"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
                    Text { text: root.tr("Так будет выглядеть твой компьютер","Your desktop, reimagined"); color: "#f2f6ff"; font.pixelSize: 22; font.bold: true }
                    Text { text: root.tr("Дважды нажми на ярлык, чтобы открыть приложение. Список берётся из меню «Пуск».","Double-click a shortcut to launch it. Apps are discovered from the Windows Start Menu."); color: "#9badc8"; font.pixelSize: 10 }
                }
                Item { Layout.fillWidth: true }
                PoidesterButton { text: root.orbitMode ? root.tr("Сетка","Grid") : root.tr("Орбита 3D","3D orbit"); onClicked: root.orbitMode = !root.orbitMode }
                PoidesterButton { text: root.editMode ? root.tr("Готово","Done") : root.tr("Настроить значки","Configure icons"); onClicked: root.editMode = !root.editMode }
            }
            Item {
                Layout.fillWidth: true; Layout.fillHeight: true
                Rectangle {
                    id: monitor
                    width: Math.min(parent.width * 0.92, parent.height * 1.68)
                    height: Math.min(parent.height * 0.88, width * 0.62)
                    anchors.centerIn: parent
                    radius: 19; color: "#05080f"; border.width: 5; border.color: "#7c8da7"
                    transform: [
                        Rotation { origin.x: monitor.width/2; origin.y: monitor.height/2; axis.x: 1; axis.y: 0; axis.z: 0; angle: monitorMouse.containsMouse ? (monitorMouse.mouseY/monitor.height-0.5)*-3 : 0 },
                        Rotation { origin.x: monitor.width/2; origin.y: monitor.height/2; axis.x: 0; axis.y: 1; axis.z: 0; angle: monitorMouse.containsMouse ? (monitorMouse.mouseX/monitor.width-0.5)*4 : 0 }
                    ]
                    Rectangle {
                        id: screen
                        anchors.fill: parent; anchors.margins: 7; radius: 12; clip: true
                        gradient: Gradient { GradientStop { position: 0; color: "#12294a" } GradientStop { position: 0.55; color: "#1a2851" } GradientStop { position: 1; color: "#351e49" } }
                        Rectangle { width: parent.width*0.8; height: parent.height*0.8; x: parent.width*0.1; y: parent.height*0.08; radius: width/2; color: root.accent; opacity: 0.13 }
                        Text { anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 17; text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: "#eaf2ff"; font.pixelSize: 13; font.bold: true }
                        Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 17; text: Qt.formatTime(new Date(), "hh:mm"); color: "#f5f8ff"; font.pixelSize: 16; font.bold: true }
                        GridView {
                            id: appGrid
                            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: taskbar.top
                            anchors.margins: 16; anchors.topMargin: 56; cellWidth: 94; cellHeight: 90; clip: true
                            visible: !root.orbitMode
                            model: root.editMode ? systemIntegration.allDesktopApplications : systemIntegration.desktopApplications
                            delegate: Item {
                                required property var modelData
                                width: appGrid.cellWidth; height: appGrid.cellHeight
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 43; height: 43; radius: 13
                                    color: modelData.visible === false ? "#354052" : Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.22)
                                    border.color: modelData.visible === false ? "#526078" : root.accent
                                    Text { anchors.centerIn: parent; text: root.initials(modelData.name); color: "#f3f7ff"; font.pixelSize: 13; font.bold: true }
                                    Rectangle { anchors.right: parent.right; anchors.top: parent.top; width: 11; height: 11; radius: 6; color: "#79d7aa"; visible: modelData.visible === false && root.editMode }
                                }
                                Text { anchors.top: parent.top; anchors.topMargin: 54; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width-5; text: modelData.name; color: "#eef4ff"; font.pixelSize: 9; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
                                MouseArea {
                                    anchors.fill: parent; hoverEnabled: true
                                    onEntered: { root.selectedPath = modelData.path; root.selectedName = modelData.name; root.selectedShortcutOnDesktop = modelData.onDesktop }
                                    onClicked: {
                                        if (root.editMode) systemIntegration.setDesktopApplicationVisible(modelData.path, !modelData.visible)
                                        else { root.selectedPath = modelData.path; root.selectedName = modelData.name; root.selectedShortcutOnDesktop = modelData.onDesktop }
                                    }
                                    onDoubleClicked: if (!root.editMode) systemIntegration.launchDesktopApplication(modelData.path)
                                }
                            }
                        Text {
                                anchors.centerIn: parent; visible: appGrid.count === 0 && !root.orbitMode; width: parent.width*0.7
                                text: root.tr("Ярлыки не найдены. Добавь программы в меню «Пуск» или проверь настройки.","No Start Menu shortcuts found. Add shortcuts to Start Menu or check Windows settings.")
                                color: "#d0dbee"; font.pixelSize: 12; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
                            }
                        }
                        Repeater {
                            model: root.orbitMode ? (root.editMode ? systemIntegration.allDesktopApplications : systemIntegration.desktopApplications).slice(0,8) : []
                            delegate: Item {
                                required property var modelData
                                required property int index
                                width: 58; height: 66
                                x: screen.width/2 + Math.cos((root.orbitPhase + index*45) * Math.PI/180) * screen.width*0.31 - width/2
                                y: screen.height/2 + Math.sin((root.orbitPhase + index*45) * Math.PI/180) * screen.height*0.27 - height/2
                                z: Math.round(y)
                                scale: 0.82 + (Math.sin((root.orbitPhase + index*45) * Math.PI/180)+1)*0.12
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 42; height: 42; radius: 14
                                    color: modelData.visible === false ? "#354052" : Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.28)
                                    border.color: root.accent
                                    Text { anchors.centerIn: parent; text: root.initials(modelData.name); color: "#f3f7ff"; font.pixelSize: 12; font.bold: true }
                                }
                                Text { anchors.top: parent.top; anchors.topMargin: 45; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width; text: modelData.name; color: "#f0f5ff"; font.pixelSize: 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (root.editMode) systemIntegration.setDesktopApplicationVisible(modelData.path, !modelData.visible)
                                        else {
                                            root.selectedPath = modelData.path
                                            root.selectedName = modelData.name
                                            root.selectedShortcutOnDesktop = modelData.onDesktop
                                        }
                                    }
                                    onDoubleClicked: if (!root.editMode) systemIntegration.launchDesktopApplication(modelData.path)
                                }
                            }
                        }
                        Rectangle {
                            id: taskbar
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                            height: 38; color: "#a20b1425"
                            Row { anchors.centerIn: parent; spacing: 13
                                Text { text: "⊞"; color: root.accent; font.pixelSize: 20; font.bold: true }
                                Text { text: "⌕"; color: "#dbe6f8"; font.pixelSize: 17 }
                                Text { text: "◈"; color: "#dbe6f8"; font.pixelSize: 17 }
                                Text { text: "▣"; color: "#dbe6f8"; font.pixelSize: 17 }
                            }
                        }
                    }
                    MouseArea { id: monitorMouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton }
                }
                Rectangle {
                    width: monitor.width*0.22; height: 25
                    anchors.horizontalCenter: monitor.horizontalCenter
                    anchors.top: monitor.bottom
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#8b9bb3" }
                        GradientStop { position: 1; color: "#35445a" }
                    }
                    radius: 5
                }
                Rectangle { width: monitor.width*0.34; height: 12; anchors.horizontalCenter: monitor.horizontalCenter; anchors.top: monitor.bottom; anchors.topMargin: 21; radius: 6; color: "#64758d" }
            }
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 3
                    Text { text: root.editMode ? root.tr("Нажимай на значки, чтобы скрыть или вернуть их в макет.","Click icons to hide or restore them in this preview.") : root.tr("Двойной щелчок запускает ярлык. Добавление на настоящий рабочий стол — только по кнопке ниже.","Double-click launches a shortcut. Adding it to the real desktop requires the button below."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                    Text { visible: root.shortcutStatus.length > 0; text: root.shortcutStatus; color: "#8ce0b4"; font.pixelSize: 9 }
                }
                PoidesterButton { visible: root.selectedPath.length > 0 && !root.editMode && !root.selectedShortcutOnDesktop; text: root.tr("Добавить на рабочий стол","Add to Windows desktop"); onClicked: { const ok = systemIntegration.addDesktopShortcut(root.selectedPath); root.shortcutStatus = ok ? root.tr("Ярлык создан на рабочем столе Windows.","Shortcut created on the Windows desktop.") : root.tr("Не удалось создать ярлык или он уже существует.","Could not create shortcut or it already exists."); if (ok) root.selectedShortcutOnDesktop = true } }
                PoidesterButton { visible: root.selectedPath.length > 0 && !root.editMode && root.selectedShortcutOnDesktop; text: root.tr("Убрать","Remove"); onClicked: { const ok = systemIntegration.removeDesktopShortcut(root.selectedPath); root.shortcutStatus = ok ? root.tr("Ярлык poidester удалён.","poidester shortcut removed.") : root.tr("Нет ярлыка, созданного poidester.","No poidester-created shortcut found."); if (ok) root.selectedShortcutOnDesktop = false } }
                Text { text: root.tr("Ярлыков: ","Shortcuts: ") + systemIntegration.desktopApplications.length; color: root.accent; font.pixelSize: 10; font.bold: true }
            }
        }
    }
}
