import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    id: root
    property string language: "ru"
    property color accent: "#6e9fff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property color textColor: "#f2f6ff"
    property color mutedColor: "#a9bad2"
    property int cornerRadius: 18
    function tr(ru, en) { return language === "ru" ? ru : en }
    function applyWorkspace(name) {
        productivityManager.setWorkspace(name)
        if (name === "Игры") {
            appSettings.theme = "neon"; appSettings.performance = "ultra"; appSettings.currentScene = "Particles"
            featureFlags.setEnabled("audio-reactive", true); featureFlags.setEnabled("widget-system-monitor", true)
        } else if (name === "Учёба") {
            appSettings.theme = "arctic"; appSettings.performance = "balanced"; appSettings.currentScene = "PBR Sphere"
            featureFlags.setEnabled("widget-pomodoro", true); featureFlags.setEnabled("widget-calendar", true)
        } else if (name === "Работа") {
            appSettings.theme = "midnight"; appSettings.performance = "balanced"; appSettings.currentScene = "PBR Sphere"
            featureFlags.setEnabled("widget-clock", true); featureFlags.setEnabled("widget-quote", true)
        } else {
            appSettings.theme = "aurora"; appSettings.performance = "balanced"; appSettings.currentScene = "Ocean"
            appSettings.weatherAurora = true; featureFlags.setEnabled("widget-music", true)
        }
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 3
                Text { text: root.tr("ПРОДУКТИВНОСТЬ И УПРАВЛЕНИЕ", "PRODUCTIVITY & CONTROL"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.4 }
                Text { text: root.tr("Твоё пространство", "Your workspace"); color: root.textColor; font.pixelSize: 23; font.bold: true }
            }
            Item { Layout.fillWidth: true }
            PoidesterButton { text: productivityManager.quietMode ? root.tr("◉ Тихий режим: вкл", "◉ Quiet: on") : root.tr("◉ Тихий режим: выкл", "◉ Quiet: off"); onClicked: productivityManager.toggleQuietMode() }
            PoidesterButton { text: productivityManager.minimalMode ? root.tr("Вернуть интерфейс", "Restore interface") : root.tr("Минимализм", "Minimal mode"); onClicked: productivityManager.toggleMinimalMode() }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 138
            radius: root.cornerRadius; color: root.surface; border.color: root.borderColor; border.width: 1.2
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 15; spacing: 10
                Text { text: root.tr("РАБОЧИЕ ПРОСТРАНСТВА", "WORKSPACES"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                RowLayout {
                    Layout.fillWidth: true
                    Repeater {
                        model: [
                            {name:"Игры",en:"Gaming",icon:"◈",desc:"Ultra · Audio reactive"},
                            {name:"Учёба",en:"Study",icon:"✎",desc:"Focus · Calendar"},
                            {name:"Работа",en:"Work",icon:"▤",desc:"Clean · Balanced"},
                            {name:"Отдых",en:"Relax",icon:"☾",desc:"Aurora · Ocean"}
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: Math.max(10, root.cornerRadius - 3)
                            color: productivityManager.workspace === modelData.name
                                ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.24)
                                : Qt.darker(root.surface, 1.12)
                            border.width: productivityManager.workspace === modelData.name ? 2 : 1
                            border.color: productivityManager.workspace === modelData.name ? root.accent : root.borderColor
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 11; spacing: 4
                                Text { text: modelData.icon; color: root.accent; font.pixelSize: 23 }
                                Text { text: root.language === "ru" ? modelData.name : modelData.en; color: root.textColor; font.pixelSize: 13; font.bold: true }
                                Text { text: modelData.desc; color: root.mutedColor; font.pixelSize: 10 }
                            }
                            MouseArea { anchors.fill: parent; onClicked: root.applyWorkspace(modelData.name) }
                        }
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 14
            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true
                radius: root.cornerRadius; color: root.surface; border.color: root.borderColor; border.width: 1.2
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 15; spacing: 9
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("БЫСТРЫЕ ЗАМЕТКИ", "QUICK NOTES"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                        Item { Layout.fillWidth: true }
                        Text { text: root.tr("Автосохранение", "Autosaved"); color: "#78d9ae"; font.pixelSize: 9 }
                    }
                    TextArea {
                        id: notes
                        Layout.fillWidth: true; Layout.fillHeight: true
                        text: productivityManager.notes
                        placeholderText: root.tr("Запиши идею, ссылку или напоминание…", "Capture an idea, link or reminder…")
                        wrapMode: TextEdit.Wrap
                        color: root.textColor
                        background: Rectangle { radius: Math.max(9, root.cornerRadius - 7); color: Qt.darker(root.surface, 1.10); border.color: root.borderColor }
                        onTextChanged: if (text !== productivityManager.notes) productivityManager.notes = text
                    }
                }
            }
            Rectangle {
                Layout.preferredWidth: 330; Layout.fillHeight: true
                radius: root.cornerRadius; color: root.surface; border.color: root.borderColor; border.width: 1.2
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 15; spacing: 9
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("СПИСОК ЗАДАЧ", "TASK LIST"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                        Item { Layout.fillWidth: true }
                        Text { text: productivityManager.tasks.length + "/100"; color: root.accent; font.pixelSize: 10 }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        PoidesterTextField { id: taskInput; Layout.fillWidth: true; placeholderText: root.tr("Новая задача…", "New task…"); onAccepted: addTaskButton.clicked() }
                        PoidesterButton { id: addTaskButton; text: "+"; enabled: taskInput.text.trim().length > 0; onClicked: { productivityManager.addTask(taskInput.text); taskInput.clear() } }
                    }
                    ListView {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        clip: true; spacing: 6
                        ScrollBar.vertical: PoidesterScrollBar { }
                        ScrollBar.vertical: PoidesterPoidesterScrollBar { }
                        model: productivityManager.tasks
                        delegate: Rectangle {
                            required property int index
                            required property var modelData
                            width: ListView.view.width; height: 46; radius: Math.max(9, root.cornerRadius - 7)
                            color: Qt.darker(root.surface, 1.14)
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 7; spacing: 7
                                PoidesterCheckBox { checked: modelData.done; onToggled: productivityManager.setTaskDone(index, checked) }
                                Text { Layout.fillWidth: true; text: modelData.title; color: modelData.done ? root.mutedColor : root.textColor; font.pixelSize: 11; elide: Text.ElideRight; font.strikeout: modelData.done }
                                PoidesterToolButton { text: "×"; onClicked: productivityManager.removeTask(index) }
                            }
                        }
                    }
                    Text { visible: productivityManager.tasks.length === 0; text: root.tr("Пока задач нет — добавь первую","No tasks yet — add your first one"); color: root.mutedColor; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 116
            radius: 18; color: root.surface; border.color: root.borderColor
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 14; spacing: 8
                Text { text: root.tr("ЦЕНТР БЫСТРЫХ ДЕЙСТВИЙ", "QUICK ACTION CENTER"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                RowLayout {
                    Layout.fillWidth: true
                    Repeater {
                        model: [
                            {title:"Wi-Fi",key:"wifi",icon:"⌁"},
                            {title:"Bluetooth",key:"bluetooth",icon:"ᛒ"},
                            {title:root.tr("Звук","Sound"),key:"sound",icon:"◖"},
                            {title:root.tr("Яркость","Brightness"),key:"display",icon:"☼"},
                            {title:root.tr("Уведомления","Notifications"),key:"notifications",icon:"◉"}
                        ]
                        delegate: PoidesterButton {
                            required property var modelData
                            Layout.fillWidth: true
                            text: modelData.icon + "  " + modelData.title
                            onClicked: systemIntegration.openWindowsSettings(modelData.key)
                        }
                    }
                }
            }
        }
        Text {
            Layout.fillWidth: true
            text: root.tr("Быстрые переключатели открывают соответствующие системные страницы Windows. Тихий режим управляет уведомлениями poidester, не изменяя глобальные настройки Windows.", "Quick toggles open the matching Windows settings pages. Quiet mode controls poidester notifications only; it does not change global Windows settings.")
            color: root.mutedColor; font.pixelSize: 9; wrapMode: Text.WordWrap
        }
    }
}
