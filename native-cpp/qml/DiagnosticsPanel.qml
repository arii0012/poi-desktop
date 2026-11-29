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
    property string logText: ""
    property string statusText: ""
    function tr(ru, en) { return language === "ru" ? ru : en }
    function refreshLogs() {
        logText = appSettings.readLogTail(350)
        statusText = tr("Журнал обновлён", "Log refreshed")
    }
    Component.onCompleted: refreshLogs()
    Timer {
        interval: 4000
        repeat: true
        running: root.visible
        onTriggered: root.logText = appSettings.readLogTail(350)
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 12
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text { text: root.tr("ДИАГНОСТИКА И ЖУРНАЛ", "DIAGNOSTICS & LOG"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.6 }
                Text { text: root.tr("Состояние poidester", "poidester application health"); color: "#f2f6ff"; font.pixelSize: 24; font.bold: true }
                Text { text: root.tr("Последние события приложения и сообщения Qt.", "Recent application events and Qt messages."); color: "#91a3bd"; font.pixelSize: 10 }
            }
            PoidesterButton { text: root.tr("Обновить", "Refresh"); onClicked: root.refreshLogs() }
            PoidesterButton { text: updateChecker.checking ? root.tr("Проверка…", "Checking…") : root.tr("Проверить обновления", "Check updates"); enabled: !updateChecker.checking; onClicked: updateChecker.checkForUpdates() }
            PoidesterButton { text: root.tr("Копировать", "Copy"); onClicked: root.statusText = appSettings.copyLogsToClipboard() ? root.tr("Журнал скопирован", "Log copied") : root.tr("Не удалось скопировать журнал", "Could not copy log") }
            PoidesterButton { text: root.tr("Папка", "Folder"); onClicked: root.statusText = appSettings.openLogFolder() ? root.tr("Папка открыта", "Folder opened") : root.tr("Не удалось открыть папку", "Could not open folder") }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 76
            radius: root.cornerRadius
            color: root.surface
            border.color: root.borderColor
            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    Text { text: root.tr("ОБНОВЛЕНИЯ POIDESTER", "POIDESTER UPDATES"); color: root.accent; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                    Text { Layout.fillWidth: true; text: updateChecker.status.length > 0 ? updateChecker.status : root.tr("Проверь наличие нового релиза на GitHub.", "Check GitHub for a new release."); color: "#c5d4e8"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                    Text { visible: updateChecker.latestVersion.length > 0; text: root.tr("Версия: ", "Version: ") + updateChecker.latestVersion; color: "#8fa6c4"; font.pixelSize: 9 }
                }
                PoidesterButton {
                    visible: updateChecker.updateAvailable && updateChecker.releaseUrl.length > 0
                    text: root.tr("Открыть релиз", "Open release")
                    onClicked: updateChecker.openReleasePage()
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.cornerRadius
            color: root.surface
            border.color: root.borderColor
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.tr("ФАЙЛ ЖУРНАЛА", "LOG FILE"); color: root.accent; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                    Item { Layout.fillWidth: true }
                    Text { text: root.statusText; color: "#78d9ae"; font.pixelSize: 9 }
                }
                Text { Layout.fillWidth: true; text: appSettings.logFilePath(); color: "#91a3bd"; font.pixelSize: 9; wrapMode: Text.WrapAnywhere }
                PoidesterTextArea {
                    id: logView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    readOnly: true
                    selectByMouse: true
                    text: root.logText
                    color: "#dce8f8"
                    font.family: "Consolas"
                    font.pixelSize: 10
                    wrapMode: TextEdit.NoWrap
                    background: Rectangle { radius: Math.max(8, root.cornerRadius - 8); color: Qt.darker(root.surface, 1.16); border.color: root.borderColor }
                }
            }
        }
    }
}
