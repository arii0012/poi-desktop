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
    property color mutedColor: "#91a3bd"

    function tr(ru, en) { return language === "ru" ? ru : en }
    function titleFor(id) {
        const names = {
            clock: tr("Часы и время", "Clock & time"),
            calendar: tr("Календарь", "Calendar"),
            quote: tr("Мысль дня", "Daily thought"),
            system: tr("Состояние системы", "System status"),
            music: tr("Сейчас играет", "Now playing"),
            pomodoro: "Pomodoro",
            atmosphere: tr("Текущая сцена", "Current scene")
        }
        return names[id] || id
    }
    function flagFor(id) {
        const flags = {
            clock: "widget-clock", calendar: "widget-calendar",
            quote: "widget-quote", system: "widget-system-monitor",
            music: "widget-music", pomodoro: "widget-pomodoro"
        }
        return flags[id] || ""
    }
    function resetOrder() {
        const defaults = ["clock", "calendar", "quote", "system", "music", "pomodoro", "atmosphere"]
        for (let i = 0; i < defaults.length; ++i) {
            let at = appSettings.widgetOrder.indexOf(defaults[i])
            while (at > i) {
                appSettings.moveWidgetItem(defaults[i], -1)
                --at
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#0d1728"
        border.color: root.borderColor
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text { text: root.tr("РЕДАКТОР РАБОЧЕГО СТОЛА", "DESKTOP LAYOUT EDITOR"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
                Text { text: root.tr("Порядок и состав виджетов", "Widget order and visibility"); color: root.textColor; font.pixelSize: 25; font.bold: true }
                Text { text: root.tr("Измени порядок карточек — расположение сразу обновится на панели виджетов и сохранится.", "Reorder cards; the dashboard updates immediately and remembers your layout."); color: root.mutedColor; font.pixelSize: 11; wrapMode: Text.WordWrap }
            }
            PoidesterButton { text: root.tr("По умолчанию", "Reset"); onClicked: root.resetOrder() }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Rectangle { width: 9; height: 9; radius: 5; color: "#71d9a8" }
            Text { text: root.tr("Перемещение вверх/вниз меняет реальную сетку панели «Виджеты».", "Move items up or down to change the actual Widgets dashboard grid."); color: root.mutedColor; font.pixelSize: 10; wrapMode: Text.WordWrap }
        }
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ScrollBar.vertical: PoidesterScrollBar { }
            spacing: 9
            model: appSettings.widgetOrder
            delegate: Rectangle {
                required property string modelData
                required property int index
                width: list.width
                height: 76
                radius: 15
                color: "#15243a"
                border.color: "#2b3d58"
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12
                    Rectangle {
                        width: 34; height: 34; radius: 10
                        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.14)
                        Text { anchors.centerIn: parent; text: (index + 1 < 10 ? "0" : "") + (index + 1); color: root.accent; font.pixelSize: 11; font.bold: true }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text { text: root.titleFor(modelData); color: root.textColor; font.pixelSize: 13; font.bold: true }
                        Text { text: root.tr("Позиция в сетке виджетов", "Position in the widget grid"); color: root.mutedColor; font.pixelSize: 9 }
                    }
                    PoidesterCheckBox {
                        visible: modelData !== "atmosphere"
                        text: root.tr("Показывать", "Visible")
                        checked: modelData === "atmosphere" || featureFlags.isEnabled(root.flagFor(modelData))
                        onToggled: featureFlags.setEnabled(root.flagFor(modelData), checked)
                    }
                    PoidesterButton {
                        text: "↑"
                        enabled: index > 0
                        onClicked: appSettings.moveWidgetItem(modelData, -1)
                    }
                    PoidesterButton {
                        text: "↓"
                        enabled: index < appSettings.widgetOrder.length - 1
                        onClicked: appSettings.moveWidgetItem(modelData, 1)
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Item { Layout.fillWidth: true }
            Text { text: root.tr("Настройки сохраняются автоматически", "Changes are saved automatically"); color: root.mutedColor; font.pixelSize: 10 }
        }
    }
}
