import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ScrollView {
    id: root
    clip: true
    contentWidth: availableWidth
    ScrollBar.vertical: PoidesterScrollBar { policy: ScrollBar.AsNeeded }

    property string language: "ru"
    property color accent: "#6e9fff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property color textColor: "#f2f6ff"
    property color mutedColor: "#91a3bd"
    property int cornerRadius: 18
    property var monitorData
    property int frameRate: 0
    property var musicData
    property var wallpaperData
    property var flagsData
    property string sceneName: "PBR Sphere"
    signal openScenes()
    signal openLayoutEditor()

    property int clockTick: 0
    property int quoteIndex: 0
    property var quotes: [
        { ru: "Большие миры начинаются с маленькой идеи.", en: "Great worlds begin with a small idea." },
        { ru: "Свет и движение превращают пространство в историю.", en: "Light and motion turn a space into a story." },
        { ru: "Настрой атмосферу. Остальное приложится.", en: "Set the atmosphere. Let the rest follow." },
        { ru: "Каждая деталь делает рабочий стол твоим.", en: "Every detail makes the desktop your own." }
    ]
    property int focusSeconds: 1500
    property int taskCounter: 0
    property int animatedTaskCounter: 0
    property int completedTaskCounter: 0
    property int animatedCompletedTaskCounter: 0
    property int openTaskCounter: 0
    property int animatedOpenTaskCounter: 0
    property int focusDuration: 1500
    property bool focusBreak: false
    property bool focusRunning: false

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.clockTick++
    }
    Connections {
        target: productivityManager
        function onTasksChanged() {
            const tasks = productivityManager.tasks
            const total = tasks.length
            const completed = tasks.filter(task => task.done).length
            const open = total - completed
            root.taskCounter = total
            root.completedTaskCounter = completed
            root.openTaskCounter = open
            taskCounterAnimation.stop()
            taskCounterAnimation.from = root.animatedTaskCounter
            taskCounterAnimation.to = total
            taskCounterAnimation.start()
            completedCounterAnimation.stop()
            completedCounterAnimation.from = root.animatedCompletedTaskCounter
            completedCounterAnimation.to = completed
            completedCounterAnimation.start()
            openCounterAnimation.stop()
            openCounterAnimation.from = root.animatedOpenTaskCounter
            openCounterAnimation.to = open
            openCounterAnimation.start()
        }
    }
    NumberAnimation {
        id: taskCounterAnimation
        target: root
        property: "animatedTaskCounter"
        duration: 720
        easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: completedCounterAnimation
        target: root
        property: "animatedCompletedTaskCounter"
        duration: 720
        easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: openCounterAnimation
        target: root
        property: "animatedOpenTaskCounter"
        duration: 720
        easing.type: Easing.OutCubic
    }
    Component.onCompleted: {
        const tasks = productivityManager.tasks
        root.taskCounter = tasks.length
        root.completedTaskCounter = tasks.filter(task => task.done).length
        root.openTaskCounter = root.taskCounter - root.completedTaskCounter
        root.animatedTaskCounter = root.taskCounter
        root.animatedCompletedTaskCounter = root.completedTaskCounter
        root.animatedOpenTaskCounter = root.openTaskCounter
    }

    Timer {
        interval: 14000
        repeat: true
        running: true
        onTriggered: root.quoteIndex = (root.quoteIndex + 1) % root.quotes.length
    }
    Timer {
        interval: 1000
        repeat: true
        running: root.focusRunning
        onTriggered: {
            if (root.focusSeconds > 0)
                root.focusSeconds--
            if (root.focusSeconds <= 0)
                root.focusRunning = false
        }
    }

    function tr(ru, en) { return root.language === "ru" ? ru : en }
    function widgetFlag(id) {
        const flags = {clock:"widget-clock", calendar:"widget-calendar", quote:"widget-quote",
            system:"widget-system-monitor", music:"widget-music", pomodoro:"widget-pomodoro"}
        return flags[id] || ""
    }
    function widgetIndex(id) {
        const flagsMask = root.flagsData ? root.flagsData.mask : 0
        const active = appSettings.widgetOrder.filter(key => key === "atmosphere" ||
            !root.flagsData || root.flagsData.isEnabled(root.widgetFlag(key)))
        return Math.max(0, active.indexOf(id))
    }
    function widgetRow(id) { return Math.floor(widgetIndex(id) / 2) + 2 }
    function widgetColumn(id) { return widgetIndex(id) % 2 }
    function dateString(format) {
        const tick = root.clockTick
        return Qt.formatDateTime(new Date(), format)
    }
    function formatFocus() {
        const minutes = Math.floor(root.focusSeconds / 60)
        const seconds = root.focusSeconds % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (seconds < 10 ? "0" : "") + seconds
    }

    GridLayout {
        id: dashboardGrid
        width: root.availableWidth
        columns: 2
        columnSpacing: 12
        rowSpacing: 12

    RowLayout {
        Layout.row: 0
        Layout.column: 0
        Layout.columnSpan: 2
        Layout.fillWidth: true
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text { text: root.tr("РАБОЧИЙ СТОЛ","DESKTOP WIDGETS"); color: root.textColor; font.pixelSize: 20; font.bold: true }
            Text { text: root.tr("Персональные карточки и быстрый доступ к информации","Personal cards and quick access to information"); color: root.mutedColor; font.pixelSize: 10 }
        }
        PoidesterButton {
            text: root.tr("Настроить расположение","Arrange layout")
            onClicked: root.openLayoutEditor()
        }
    }


    Rectangle {
        Layout.row: 1
        Layout.column: 0
        Layout.columnSpan: 2
        Layout.fillWidth: true
        Layout.preferredHeight: 94
        radius: root.cornerRadius
        color: root.surface
        border.color: root.borderColor
        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14
            Rectangle {
                Layout.preferredWidth: 48; Layout.preferredHeight: 48
                radius: Math.max(9, root.cornerRadius * 0.72)
                color: Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.16)
                Text { anchors.centerIn: parent; text: "↗"; color: root.accent; font.pixelSize: 24; font.bold: true }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text { text: root.tr("ЗАДАЧИ И ПРОГРЕСС", "TASKS & PROGRESS"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                Text { text: root.tr("Всего задач в рабочем пространстве", "Total tasks in your workspace"); color: root.textColor; font.pixelSize: 11 }
            }
            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 16
                ColumnLayout {
                    spacing: 1
                    Text { text: root.animatedTaskCounter.toString().padStart(2, "0"); color: root.accent; font.pixelSize: 27; font.bold: true; font.family: "Consolas"; horizontalAlignment: Text.AlignHCenter }
                    Text { text: root.tr("Всего", "Total"); color: root.mutedColor; font.pixelSize: 9 }
                }
                ColumnLayout {
                    spacing: 1
                    Text { text: root.animatedCompletedTaskCounter.toString().padStart(2, "0"); color: "#78d9ae"; font.pixelSize: 27; font.bold: true; font.family: "Consolas"; horizontalAlignment: Text.AlignHCenter }
                    Text { text: root.tr("Готово", "Done"); color: root.mutedColor; font.pixelSize: 9 }
                }
                ColumnLayout {
                    spacing: 1
                    Text { text: root.animatedOpenTaskCounter.toString().padStart(2, "0"); color: "#e8bd70"; font.pixelSize: 27; font.bold: true; font.family: "Consolas"; horizontalAlignment: Text.AlignHCenter }
                    Text { text: root.tr("Осталось", "Open"); color: root.mutedColor; font.pixelSize: 9 }
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("clock")
        Layout.column: root.widgetColumn("clock")
        Layout.minimumHeight: 145
        visible: !root.flagsData || root.flagsData.isEnabled("widget-clock")
        radius: root.cornerRadius
        color: root.surface
        border.color: root.borderColor
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 6
            Text { text: root.tr("ЛОКАЛЬНОЕ ВРЕМЯ", "LOCAL TIME"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
            Text {
                Layout.fillWidth: true
                text: root.dateString("hh:mm:ss")
                color: root.textColor
                font.pixelSize: 34
                font.weight: Font.Light
            }
            Text {
                text: root.dateString("dddd, d MMMM yyyy")
                color: root.mutedColor
                font.pixelSize: 10
            }
            Item { Layout.fillHeight: true }
            Text { text: root.tr("Обновляется каждую секунду", "Updates every second"); color: root.accent; font.pixelSize: 9 }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("calendar")
        Layout.column: root.widgetColumn("calendar")
        Layout.minimumHeight: 145
        visible: !root.flagsData || root.flagsData.isEnabled("widget-calendar")
        radius: root.cornerRadius
        color: Qt.darker(root.surface, 1.12)
        border.color: root.accent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 7
            Text { text: root.tr("КАЛЕНДАРЬ", "CALENDAR"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: root.dateString("dd")
                    color: root.accent
                    font.pixelSize: 52
                    font.weight: Font.Light
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    Text { text: root.dateString("MMMM"); color: root.textColor; font.pixelSize: 18; font.bold: true }
                    Text { text: root.dateString("yyyy"); color: root.mutedColor; font.pixelSize: 12 }
                    Text { text: root.dateString("dddd"); color: root.accent; font.pixelSize: 10 }
                }
            }
            Item { Layout.fillHeight: true }
            Text { text: root.tr("Текущая системная дата", "Current system date"); color: root.mutedColor; font.pixelSize: 9 }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("quote")
        Layout.column: root.widgetColumn("quote")
        Layout.minimumHeight: 145
        visible: !root.flagsData || root.flagsData.isEnabled("widget-quote")
        radius: root.cornerRadius
        color: root.surface
        border.color: root.borderColor
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8
            Text { text: root.tr("МЫСЛЬ ДНЯ", "THOUGHT OF THE DAY"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: root.language === "ru" ? root.quotes[root.quoteIndex].ru : root.quotes[root.quoteIndex].en
                color: root.textColor
                font.pixelSize: 17
                font.bold: true
                wrapMode: Text.WordWrap
                verticalAlignment: Text.AlignVCenter
            }
            Text { text: root.tr("Новая фраза каждые 14 секунд", "A new thought every 14 seconds"); color: root.accent; font.pixelSize: 9 }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("system")
        Layout.column: root.widgetColumn("system")
        Layout.minimumHeight: 145
        visible: !root.flagsData || root.flagsData.isEnabled("widget-system-monitor")
        radius: root.cornerRadius
        color: root.surface
        border.color: root.borderColor
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8
            Text { text: root.tr("СОСТОЯНИЕ СИСТЕМЫ", "SYSTEM STATUS"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
            RowLayout {
                Layout.fillWidth: true
                Rectangle { width: 8; height: 8; radius: 4; color: root.monitorData && root.monitorData.onBattery ? "#e8bd70" : "#71d9a8" }
                Text { Layout.fillWidth: true; text: root.monitorData && root.monitorData.onBattery ? root.tr("Питание от батареи", "Running on battery") : root.tr("Питание от сети", "AC power"); color: root.textColor; font.pixelSize: 11 }
            }
            RowLayout {
                Layout.fillWidth: true
                Rectangle { width: 8; height: 8; radius: 4; color: root.monitorData && root.monitorData.fullscreenAppActive ? "#e8bd70" : "#71d9a8" }
                Text { Layout.fillWidth: true; text: root.monitorData && root.monitorData.fullscreenAppActive ? root.tr("Полноэкранное приложение", "Fullscreen app active") : root.tr("Рабочий стол активен", "Desktop is active"); color: root.textColor; font.pixelSize: 11; wrapMode: Text.WordWrap }
            }
            RowLayout {
                Layout.fillWidth: true
                Rectangle { width: 8; height: 8; radius: 4; color: root.wallpaperData && root.wallpaperData.running ? "#71d9a8" : "#8293ad" }
                Text { Layout.fillWidth: true; text: root.tr("Активных обоев: ", "Active wallpapers: ") + (root.wallpaperData ? root.wallpaperData.activeWallpaperCount : 0); color: root.textColor; font.pixelSize: 11 }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: "FPS"; color: root.mutedColor; font.pixelSize: 10; font.bold: true }
                Item { Layout.fillWidth: true }
                Text { text: root.frameRate > 0 ? root.frameRate + " FPS" : "—"; color: root.accent; font.pixelSize: 11; font.bold: true; font.family: "Consolas" }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 5
                radius: 3
                color: Qt.darker(root.surface, 1.35)
                Rectangle {
                    width: parent.width * Math.max(0, Math.min(root.frameRate, 120)) / 120
                    height: parent.height
                    radius: 3
                    color: root.accent
                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                }
            }
            Item { Layout.fillHeight: true }
            Text { text: root.tr("Простой: ", "Idle: ") + (root.monitorData ? Math.floor(root.monitorData.idleSeconds / 60) : 0) + root.tr(" мин", " min"); color: root.mutedColor; font.pixelSize: 9 }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("music")
        Layout.column: root.widgetColumn("music")
        Layout.minimumHeight: 145
        visible: !root.flagsData || root.flagsData.isEnabled("widget-music")
        radius: root.cornerRadius
        color: Qt.darker(root.surface, 1.08)
        border.color: root.borderColor
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 7
            Text { text: root.tr("СЕЙЧАС ИГРАЕТ", "NOW PLAYING"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: root.musicData && root.musicData.playing ? root.musicData.title : root.tr("Нет активного трека", "No active track")
                color: root.textColor
                font.pixelSize: 16
                font.bold: true
                wrapMode: Text.WordWrap
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                Layout.fillWidth: true
                text: root.musicData && root.musicData.playing ? root.musicData.artist : root.tr("Музыкальный плеер появится здесь", "Your music player will appear here")
                color: root.mutedColor
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("pomodoro")
        Layout.column: root.widgetColumn("pomodoro")
        Layout.minimumHeight: 232
        visible: !root.flagsData || root.flagsData.isEnabled("widget-pomodoro")
        radius: root.cornerRadius
        color: root.surface
        border.color: root.accent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 7
            Text { text: root.tr("ФОКУС · POMODORO", "FOCUS · POMODORO"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14
                CometDial {
                    Layout.preferredWidth: 112
                    Layout.preferredHeight: 112
                    progress: root.focusDuration > 0 ? root.focusSeconds / root.focusDuration : 0
                    centerText: root.formatFocus()
                    accent: root.accent
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: root.focusBreak ? root.tr("ПЕРЕРЫВ","BREAK") : root.tr("ГЛУБОКИЙ ФОКУС","DEEP FOCUS"); color: root.accent; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.0 }
                    Text { Layout.fillWidth: true; text: root.focusSeconds === 0 ? root.tr("Готово!","Complete!") : root.tr("Осталось времени","Time remaining"); color: root.textColor; font.pixelSize: 15; font.bold: true; wrapMode: Text.WordWrap }
                    Text { Layout.fillWidth: true; text: root.tr("Комета показывает ход текущего интервала.","The comet traces the current interval."); color: root.mutedColor; font.pixelSize: 9; wrapMode: Text.WordWrap }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                PoidesterButton {
                    Layout.fillWidth: true
                    text: root.focusRunning ? root.tr("Пауза", "Pause") : root.tr("Старт", "Start")
                    onClicked: root.focusRunning = !root.focusRunning
                }
                PoidesterButton {
                    Layout.fillWidth: true
                    text: root.tr("Сброс", "Reset")
                    onClicked: { root.focusRunning = false; root.focusSeconds = root.focusDuration }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                PoidesterButton {
                    Layout.fillWidth: true
                    text: root.tr("Фокус · 25 мин", "Focus · 25 min")
                    highlighted: !root.focusBreak
                    onClicked: {
                        root.focusRunning = false
                        root.focusBreak = false
                        root.focusDuration = 1500
                        root.focusSeconds = 1500
                    }
                }
                PoidesterButton {
                    Layout.fillWidth: true
                    text: root.tr("Перерыв · 5 мин", "Break · 5 min")
                    highlighted: root.focusBreak
                    onClicked: {
                        root.focusRunning = false
                        root.focusBreak = true
                        root.focusDuration = 300
                        root.focusSeconds = 300
                    }
                }
            }
            Text {
                text: root.focusSeconds === 0
                    ? (root.focusBreak ? root.tr("Перерыв завершён", "Break complete") : root.tr("Сессия завершена", "Session complete"))
                    : (root.focusBreak ? root.tr("Время короткого перерыва", "Time for a short break") : root.tr("25 минут концентрации", "25 minutes of focus"))
                color: root.accent
                font.pixelSize: 9
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: root.widgetRow("atmosphere")
        Layout.column: root.widgetColumn("atmosphere")
        Layout.minimumHeight: 145
        radius: root.cornerRadius
        color: root.surface
        border.color: root.borderColor
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8
            Text { text: root.tr("АТМОСФЕРА", "ATMOSPHERE"); color: root.mutedColor; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
            Text { Layout.fillWidth: true; text: root.sceneName; color: root.textColor; font.pixelSize: 19; font.bold: true }
            Text { Layout.fillWidth: true; text: root.tr("Текущая 3D-сцена рабочего стола", "Current 3D desktop scene"); color: root.mutedColor; font.pixelSize: 10; wrapMode: Text.WordWrap }
            Item { Layout.fillHeight: true }
            PoidesterButton { Layout.fillWidth: true; text: root.tr("Открыть сцены", "Open scenes"); onClicked: root.openScenes() }
        }
    }
    }
}
