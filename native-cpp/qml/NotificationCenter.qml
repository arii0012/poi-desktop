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
    property string filter: "all"
    function tr(ru, en) { return language === "ru" ? ru : en }
    function filteredItems() {
        const all = notificationManager.notifications
        if (filter === "all") return all
        if (filter === "unread") return all.filter(function(item) { return !item.read })
        return all.filter(function(item) { return item.category === filter })
    }
    function categoryLabel(value) {
        const labels = {
            system: tr("Система", "System"),
            wallpaper: tr("Обои", "Wallpaper"),
            audio: tr("Аудио", "Audio"),
            capture: tr("Запись", "Capture"),
            productivity: tr("Продуктивность", "Productivity"),
            info: tr("Информация", "Info"),
            warning: tr("Предупреждение", "Warning"),
            error: tr("Ошибка", "Error")
        }
        return labels[value] || tr("Событие", "Event")
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text { text: root.tr("ЦЕНТР УВЕДОМЛЕНИЙ", "NOTIFICATION CENTER"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.7 }
                Text { text: root.tr("История событий poidester", "poidester activity history"); color: "#f3f6ff"; font.pixelSize: 24; font.bold: true }
                Text { text: root.tr("История хранится локально на этом устройстве.", "History is stored locally on this device."); color: "#91a4c0"; font.pixelSize: 11 }
            }
            Rectangle {
                Layout.preferredWidth: 112; Layout.preferredHeight: 82
                radius: Math.max(10, root.cornerRadius * 0.88); color: "#101a2b"; border.color: root.borderColor
                Column {
                    anchors.centerIn: parent; spacing: 2
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: notificationManager.unreadCount; color: root.accent; font.pixelSize: 28; font.bold: true }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Непрочитано", "Unread"); color: "#91a4c0"; font.pixelSize: 9 }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [
                    {id:"all",ru:"Все",en:"All"},
                    {id:"unread",ru:"Новые",en:"Unread"},
                    {id:"system",ru:"Система",en:"System"},
                    {id:"wallpaper",ru:"Обои",en:"Wallpapers"},
                    {id:"audio",ru:"Аудио",en:"Audio"},
                    {id:"capture",ru:"Запись",en:"Capture"},
                    {id:"error",ru:"Ошибки",en:"Errors"}
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true; Layout.preferredHeight: 34
                    radius: 10
                    color: root.filter === modelData.id ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.2) : "#121e31"
                    border.color: root.filter === modelData.id ? root.accent : "#2b3d58"
                    Text { anchors.centerIn: parent; text: root.language === "ru" ? modelData.ru : modelData.en; color: "#e5edfa"; font.pixelSize: 10; font.bold: root.filter === modelData.id }
                    MouseArea { anchors.fill: parent; onClicked: root.filter = modelData.id }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { text: root.tr("Последние события", "Recent activity"); color: "#eaf1ff"; font.pixelSize: 13; font.bold: true }
            Text { text: notificationManager.notifications.length + " / 100"; color: "#7185a3"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            PoidesterButton { text: root.tr("Прочитать все", "Mark all read"); enabled: notificationManager.unreadCount > 0; onClicked: notificationManager.markAllRead() }
            PoidesterButton { text: root.tr("Очистить", "Clear"); enabled: notificationManager.notifications.length > 0; onClicked: notificationManager.clearAll() }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.fillHeight: true; radius: root.cornerRadius
            color: Qt.darker(root.surface, 1.12); border.color: root.borderColor; clip: true
            ListView {
                id: list
                anchors.fill: parent; anchors.margins: 10
                spacing: 8
                model: root.filteredItems()
                clip: true
                add: Transition { ParallelAnimation { NumberAnimation { property: "y"; from: -18; duration: 420; easing.type: Easing.OutCubic } NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 360 } NumberAnimation { property: "scale"; from: 0.94; to: 1; duration: 420; easing.type: Easing.OutBack } } }
                remove: Transition { ParallelAnimation { NumberAnimation { property: "opacity"; to: 0; duration: 160 } NumberAnimation { property: "scale"; to: 0.96; duration: 160 } } }
                displaced: Transition { NumberAnimation { properties: "x,y"; duration: 280; easing.type: Easing.OutCubic } }
                ScrollBar.vertical: PoidesterScrollBar { active: true }
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: contentColumn.implicitHeight + 22
                    transformOrigin: Item.Center
                    radius: 13
                    color: modelData.read ? Qt.darker(root.surface, 1.02) : Qt.lighter(root.surface, 1.08)
                    border.width: modelData.read ? 1 : 1.5
                    border.color: modelData.read ? root.borderColor : root.accent
                    RowLayout {
                        id: contentColumn
                        anchors.fill: parent; anchors.margins: 11; spacing: 10
                        Rectangle {
                            Layout.preferredWidth: 34; Layout.preferredHeight: 34
                            radius: 10
                            color: Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.16)
                            Text { anchors.centerIn: parent; text: modelData.category === "error" ? "!" : modelData.category === "wallpaper" ? "▧" : modelData.category === "audio" ? "♫" : modelData.category === "capture" ? "●" : "✦"; color: root.accent; font.pixelSize: 15; font.bold: true }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 3
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: modelData.title; color: "#f0f5ff"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                                Text { text: root.categoryLabel(modelData.category); color: root.accent; font.pixelSize: 9 }
                            }
                            Text { text: modelData.message; color: "#a7b6cb"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            Text { text: new Date(modelData.time).toLocaleString(); color: "#6f829e"; font.pixelSize: 9 }
                        }
                        ColumnLayout {
                            spacing: 5
                            PoidesterButton { text: modelData.read ? "✓" : root.tr("Прочитано", "Read"); onClicked: notificationManager.markRead(modelData.id) }
                            PoidesterButton { text: "×"; onClicked: notificationManager.removeNotification(modelData.id) }
                        }
                    }
                }
            }
            Column {
                anchors.centerIn: parent; spacing: 7
                visible: list.count === 0
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "◌"; color: root.accent; font.pixelSize: 34 }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Здесь пока тихо", "Nothing here yet"); color: "#eaf1ff"; font.pixelSize: 14; font.bold: true }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("События приложения появятся в этой ленте.", "App events will appear in this feed."); color: "#8194af"; font.pixelSize: 10 }
                Text { anchors.horizontalCenter: parent.horizontalCenter; visible: productivityManager.quietMode; text: root.tr("Тихий режим включён — новые события скрываются.", "Quiet Mode is on — new events are suppressed."); color: "#e5bd70"; font.pixelSize: 10 }
            }
        }
    }
}
