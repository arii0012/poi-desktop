import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property string lastId: notificationManager.notifications.length > 0 ? notificationManager.notifications[0].id : ""
    property string toastTitle: ""
    property string toastMessage: ""
    property string toastCategory: "info"
    property bool toastVisible: false
    signal openRequested()
    function tr(ru, en) { return language === "ru" ? ru : en }
    function iconFor(category) {
        if (category === "error") return "!"
        if (category === "warning") return "△"
        if (category === "wallpaper") return "▧"
        if (category === "audio") return "♫"
        if (category === "capture") return "●"
        return "✦"
    }
    Connections {
        target: notificationManager
        function onNotificationsChanged() {
            const items = notificationManager.notifications
            if (items.length === 0) { root.lastId = ""; return }
            const latest = items[0]
            if (root.lastId.length > 0 && latest.id !== root.lastId) {
                root.toastTitle = latest.title
                root.toastMessage = latest.message
                root.toastCategory = latest.category
                root.toastVisible = true
                hideTimer.restart()
            }
            root.lastId = latest.id
        }
    }
    Timer { id: hideTimer; interval: 5200; onTriggered: root.toastVisible = false }
    Rectangle {
        id: toast
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 18
        anchors.rightMargin: 22
        width: Math.min(390, root.width - 36)
        height: toastBody.implicitHeight + 28
        radius: 16
        color: "#101d30"
        border.width: 1
        border.color: root.toastCategory === "error" ? "#e46e86" : root.accent
        opacity: root.toastVisible ? 1 : 0
        y: root.toastVisible ? 0 : -18
        visible: opacity > 0.01
        z: 1200
        Behavior on opacity { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 230; easing.type: Easing.OutCubic } }
        RowLayout {
            id: toastBody
            anchors.fill: parent
            anchors.margins: 14
            spacing: 11
            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                radius: 11
                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.17)
                Text { anchors.centerIn: parent; text: root.iconFor(root.toastCategory); color: root.accent; font.pixelSize: 16; font.bold: true }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text { text: root.tr("НОВОЕ УВЕДОМЛЕНИЕ", "NEW NOTIFICATION"); color: root.accent; font.pixelSize: 8; font.bold: true; font.letterSpacing: 1.1 }
                Text { text: root.toastTitle; color: "#f0f5ff"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                Text { text: root.toastMessage; color: "#a7b6cb"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true; maximumLineCount: 2; elide: Text.ElideRight }
            }
            PoidesterButton {
                text: root.tr("Открыть", "Open")
                onClicked: { root.toastVisible = false; hideTimer.stop(); root.openRequested() }
            }
            PoidesterToolButton {
                text: "×"
                onClicked: { root.toastVisible = false; hideTimer.stop() }
            }
        }
    }
}
