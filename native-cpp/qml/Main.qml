import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick3D
import QtQuick3D.Helpers
import QtQuick3D.AssetUtils

ApplicationWindow {
    id: root
    width: 1440; height: 900; minimumWidth: 1050; minimumHeight: 680
    visible: true; color: root.themeWindow; title: "poidester"
    palette.window: root.themeWindow
    palette.base: root.themePanel
    palette.alternateBase: root.themeCard
    palette.button: root.themeCard
    palette.highlight: root.themeAccent
    palette.windowText: "#f1f5ff"
    palette.text: "#e6eefb"
    palette.buttonText: "#f1f5ff"
    palette.highlightedText: "#ffffff"
    onClosing: function(close) {
        if (systemIntegration.trayAvailable) {
            close.accepted = false;
            hide();
        } else {
            // Quit explicitly when no tray host exists; the application keeps
            // running after the last window closes to support close-to-tray.
            Qt.quit();
        }
    }
    flags: Qt.Window | Qt.FramelessWindowHint
    property string activePage: "studio"
    property string activeScene: appSettings.currentScene
    property bool previewPaused: false
    property bool interfaceVisible: true
    property int builtinPresetIndex: 0
    property bool autoPaused: false
    property bool batteryMode: false
    property string performanceBeforeBattery: ""
    property bool scenePaused: previewPaused || autoPaused || (activePage !== "studio" && activePage !== "models")
    property real viewerYawDelta: 0
    property real viewerTiltDelta: 0
    property real cameraDistance: 430
    property bool autoRotationReady: false
    property string importedModelStatus: "empty"
    property string importedModelError: ""
    property var presets: ["Cosmic Sphere", "Ocean Dusk", "Aurora Night", "Event Horizon", "Cyber Glitch", "Forest Planet", "Autumn Drift", "Golden Hour", "Minimal", "Neuro Tunnel", "Snow Calm", "Party Reactive", "Asteroid Field"]
    property bool settingsOpen: false
    property int previewFps: renderFrameMeter.smoothFrameTime > 0 ? Math.round(1.0 / renderFrameMeter.smoothFrameTime) : 0
    property bool lowFpsMode: false
    property int voxelDimension: lowFpsMode || appSettings.performance === "eco" ? 5
        : appSettings.performance === "ultra" ? 7 : 6
    function voxelVisibleFor(scene, gx, gy, gz, index) {
        const radialXZ = Math.sqrt(gx * gx + gz * gz)
        const distance3D = Math.sqrt(gx * gx + gy * gy + gz * gz)
        if (scene === "Cube") return true
        if (scene === "Torus") return Math.pow(radialXZ - 2.15, 2) + gy * gy <= 1.7
        if (scene === "Cylinder") return radialXZ <= 2.8
        if (scene === "Cone") return radialXZ <= (3 - gy) * 0.82 && gy >= -3
        if (scene === "Black Hole") return Math.abs(radialXZ - 2.3) <= 0.55 && Math.abs(gy) <= 0.5
        if (scene === "Ocean") return radialXZ <= 2.8 && Math.abs(gy) <= 0.5
        if (scene === "Neuro Tunnel") return Math.abs(Math.sqrt(gx * gx + gy * gy) - 2.35) <= 0.5
        if (scene === "Asteroids") return (index % 7 === 0 || index % 11 === 0) && distance3D > 1.8
        const ax = Math.abs(gx)
        const az = Math.abs(gz)
        const half = (root.voxelDimension - 1) * 0.5
        if (scene === "Voxel Hero") {
            const head = gy > half * 0.38 && ax <= half * 0.48 && az <= half * 0.48
            const body = gy >= -half * 0.42 && gy <= half * 0.38 && ax <= half * 0.48 && az <= half * 0.42
            const arms = ax > half * 0.48 && gy >= -half * 0.28 && gy <= half * 0.32 && az <= half * 0.34
            const legs = gy < -half * 0.42 && ax <= half * 0.48 && az <= half * 0.38
            return head || body || arms || legs
        }
        if (scene === "Retro Console") {
            const shell = ax <= half && gy >= -half && gy <= half * 0.28 && az <= half * 0.72
            const topPanel = gy > half * 0.28 && ax <= half * 0.72 && az <= half * 0.62
            return shell || topPanel
        }
        if (scene === "Game Controller") {
            const centerBody = gy >= -half * 0.38 && gy <= half * 0.52 && ax <= half && az <= half * 0.62
            const grips = ax > half * 0.48 && gy < half * 0.12 && gy >= -half && az <= half * 0.78
            return centerBody || grips
        }
        return distance3D >= 2.25 && distance3D <= 3.25
    }
    // Build only the voxels that belong to the selected shape. Creating hundreds
    // of hidden Quick 3D nodes was wasting CPU/GPU time on the previous version.
    property var visibleVoxelIndices: {
        const dimension = root.voxelDimension
        const scene = root.activeScene
        const half = (dimension - 1) * 0.5
        const indices = []
        for (let i = 0; i < dimension * dimension * dimension; ++i) {
            const gx = (i % dimension) - half
            const gy = (Math.floor(i / dimension) % dimension) - half
            const gz = Math.floor(i / (dimension * dimension)) - half
            if (root.voxelVisibleFor(scene, gx, gy, gz, i)) indices.push(i)
        }
        return indices
    }
    property string presetIoMessage: ""
    property string wallpaperError: ""
    property var taskSnapshot: []
    property var builtinModelUrls: ({
        "Sofa": "qrc:/assets/models/poidester-sofa.gltf",
        "Armchair": "qrc:/assets/models/poidester-armchair.gltf",
        "Coffee Table": "qrc:/assets/models/poidester-coffee-table.gltf",
        "Desk Lamp": "qrc:/assets/models/poidester-desk-lamp.gltf",
        "Indoor Plant": "qrc:/assets/models/poidester-plant.gltf",
        "Bookshelf": "qrc:/assets/models/poidester-bookshelf.gltf",
        "Floor Speaker": "qrc:/assets/models/poidester-floor-speaker.gltf",
        "Bar Stool": "qrc:/assets/models/poidester-bar-stool.gltf",
        "Vase": "qrc:/assets/models/poidester-vase.gltf"
    })
    function isBuiltinModelScene(sceneName) { return builtinModelUrls[sceneName] !== undefined }
    property var proceduralModelNames: ["Gaming PC","Retro Console","Laptop","Tablet","Smartphone","Mechanical Keyboard","Studio Monitor","Headphones","Camera","Drone","Refrigerator","Microwave","Coffee Machine","Desk Fan","Robot Vacuum","Washing Machine","Smart Speaker","Projector","Game Controller","VR Headset","Modern Desk","Office Chair","Bookshelf XL","Bed","Wardrobe","Dining Table","Dining Chair","Floor Lamp","Wall Clock","Sofa XL","Plant Pot","Table Vase","Desk Organizer","Pendant Light","Fish Tank","Skateboard","Bicycle","Sports Car","Rocket","Satellite","Robot Character","Astronaut","Alien","Knight","Cute Monster","Voxel Hero","Training Dummy","Crystal","Mini Planet","Portal"]
    function isShowcaseModelScene(sceneName) { return proceduralModelNames.indexOf(sceneName) >= 0 }
    function isModelAssetScene(sceneName) { return sceneName === "Imported Model" || isBuiltinModelScene(sceneName) }
    property var scenes: {
        featureFlags.mask
        let items = ["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase"].concat(root.proceduralModelNames)
        if (appSettings.customModelUrl.length > 0) items.push("Imported Model")
        if (featureFlags.isEnabled("scene-planet")) items.push("Planet")
        if (featureFlags.isEnabled("scene-ocean")) items.push("Ocean")
        if (featureFlags.isEnabled("scene-black-hole")) items.push("Black Hole")
        if (featureFlags.isEnabled("scene-particles")) items.push("Particles")
        if (featureFlags.isEnabled("scene-neuro-tunnel")) items.push("Neuro Tunnel")
        if (featureFlags.isEnabled("scene-asteroids")) items.push("Asteroids")
        return items
    }
    onActiveSceneChanged: {
        if (activeScene === "Imported Model" && appSettings.customModelUrl.length === 0) {
            activeScene = "PBR Sphere"
            return
        }
        appSettings.currentScene = activeScene
        if (["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone"].indexOf(activeScene) < 0)
            appSettings.pixelModelMode = false
        viewerYawDelta = 0
        viewerTiltDelta = 0
        autoRotationReady = false
        if (isModelAssetScene(activeScene) && appSettings.modelViewerSettings.autoRotate)
            autoRotateDelayTimer.restart()
    }
    Timer {
        id: autoRotateDelayTimer
        interval: Math.max(0, appSettings.modelViewerSettings.autoRotateDelay * 1000)
        repeat: false
        running: root.isModelAssetScene(root.activeScene) && appSettings.modelViewerSettings.autoRotate
        onTriggered: root.autoRotationReady = true
    }
    property var themes: ["Liquid Glass", "Black Aura", "Midnight", "Aurora", "Neon Pulse", "Minimal", "Sunset Ember", "Arctic", "Graphite Lime", "Rose Quartz", "Oceanic"]
    function tr(ru, en) { return appSettings.language === "ru" ? ru : en }
    function applyBuiltinPreset(index) {
        const i = (index + root.presets.length) % root.presets.length
        root.builtinPresetIndex = i
        root.activeScene = i === 1 ? "Ocean" : i === 3 ? "Black Hole"
            : i === 5 ? "Planet" : i === 9 ? "Neuro Tunnel"
            : (i === 4 || i === 11) ? "Particles" : i === 12 ? "Asteroids" : "PBR Sphere"
        appSettings.weatherRain = i === 10
        appSettings.weatherSnow = i === 10
        appSettings.weatherFog = i === 2 || i === 5
        appSettings.weatherAurora = i === 2
        if (i === 0) {
            appSettings.theme = "liquid"; appSettings.sceneColor = "#6e9fff"
            appSettings.sceneMetalness = 0.72; appSettings.sceneRoughness = 0.19
        } else if (i === 1) {
            appSettings.theme = "aurora"; appSettings.sceneColor = "#167ebc"
            appSettings.sceneMetalness = 0.58; appSettings.sceneRoughness = 0.22
        } else if (i === 2 || i === 5) {
            appSettings.theme = "aurora"; appSettings.sceneColor = i === 2 ? "#42cfa8" : "#368c64"
            appSettings.sceneMetalness = 0.18; appSettings.sceneRoughness = 0.58
        } else if (i === 3) {
            appSettings.theme = "midnight"; appSettings.sceneColor = "#171b2b"
            appSettings.sceneMetalness = 1.0; appSettings.sceneRoughness = 0.02
        } else if (i === 4 || i === 9 || i === 11 || i === 12) {
            appSettings.theme = "neon"; appSettings.sceneColor = "#d66cff"
            appSettings.sceneMetalness = 0.82; appSettings.sceneRoughness = 0.14
        } else if (i === 8) {
            appSettings.theme = "minimal"; appSettings.sceneColor = "#aebbd0"
            appSettings.sceneMetalness = 0.05; appSettings.sceneRoughness = 0.62
        } else if (i === 10) {
            appSettings.theme = "midnight"; appSettings.sceneColor = "#d7e8f5"
            appSettings.sceneMetalness = 0.16; appSettings.sceneRoughness = 0.42
        } else {
            appSettings.theme = "liquid"; appSettings.sceneColor = "#e3a65b"
            appSettings.sceneMetalness = 0.22; appSettings.sceneRoughness = 0.46
        }
        root.activePage = "studio"
    }
    function updateBatteryProfile() {
        if (systemMonitor.onBattery && featureFlags.isEnabled("battery-profile")) {
            if (!root.batteryMode)
                root.performanceBeforeBattery = appSettings.performance
            root.batteryMode = true
            appSettings.performance = "eco"
        } else if (root.batteryMode) {
            root.batteryMode = false
            if (root.performanceBeforeBattery.length > 0)
                appSettings.performance = root.performanceBeforeBattery
            root.performanceBeforeBattery = ""
        }
    }
    function updateAutoPause() {
        root.autoPaused =
            (featureFlags.isEnabled("fullscreen-pause") && systemMonitor.fullscreenAppActive) ||
            (featureFlags.isEnabled("auto-pause") && systemMonitor.idleSeconds >= 600)
    }
    function applySavedWorkspace() {
        const name = productivityManager.workspace
        if (name === "Игры") {
            appSettings.theme = "neon"; appSettings.performance = "ultra"; root.activeScene = "Particles"
            featureFlags.setEnabled("audio-reactive", true); featureFlags.setEnabled("widget-system-monitor", true)
        } else if (name === "Учёба") {
            appSettings.theme = "arctic"; appSettings.performance = "balanced"; root.activeScene = "PBR Sphere"
            featureFlags.setEnabled("widget-pomodoro", true); featureFlags.setEnabled("widget-calendar", true)
        } else if (name === "Работа") {
            appSettings.theme = "midnight"; appSettings.performance = "balanced"; root.activeScene = "PBR Sphere"
            featureFlags.setEnabled("widget-clock", true); featureFlags.setEnabled("widget-quote", true)
        } else if (name === "Отдых") {
            appSettings.theme = "aurora"; appSettings.performance = "balanced"; root.activeScene = "Ocean"
            appSettings.weatherAurora = true; featureFlags.setEnabled("widget-music", true)
        }
    }
    Component.onCompleted: {
        root.applySavedWorkspace()
        root.updateAutoPause()
        root.updateBatteryProfile()
        root.taskSnapshot = productivityManager.tasks
        if (notificationManager.notifications.length === 0)
            notificationManager.addNotification("system", "poidester", root.tr("Нативная версия успешно запущена.", "Native desktop session started."))
    }
    Connections {
        target: productivityManager
        function onTasksChanged() {
            const current = productivityManager.tasks
            const previous = root.taskSnapshot
            for (let i = 0; i < Math.min(current.length, previous.length); ++i) {
                if (!previous[i].done && current[i].done)
                    notificationManager.addNotification("productivity",
                        root.tr("Задача выполнена", "Task completed"), current[i].title)
            }
            root.taskSnapshot = current
        }
        function onQuietModeChanged() {
            if (!productivityManager.quietMode)
                notificationManager.addNotification("productivity",
                    root.tr("Тихий режим выключен", "Quiet Mode disabled"),
                    root.tr("Новые уведомления снова будут отображаться.", "New notifications are enabled again."))
        }
        function onWorkspaceChanged() {
            notificationManager.addNotification("productivity",
                root.tr("Рабочее пространство изменено", "Workspace changed"), productivityManager.workspace)
        }
    }
    Connections {
        target: videoCapture
        function onRecordingChanged() {
            notificationManager.addNotification("capture",
                videoCapture.recording ? root.tr("Запись началась", "Recording started") : root.tr("Запись завершена", "Recording finished"),
                videoCapture.recording ? root.tr("Захват окна активен.", "Window capture is active.") : videoCapture.outputLocation)
        }
        function onErrorChanged() {
            if (videoCapture.error.length > 0)
                notificationManager.addNotification("error", root.tr("Ошибка записи", "Capture error"), videoCapture.error)
        }
    }
    Connections {
        target: systemMonitor
        function onFullscreenAppActiveChanged() { root.updateAutoPause() }
        function onIdleSecondsChanged() { root.updateAutoPause() }
        function onBatteryChanged() { root.updateBatteryProfile() }
    }
    Connections {
        target: featureFlags
        function onFeatureToggled(name, enabled) {
            if (name === "auto-pause" || name === "fullscreen-pause")
                root.updateAutoPause()
            if (name === "battery-profile")
                root.updateBatteryProfile()
            if (!enabled && ((name === "scene-ocean" && root.activeScene === "Ocean") ||
                             (name === "scene-planet" && root.activeScene === "Planet") ||
                             (name === "scene-black-hole" && root.activeScene === "Black Hole") ||
                             (name === "scene-particles" && root.activeScene === "Particles") ||
                             (name === "scene-neuro-tunnel" && root.activeScene === "Neuro Tunnel") ||
                             (name === "scene-asteroids" && root.activeScene === "Asteroids")))
                root.activeScene = "PBR Sphere"
        }
    }
    Connections {
        target: wallpaperManager
        function onOperationFailed(reason) {
            root.wallpaperError = reason
            notificationManager.addNotification("error", root.tr("Ошибка операции с обоями", "Wallpaper operation failed"), reason)
        }
    }
    // The FPS meter itself must not force a continuous render loop on
    // ordinary pages. Only sample while the interactive 3D viewport is active.
    FrameAnimation {
        id: renderFrameMeter
        running: root.visible && root.visibility !== Window.Minimized &&
                 !root.scenePaused && (root.activePage === "studio" || root.activePage === "models")
    }
    Timer {
        interval: 900
        repeat: true
        running: root.visible && root.visibility !== Window.Minimized &&
                 !root.scenePaused && (root.activePage === "studio" || root.activePage === "models")
        onTriggered: {
            if (root.previewFps > 0 && root.previewFps < 28) root.lowFpsMode = true
            else if (root.previewFps > 42) root.lowFpsMode = false
        }
    }
    Shortcut {
        sequence: "Ctrl+H"
        context: Qt.WindowShortcut
        onActivated: quickHub.opened ? quickHub.close() : quickHub.open()
    }
    Shortcut {
        sequence: "Ctrl+Shift+N"
        context: Qt.WindowShortcut
        onActivated: root.activePage = "notifications"
    }
    Shortcut {
        sequence: "Ctrl+Shift+M"
        context: Qt.WindowShortcut
        onActivated: productivityManager.toggleMinimalMode()
    }
    Shortcut {
        sequence: "Ctrl+Shift+H"
        context: Qt.WindowShortcut
        onActivated: root.interfaceVisible = !root.interfaceVisible
    }
    Shortcut {
        sequence: "Ctrl+Right"
        context: Qt.WindowShortcut
        onActivated: root.applyBuiltinPreset(root.builtinPresetIndex + 1)
    }
    Shortcut {
        sequence: "Ctrl+Left"
        context: Qt.WindowShortcut
        onActivated: root.applyBuiltinPreset(root.builtinPresetIndex - 1)
    }
    Shortcut {
        sequence: "Ctrl+Shift+E"
        context: Qt.WindowShortcut
        onActivated: {
            if (!featureFlags.isEnabled("video-capture")) return
            if (videoCapture.recording) videoCapture.stopRecording()
            else videoCapture.startRecording()
        }
    }
    Shortcut {
        sequence: "Ctrl+Z"
        context: Qt.WindowShortcut
        onActivated: if (featureFlags.isEnabled("undo-redo")) appSettings.undo()
    }
    Shortcut {
        sequence: "Ctrl+Y"
        context: Qt.WindowShortcut
        onActivated: if (featureFlags.isEnabled("undo-redo")) appSettings.redo()
    }
    Shortcut {
        sequence: "Ctrl+Shift+A"
        context: Qt.WindowShortcut
        onActivated: {
            if (audioReactive.active) audioReactive.stop()
            else if (featureFlags.isEnabled("audio-reactive")) audioReactive.start()
        }
    }
    Shortcut {
        sequence: "Ctrl+Space"
        context: Qt.WindowShortcut
        onActivated: root.previewPaused = !root.previewPaused
    }
    Shortcut {
        sequence: "Ctrl+S"
        context: Qt.WindowShortcut
        onActivated: appSettings.savePreset(
            "Quick Save " + new Date().toLocaleTimeString(),
            root.activeScene, appSettings.theme, appSettings.sceneColor,
            appSettings.sceneMetalness, appSettings.sceneRoughness,
            appSettings.weatherRain, appSettings.weatherSnow,
            appSettings.weatherFog, appSettings.weatherAurora)
    }
    // The selected visual theme is applied to the native Qt interface, not just stored.
    property color themeAccent: appSettings.accentColor
    property color themeSelection: Qt.darker(themeAccent, 2.0)
    property color themeSurface: appSettings.theme === "black-aura" ? "#090a0f"
        : appSettings.theme === "liquid-glass" || appSettings.theme === "liquid" ? "#162b40"
        : appSettings.theme === "midnight" ? "#111e32"
        : appSettings.theme === "aurora" ? "#142d27"
        : appSettings.theme === "neon" ? "#271433"
        : appSettings.theme === "minimal" ? "#151b25"
        : appSettings.theme === "sunset" ? "#3a2024"
        : appSettings.theme === "arctic" ? "#19394a"
        : appSettings.theme === "graphite" ? "#242b1f"
        : appSettings.theme === "rose" ? "#3b2538"
        : appSettings.theme === "oceanic" ? "#173740" : "#111b2c"
    property color themeWindow: appSettings.theme === "black-aura" ? "#030408" : appSettings.theme === "liquid-glass" || appSettings.theme === "liquid" ? "#0a1422" : appSettings.theme === "aurora" ? "#081711"
        : appSettings.theme === "neon" ? "#160b20"
        : appSettings.theme === "minimal" ? "#10141b"
        : appSettings.theme === "midnight" ? "#07121d"
        : appSettings.theme === "sunset" ? "#1b1017"
        : appSettings.theme === "arctic" ? "#091722"
        : appSettings.theme === "graphite" ? "#10150f"
        : appSettings.theme === "rose" ? "#180f1a"
        : appSettings.theme === "oceanic" ? "#07171e" : "#0a0e18"

    property color themeSurfaceGlass: Qt.rgba(themeSurface.r, themeSurface.g, themeSurface.b, appSettings.surfaceOpacity)
    property color themePanel: appSettings.theme === "black-aura" ? Qt.rgba(0.045,0.05,0.075,0.94) : appSettings.cardStyle === "solid" ? Qt.lighter(themeSurface, 1.14) : appSettings.cardStyle === "outline" ? Qt.rgba(themeSurface.r, themeSurface.g, themeSurface.b, 0.12) : Qt.rgba(Qt.lighter(themeSurface, 1.10).r, Qt.lighter(themeSurface, 1.10).g, Qt.lighter(themeSurface, 1.10).b, appSettings.surfaceOpacity)
    property color themeCard: appSettings.theme === "black-aura" ? Qt.rgba(0.075,0.08,0.12,0.96) : appSettings.cardStyle === "solid" ? Qt.lighter(themeSurface, 1.22) : appSettings.cardStyle === "outline" ? Qt.rgba(Qt.lighter(themeSurface, 1.22).r, Qt.lighter(themeSurface, 1.22).g, Qt.lighter(themeSurface, 1.22).b, 0.10) : Qt.rgba(Qt.lighter(themeSurface, 1.22).r, Qt.lighter(themeSurface, 1.22).g, Qt.lighter(themeSurface, 1.22).b, appSettings.surfaceOpacity)
    property color themeBorder: appSettings.theme === "black-aura" ? Qt.rgba(0.48,0.36,0.88,0.54) : Qt.rgba(themeAccent.r, themeAccent.g, themeAccent.b, appSettings.cardStyle === "outline" ? 0.82 : appSettings.cardStyle === "solid" ? 0.24 : 0.42)
    function accentForTheme(id) {
        return id === "black-aura" ? "#9b78ff" : id === "liquid" || id === "liquid-glass" ? "#70d9ff" : id === "sunset" ? "#ff9a68" : id === "arctic" ? "#8bdcff"
            : id === "graphite" ? "#b7e36a" : id === "rose" ? "#f08bb4"
            : id === "oceanic" ? "#5fd7d0" : id === "aurora" ? "#42cfa8"
            : id === "neon" ? "#e17cff" : id === "minimal" ? "#c4d2e6"
            : id === "midnight" ? "#58b8e8" : "#78a8ff"
    }
    Connections {
        target: appSettings
        function onThemeChanged() {
            const nextAccent = root.accentForTheme(appSettings.theme)
            if (appSettings.accentColor.toString().toLowerCase() !== nextAccent.toLowerCase())
                appSettings.accentColor = nextAccent
        }
    }
    Behavior on themeAccent { ColorAnimation { duration: 420; easing.type: Easing.InOutCubic } }
    Behavior on themeWindow { ColorAnimation { duration: 520; easing.type: Easing.InOutCubic } }
    Behavior on themeSurface { ColorAnimation { duration: 460; easing.type: Easing.InOutCubic } }
    Behavior on themePanel { ColorAnimation { duration: 460; easing.type: Easing.InOutCubic } }
    Behavior on themeCard { ColorAnimation { duration: 460; easing.type: Easing.InOutCubic } }

    Rectangle {
        anchors.fill: parent; radius: appSettings.cornerRadius; color: root.themeWindow
        border.color: root.themeBorder; border.width: 1; clip: true
        // Native Qt Quick 3D viewport remains behind all interactive controls.
        View3D {
            anchors.fill: parent
            visible: root.activePage === "studio" || root.activePage === "models"
            camera: camera
            environment: ExtendedSceneEnvironment {
                id: sceneEnvironment
                backgroundMode: SceneEnvironment.Color
                clearColor: root.themeWindow
                exposure: appSettings.modelViewerSettings.exposure
                probeExposure: appSettings.modelViewerSettings.environmentIntensity
                lightProbe: appSettings.environmentMapUrl.length > 0 ? environmentTexture : null
                antialiasingMode: appSettings.performance === "ultra" && !root.lowFpsMode ? SceneEnvironment.MSAA : SceneEnvironment.NoAA
                glowEnabled: appSettings.performance === "ultra" && !root.lowFpsMode && appSettings.postGlowEnabled
                glowBloom: 0.32
                glowIntensity: appSettings.postGlowIntensity
                glowStrength: 1.15
                vignetteEnabled: appSettings.performance === "ultra" && !root.lowFpsMode && appSettings.postVignetteEnabled
                vignetteStrength: appSettings.postVignetteStrength * 15.0
                vignetteRadius: 0.38
                vignetteColor: "#050812"
                colorAdjustmentsEnabled: appSettings.performance === "ultra" && !root.lowFpsMode && appSettings.postColorAdjustmentsEnabled
                adjustmentSaturation: 1.18
                adjustmentContrast: 1.06
                fxaaEnabled: appSettings.performance === "ultra" && !root.lowFpsMode
            }
            Texture { id: environmentTexture; source: appSettings.environmentMapUrl }
            Node {
                id: cameraRig
                eulerRotation: Qt.vector3d(appSettings.modelViewerSettings.tilt + root.viewerTiltDelta,
                                           appSettings.modelViewerSettings.startAngle + root.viewerYawDelta, 0)
                PerspectiveCamera {
                    id: camera
                    position: Qt.vector3d(0, 0, root.cameraDistance)
                    clipFar: 5000
                }
            }
            Texture { id: sceneTexture; source: appSettings.sceneTextureUrl }
            DirectionalLight {
                eulerRotation.x: -35; eulerRotation.y: -25
                brightness: 3.0 * appSettings.modelLightIntensity * appSettings.modelViewerSettings.environmentIntensity
                castsShadow: root.isModelAssetScene(root.activeScene) && appSettings.performance === "ultra"
                shadowFactor: appSettings.modelViewerSettings.shadowOpacity * 100
                shadowMapQuality: Light.ShadowMapQualityLow
                softShadowQuality: Light.PCF4
                pcfFactor: 2.0
            }
            PointLight { position: Qt.vector3d(-180, 160, 180); color: "#ffffff"; brightness: 105 * appSettings.modelLightIntensity * appSettings.modelViewerSettings.environmentIntensity }
            PointLight { position: Qt.vector3d(150, -110, 110); color: root.themeAccent; brightness: 38 * appSettings.modelLightIntensity * appSettings.modelViewerSettings.environmentIntensity }
            PrincipledMaterial {
                id: standardSphereMaterial
                baseColor: root.activeScene === "Ocean" ? "#167ebc" : root.activeScene === "Planet" ? "#368c64" : appSettings.sceneColor
                baseColorMap: appSettings.sceneTextureUrl.length > 0 ? sceneTexture : null
                metalness: appSettings.sceneMetalness
                roughness: appSettings.sceneRoughness
                emissiveFactor: Qt.vector3d(0.12 + audioReactive.bass*0.28,0.18 + audioReactive.mid*0.30,0.32 + audioReactive.high*0.42)
            }
            CustomMaterial {
                id: customSphereMaterial
                shadingMode: CustomMaterial.Shaded
                fragmentShader: shaderCompiler.appliedShaderUrl
            }
            Model {
                id: sphere
                source: "#Sphere"; visible: !appSettings.pixelModelMode && (root.activeScene === "PBR Sphere" || root.activeScene === "Planet" || root.activeScene === "Ocean")
                scale: (root.activeScene === "Ocean" ? Qt.vector3d(2.2, 0.18, 2.2) : root.activeScene === "Planet" ? Qt.vector3d(1.7, 1.7, 1.7) : Qt.vector3d(1.82, 1.82, 1.82)) * appSettings.modelScale * (1.0 + audioReactive.average * 0.25)
                materials: [shaderCompiler.hasAppliedShader ? customSphereMaterial : standardSphereMaterial]
                NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 30000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
                NumberAnimation on position.y { from:-9; to:9; duration:6800; loops:Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode; easing.type:Easing.InOutSine }
            }
            Model {
                source: "#Sphere"; visible: !appSettings.pixelModelMode && root.activeScene === "PBR Sphere"; scale: Qt.vector3d(1.58,1.58,1.58)
                materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: root.themeAccent; emissiveFactor: Qt.vector3d(0.24,0.36,0.62); opacity: 0.20; cullMode: PrincipledMaterial.NoCulling }
            }
            Model {
                visible: !appSettings.pixelModelMode && (root.activeScene === "PBR Sphere" || root.activeScene === "Planet" || root.activeScene === "Ocean")
                source: "#Torus"
                scale: Qt.vector3d(2.18, 2.18, 2.18)
                eulerRotation: Qt.vector3d(68, 0, 18)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    baseColor: root.themeAccent
                    emissiveFactor: Qt.vector3d(0.42, 0.62, 1.0)
                    metalness: 0.35
                    roughness: 0.22
                }
                NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 26000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
            }
            Model {
                visible: root.activeScene === "PBR Sphere" || root.activeScene === "Planet" || root.activeScene === "Ocean"
                source: "#Torus"
                scale: Qt.vector3d(2.42, 2.42, 2.42)
                eulerRotation: Qt.vector3d(112, 0, -24)
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    baseColor: "#6ee7ff"
                    emissiveFactor: Qt.vector3d(0.28, 0.52, 0.92)
                    metalness: 0.25
                    roughness: 0.18
                }
                NumberAnimation on eulerRotation.z { from: -24; to: 336; duration: 34000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
            }
            Model {
                visible: !appSettings.pixelModelMode && root.activeScene === "Black Hole"
                source: "#Sphere"; scale: Qt.vector3d(1.45,1.45,1.45)
                materials: PrincipledMaterial { baseColor: "#02030a"; metalness: 1; roughness: 0.02 }
            }
            Model {
                visible: !appSettings.pixelModelMode && root.activeScene === "Black Hole"
                source: "#Sphere"; scale: Qt.vector3d(1.9,0.10,1.9); eulerRotation.x: 18
                materials: PrincipledMaterial { baseColor: "#d16bff"; emissiveFactor: Qt.vector3d(0.8,0.08,1.0); metalness: 0.7; roughness: 0.18 }
                NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 9000; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
            }
            Model {
                visible: !appSettings.pixelModelMode && root.activeScene === "Planet"
                source: "#Sphere"
                position: Qt.vector3d(145, 75, -15)
                scale: Qt.vector3d(0.24, 0.24, 0.24)
                materials: PrincipledMaterial { baseColor: "#c5d4e8"; metalness: 0.08; roughness: 0.82 }
                NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 14000; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
            }


            ProceduralShowcase {
                visible: root.isShowcaseModelScene(root.activeScene)
                modelName: root.activeScene
                lowQuality: root.lowFpsMode || appSettings.performance === "eco"
                offsetX: appSettings.modelViewerSettings.offsetX
                offsetY: appSettings.modelViewerSettings.offsetY
                offsetZ: appSettings.modelViewerSettings.offsetZ
                objectRotation: Qt.vector3d(appSettings.modelViewerSettings.rotationX, appSettings.modelViewerSettings.rotationY, appSettings.modelViewerSettings.rotationZ)
                modelScale: appSettings.modelScale
                rotationSpeed: appSettings.modelRotationSpeed
                metalness: appSettings.sceneMetalness
                roughness: appSettings.sceneRoughness
                paused: root.scenePaused
            }

            RuntimeLoader {
                id: importedModel
                visible: root.isBuiltinModelScene(root.activeScene) || (root.activeScene === "Imported Model" && appSettings.customModelUrl.length > 0)
                source: root.isBuiltinModelScene(root.activeScene) ? root.builtinModelUrls[root.activeScene] : appSettings.customModelUrl
                onStatusChanged: {
                    if (status === RuntimeLoader.Success) {
                        root.importedModelStatus = "success"
                        root.importedModelError = ""
                    } else if (status === RuntimeLoader.Error) {
                        root.importedModelStatus = "error"
                        root.importedModelError = errorString
                    } else {
                        root.importedModelStatus = (root.isBuiltinModelScene(root.activeScene) || appSettings.customModelUrl.length > 0) ? "loading" : "empty"
                        root.importedModelError = ""
                    }
                }
                property real modelExtent: Math.max(bounds.maximum.x - bounds.minimum.x,
                                                    bounds.maximum.y - bounds.minimum.y,
                                                    bounds.maximum.z - bounds.minimum.z)
                property real fitScale: modelExtent > 0.001 ? 180 / modelExtent : 1
                property real floatPhase: 0
                property real autoYaw: 0
                eulerRotation.x: appSettings.modelViewerSettings.rotationX
                eulerRotation.y: appSettings.modelViewerSettings.rotationY + autoYaw
                eulerRotation.z: appSettings.modelViewerSettings.rotationZ
                position: Qt.vector3d(
                    appSettings.modelViewerSettings.offsetX * 100
                        - (bounds.maximum.x + bounds.minimum.x) * 0.5 * fitScale,
                    appSettings.modelViewerSettings.offsetY * 100 + floatPhase * 6
                        - (bounds.maximum.y + bounds.minimum.y) * 0.5 * fitScale,
                    appSettings.modelViewerSettings.offsetZ * 100
                        - (bounds.maximum.z + bounds.minimum.z) * 0.5 * fitScale)
                scale: Qt.vector3d(1,1,1) * fitScale * appSettings.modelScale
                NumberAnimation on autoYaw {
                    from: 0; to: 360
                    duration: 36000 / appSettings.modelViewerSettings.autoRotateSpeed
                    loops: Animation.Infinite
                    running: visible && !root.scenePaused && !root.lowFpsMode && appSettings.modelViewerSettings.autoRotate && root.autoRotationReady
                }
                NumberAnimation on floatPhase {
                    from: -1; to: 1; duration: 3600
                    loops: Animation.Infinite
                    easing.type: Easing.InOutSine
                    running: visible && !root.scenePaused && !root.lowFpsMode && appSettings.modelViewerSettings.floating
                }
            }


            Model {
                visible: root.isModelAssetScene(root.activeScene)
                source: "#Rectangle"
                position: Qt.vector3d(appSettings.modelViewerSettings.offsetX * 100,
                    appSettings.modelViewerSettings.offsetY * 100
                    + (importedModel.bounds.minimum.y
                       - (importedModel.bounds.maximum.y + importedModel.bounds.minimum.y) * 0.5)
                      * importedModel.fitScale - 5, appSettings.modelViewerSettings.offsetZ * 100)
                eulerRotation.x: -90
                scale: Qt.vector3d(4.0, 4.0, 4.0)
                receivesShadows: true
                castsShadows: false
                materials: PrincipledMaterial {
                    baseColor: root.themeWindow
                    roughness: 1.0
                    opacity: 0.16
                }
            }
            Model {
                id: importedModelContactShadow
                visible: root.isModelAssetScene(root.activeScene) && appSettings.modelViewerSettings.shadowOpacity > 0
                source: "#Cylinder"
                position: Qt.vector3d(appSettings.modelViewerSettings.offsetX * 100,
                    appSettings.modelViewerSettings.offsetY * 100
                    + (importedModel.bounds.minimum.y
                       - (importedModel.bounds.maximum.y + importedModel.bounds.minimum.y) * 0.5)
                      * importedModel.fitScale - 4, appSettings.modelViewerSettings.offsetZ * 100)
                scale: Qt.vector3d(importedModel.modelExtent > 0.001 ? importedModel.fitScale * importedModel.modelExtent * 0.0062 : 1.25,
                                   0.006,
                                   importedModel.modelExtent > 0.001 ? importedModel.fitScale * importedModel.modelExtent * 0.0062 : 1.25) * appSettings.modelScale
                materials: PrincipledMaterial {
                    lighting: PrincipledMaterial.NoLighting
                    baseColor: "#05070d"
                    opacity: appSettings.modelViewerSettings.shadowOpacity
                    cullMode: PrincipledMaterial.NoCulling
                }
            }
            Model { visible: !appSettings.pixelModelMode && root.activeScene === "Cube"; source: "#Cube"; scale: Qt.vector3d(1.55,1.55,1.55) * appSettings.modelScale; materials: [standardSphereMaterial]; NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 18000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode } }
            Model { visible: !appSettings.pixelModelMode && root.activeScene === "Torus"; source: "#Torus"; scale: Qt.vector3d(2.05,2.05,2.05) * appSettings.modelScale; materials: [standardSphereMaterial]; NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 15000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode } }
            Model { visible: !appSettings.pixelModelMode && root.activeScene === "Cylinder"; source: "#Cylinder"; scale: Qt.vector3d(1.55,1.8,1.55) * appSettings.modelScale; materials: [standardSphereMaterial]; NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 17000 / appSettings.modelRotationSpeed; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode } }
            Model { visible: !appSettings.pixelModelMode && root.activeScene === "Cone"; source: "#Cone"; scale: Qt.vector3d(1.65,1.9,1.65) * appSettings.modelScale; materials: [standardSphereMaterial]; NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 17000; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode } }
            Repeater3D {
                model: appSettings.pixelModelMode ? root.visibleVoxelIndices : []
                delegate: Model {
                    required property int modelData
                    property real voxelHalf: (root.voxelDimension - 1) * 0.5
                    property real gx: (modelData % root.voxelDimension) - voxelHalf
                    property real gy: (Math.floor(modelData / root.voxelDimension) % root.voxelDimension) - voxelHalf
                    property real gz: Math.floor(modelData / (root.voxelDimension * root.voxelDimension)) - voxelHalf
                    source: "#Cube"
                    position: Qt.vector3d(gx * (29 - (root.voxelDimension - 5) * 3), gy * (29 - (root.voxelDimension - 5) * 3), gz * (29 - (root.voxelDimension - 5) * 3))
                    scale: Qt.vector3d(0.14, 0.14, 0.14) * appSettings.modelScale
                    materials: PrincipledMaterial {
                        baseColor: root.activeScene === "Voxel Hero"
                            ? (gy > voxelHalf * 0.38 ? "#ffcf91" : gy < -voxelHalf * 0.42 ? "#4c77c9" : "#9b6bd5")
                            : root.activeScene === "Retro Console"
                                ? (gy > voxelHalf * 0.28 ? "#6fe0d1" : "#526078")
                                : root.activeScene === "Game Controller"
                                    ? ((gx > 0 && gy > 0) ? "#ff7894" : ((gx < 0 && gy > 0) ? "#7ed8ff" : "#687b98"))
                                    : (((modelData + Math.floor(modelData / 7)) % 4 === 0) ? "#c7a6ff" : root.themeAccent)
                        metalness: appSettings.sceneMetalness
                        roughness: appSettings.sceneRoughness
                        emissiveFactor: Qt.vector3d(0.08, 0.12, 0.24)
                    }
                }
            }
            Repeater3D {
                model: root.activeScene === "Neuro Tunnel" && featureFlags.isEnabled("scene-neuro-tunnel") ? (root.lowFpsMode ? 12 : 22) : 0
                delegate: Model {
                    required property int index
                    source: "#Cylinder"
                    position: Qt.vector3d(0, 0, 210 - index * 62)
                    scale: Qt.vector3d(1.35 + index * 0.045, 0.025, 1.35 + index * 0.045)
                    eulerRotation: Qt.vector3d(0, 0, index * 11)
                    materials: PrincipledMaterial { baseColor: index % 2 === 0 ? "#47d9ff" : "#c46bff"; emissiveFactor: Qt.vector3d(0.12, 0.35, 0.65); metalness: 0.55; roughness: 0.24 }
                    NumberAnimation on eulerRotation.z { from: index * 11; to: index * 11 + 360; duration: 5200 + index * 170; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
                }
            }
            Repeater3D {
                model: root.activeScene === "Asteroids" && featureFlags.isEnabled("scene-asteroids") ? (root.lowFpsMode ? 18 : 42) : 0
                delegate: Model {
                    required property int index
                    source: "#Sphere"
                    position: Qt.vector3d(Math.sin(index * 2.399) * (125 + (index % 5) * 13), Math.cos(index * 1.71) * (95 + (index % 7) * 9), Math.sin(index * 0.83) * 125)
                    scale: Qt.vector3d(0.08 + (index % 4) * 0.025, 0.08 + (index % 3) * 0.03, 0.08 + (index % 5) * 0.018)
                    materials: PrincipledMaterial { baseColor: index % 3 === 0 ? "#9aa7bb" : "#6e7890"; roughness: 0.92 }
                    NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 6000 + index * 310; loops: Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode }
                }
            }
            Repeater3D {
                model: root.activeScene === "Particles" && featureFlags.isEnabled("scene-particles") ? (root.lowFpsMode ? 12 : 28) : 0
                delegate: Model {
                    required property int index
                    source: "#Sphere"
                    position: Qt.vector3d(Math.sin(index*2.4)*190, Math.cos(index*1.7)*130, Math.cos(index*2.1)*90)
                    scale: Qt.vector3d(0.15,0.15,0.15)
                    materials: PrincipledMaterial { baseColor: index % 2 === 0 ? root.themeAccent : "#9deaff"; emissiveFactor: Qt.vector3d(0.42,0.62,1.0) }
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                hoverEnabled: true
                property real previousX: 0
                property real previousY: 0
                onPressed: function(mouse) {
                    previousX = mouse.x
                    previousY = mouse.y
                    if (root.isModelAssetScene(root.activeScene) && appSettings.modelViewerSettings.autoRotate) {
                        root.autoRotationReady = false
                        autoRotateDelayTimer.restart()
                    }
                }
                onPositionChanged: function(mouse) {
                    if (!(mouse.buttons & Qt.LeftButton)) return
                    const dx = mouse.x - previousX
                    const dy = mouse.y - previousY
                    previousX = mouse.x
                    previousY = mouse.y
                    root.viewerYawDelta += dx * 0.45
                    root.viewerTiltDelta = Math.max(-35, Math.min(65, root.viewerTiltDelta + dy * 0.35))
                }
                onReleased: {
                    if ((root.isModelAssetScene(root.activeScene)) && appSettings.modelViewerSettings.autoRotate)
                        autoRotateDelayTimer.restart()
                }
                onWheel: function(wheel) {
                    root.cameraDistance = Math.max(180, Math.min(900, root.cameraDistance - wheel.angleDelta.y * 0.28))
                }
            }
        }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: "#171e35"; } GradientStop { position: 1; color: "#070a12"; } } opacity: 0.14 }
        Rectangle {
            anchors.fill: parent
            visible: appSettings.weatherFog && featureFlags.isEnabled("weather-fog")
            color: "#9bb6cf"
            opacity: 0.10
        }
        Rectangle {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.9
            height: parent.height * 0.48
            visible: appSettings.weatherAurora && featureFlags.isEnabled("weather-aurora")
            opacity: 0.28
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: visible && !root.scenePaused && !root.lowFpsMode
                NumberAnimation { to:0.38; duration:5200; easing.type:Easing.InOutSine }
                NumberAnimation { to:0.18; duration:5200; easing.type:Easing.InOutSine }
            }
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#183e58" }
                GradientStop { position: 0.45; color: "#236e64" }
                GradientStop { position: 1.0; color: "#10172b" }
            }
        }
        Repeater {
            model: appSettings.weatherRain && featureFlags.isEnabled("weather-rain") ? 34 : 0
            delegate: Rectangle {
                required property int index
                width: 2
                height: 24 + (index % 5) * 5
                radius: 1
                x: (index * 79 + 23) % Math.max(1, root.width)
                color: "#a9d8ff"
                rotation: -12
                opacity: 0.42
                NumberAnimation on y {
                    from: -70
                    to: root.height + 70
                    duration: 850 + (index % 8) * 115
                    loops: Animation.Infinite
                    running: visible && !root.scenePaused && !root.lowFpsMode
                }
            }
        }
        Repeater {
            model: appSettings.weatherSnow && featureFlags.isEnabled("weather-snow") ? 30 : 0
            delegate: Rectangle {
                required property int index
                width: 4 + (index % 4) * 2
                height: width
                radius: width / 2
                x: (index * 97 + 31) % Math.max(1, root.width)
                color: "#e5f4ff"
                opacity: 0.72
                rotation: 12
                NumberAnimation on rotation { from:8; to:16; duration:3200+(index%5)*360; loops:Animation.Infinite; running: visible && !root.scenePaused && !root.lowFpsMode; easing.type:Easing.InOutSine }
                NumberAnimation on y {
                    from: -35
                    to: root.height + 35
                    duration: 4200 + (index % 7) * 550
                    loops: Animation.Infinite
                    running: visible && !root.scenePaused && !root.lowFpsMode
                }
            }
        }

        // CRT and glitch overlays are lightweight QML layers over the 3D viewport.
        Item {
            anchors.fill: parent
            z: 2
            enabled: false
            visible: appSettings.postCrtEnabled
            Repeater {
                model: Math.ceil(root.height / 4)
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index * 4
                    width: root.width
                    height: 1
                    color: "#b8d7ff"
                    opacity: 0.13
                }
            }
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.color: "#8bb8ff"
                border.width: 1
                opacity: 0.12
            }
        }
        Item {
            anchors.fill: parent
            z: 3
            enabled: false
            visible: appSettings.postGlitchEnabled && appSettings.performance !== "eco"
            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    width: parent.width * (0.12 + ((index * 17) % 20) / 100)
                    height: 2 + index * 2
                    x: ((index * 137) % 80) / 100 * parent.width
                    y: parent.height * (0.2 + index * 0.23)
                    color: index % 2 === 0 ? "#65eaff" : "#ff5b9c"
                    opacity: appSettings.postGlitchIntensity * 0.22
                    SequentialAnimation on x {
                        loops: Animation.Infinite
                        running: visible && !root.scenePaused && !root.lowFpsMode
                        NumberAnimation { to: root.width * 0.58; duration: 90 + index * 45 }
                        NumberAnimation { to: root.width * 0.08; duration: 65 + index * 55 }
                    }
                }
            }
        }
        AmbientEffects {
            anchors.fill: parent
            z: 1
            effects: appSettings.backgroundEffects
            opacity: appSettings.backgroundEffectsIntensity
            accent: root.themeAccent
            motionEnabled: !root.scenePaused && root.visible && appSettings.performance !== "eco" && !root.lowFpsMode
        }
        ColumnLayout {
            z: 4
            anchors.left:parent.left; anchors.top:parent.top
            width:parent.width / appSettings.interfaceScale
            height:parent.height / appSettings.interfaceScale
            scale:appSettings.interfaceScale
            transformOrigin:Item.TopLeft
            spacing: 0; visible: root.interfaceVisible && !productivityManager.minimalMode
            // Custom frameless title bar
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 58
                color: root.themeSurfaceGlass; opacity: 1.0
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 22; anchors.rightMargin: 12; spacing: 12
                    ElectricLogo { Layout.preferredWidth: 36; Layout.preferredHeight: 36; accent: root.themeAccent; glowColor: "#62e5ff" }
                    HoverGradientText { Layout.preferredWidth: 108; Layout.preferredHeight: 26; text: "POIDESTER"; fontSize: 14; maxScale: 1.28 }
                    Text { text: "3D DESKTOP STUDIO"; color: "#7889a7"; font.pixelSize: 10; font.letterSpacing: 1.5 }
                    Item { Layout.fillWidth: true }
                    Text { text: root.batteryMode ? root.tr("●  ЭКО-РЕЖИМ","●  BATTERY ECO") : "●  ENGINE READY"; color: root.batteryMode ? "#e5bd70" : "#7eddb4"; font.pixelSize: 10; font.letterSpacing: 1 }
                    Item { Layout.fillWidth: true }
                    Repeater {
                        model: [{t:"—",a:0},{t:windowController.maximized?"❐":"□",a:1},{t:"×",a:2}]
                        delegate: PoidesterToolButton {
                            required property var modelData
                            width: 38
                            height: 34
                            text: modelData.t
                            accentColor: modelData.a === 2 ? "#e45d77" : root.themeAccent
                            onClicked: {
                                if (modelData.a === 0) windowController.minimize()
                                else if (modelData.a === 1) windowController.toggleMaximize()
                                else windowController.close()
                            }
                        }
                    }
                }
                MouseArea { anchors.fill: parent; anchors.rightMargin: 150; onPressed: windowController.startSystemMove(); }
            }
            RowLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
                // Left navigation
                Rectangle {
                    Layout.preferredWidth: appSettings.navigationStyle === "dock" ? 86 : 214; Layout.fillHeight: true; color: root.themeSurfaceGlass; opacity: 1.0
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 16; spacing: 10
                        Text { visible: appSettings.navigationStyle !== "dock"; text: root.tr("РАБОЧЕЕ ПРОСТРАНСТВО","WORKSPACE"); color: "#657895"; font.pixelSize: 10; font.bold: true; Layout.bottomMargin: 8 }
                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            ScrollBar.vertical: PoidesterScrollBar { policy: ScrollBar.AsNeeded }
                            ColumnLayout {
                                width: parent.width
                                spacing: 7
                            Repeater {
                                model: [{name:root.tr("Обзор","Overview"),key:"studio",ico:"◈"},{name:root.tr("Каталог обоев","Wallpaper gallery"),key:"gallery",ico:"▧"},{name:root.tr("Предпросмотр ПК","PC desktop preview"),key:"desktop",ico:"▣"},{name:root.tr("Фоны и эффекты","Background effects"),key:"effects",ico:"✺"},{name:root.tr("Сцены","Scenes"),key:"scenes",ico:"✧"}, {name:root.tr("3D-модели","3D Models"),key:"models",ico:"⬡"},{name:root.tr("Цветовая студия","Color Studio"),key:"color",ico:"◉"},{name:root.tr("Пресеты","Presets"),key:"presets",ico:"▦"},{name:root.tr("Погода","Weather"),key:"weather",ico:"☼"},{name:root.tr("Аудио","Audio Reactive"),key:"audio",ico:"♫"},{name:root.tr("Редактор шейдеров","Shader Lab"),key:"shader",ico:"⌘"},{name:root.tr("Мониторы","Displays"),key:"displays",ico:"▣"},{name:root.tr("Виджеты","Widgets"),key:"widgets",ico:"▦"},{name:root.tr("Макет виджетов","Widget layout"),key:"widget-layout",ico:"▤"}, {name:root.tr("Внешний вид","Appearance"),key:"appearance",ico:"◐"}, {name:root.tr("Уведомления","Notifications"),key:"notifications",ico:"◉"}, {name:root.tr("Продуктивность","Productivity"),key:"productivity",ico:"✦"},{name:root.tr("Диагностика","Diagnostics"),key:"diagnostics",ico:"⌁"}]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true; height: appSettings.navigationStyle === "dock" ? 54 : appSettings.uiDensity === "compact" ? 38 : appSettings.uiDensity === "spacious" ? 50 : 44; radius: appSettings.navigationStyle === "pill" || appSettings.navigationStyle === "gooey" ? 24 : 12
                                    color: root.activePage===modelData.key ? Qt.rgba(root.themeAccent.r,root.themeAccent.g,root.themeAccent.b,appSettings.navigationStyle === "gooey" ? 0.34 : 0.22) : "transparent"
                                    border.width: root.activePage===modelData.key && appSettings.navigationStyle === "glass" ? 1 : 0
                                    border.color: root.themeBorder
                                    scale: navMouseArea.containsMouse ? 1.025 : 1.0
                                    Behavior on color { ColorAnimation { duration: 240 } }
                                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                                    Row { anchors.fill: parent; anchors.leftMargin: appSettings.navigationStyle === "dock" ? 0 : 13; anchors.rightMargin: 6; spacing: 12
                                        Text { text: modelData.ico; color: root.activePage===modelData.key?root.themeAccent:"#8293ad"; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: appSettings.navigationStyle === "dock" ? 22 : 17; width: appSettings.navigationStyle === "dock" ? parent.width : implicitWidth; horizontalAlignment: appSettings.navigationStyle === "dock" ? Text.AlignHCenter : Text.AlignLeft }
                                        Text { visible: appSettings.navigationStyle !== "dock"; text: modelData.name; color: root.activePage===modelData.key?"#f1f6ff":"#9aa9c0"; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 13 }
                                        Rectangle {
                                            visible: modelData.key === "notifications" && notificationManager.unreadCount > 0
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: unreadBadge.implicitWidth + 10; height: 18; radius: 8; color: "#d45d82"
                                            Text { id: unreadBadge; anchors.centerIn: parent; text: notificationManager.unreadCount > 99 ? "99+" : notificationManager.unreadCount; color: "#ffffff"; font.pixelSize: 9; font.bold: true }
                                        }
                                    }
                                    MouseArea { id: navMouseArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.activePage=modelData.key }
                                }
                            }
    
                            }
                        }
                        Item { Layout.preferredHeight: 4 }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#26344a" }
                        Rectangle { Layout.fillWidth: true; height: 48; radius: 12; color: "#1c2a40"
                            Row { anchors.centerIn: parent; spacing: 9; Text { text: appSettings.navigationStyle === "dock" ? "⚙" : "⚙"; color:"#a8c9ff"; font.pixelSize: appSettings.navigationStyle === "dock" ? 22 : 14 } Text { visible: appSettings.navigationStyle !== "dock"; text:root.tr("Настройки интерфейса","Interface settings"); color:"#d7e4f7"; font.pixelSize:12 } }
                            MouseArea { anchors.fill: parent; onClicked: root.settingsOpen=true }
                        }
                        Text { visible: appSettings.navigationStyle !== "dock"; text: "POIDESTER  •  NATIVE"; color: "#586982"; font.pixelSize: 9; Layout.alignment: Qt.AlignHCenter }
                    }
                }
                // Main content
                ColumnLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 22; spacing: 18
                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout { spacing: 4
                            Text { text: root.activePage==="studio"?root.tr("Новый взгляд на рабочий стол","Your desktop, reimagined"):root.activePage==="gallery"?root.tr("Каталог живых обоев","Live wallpaper gallery"):root.activePage==="desktop"?root.tr("Предпросмотр рабочего стола ПК","PC desktop preview"):root.activePage==="effects"?root.tr("Фоны и эффекты","Background effects"):root.activePage==="color"?root.tr("Цветовая студия","Color Studio"):root.activePage==="presets"?root.tr("Пресеты","Presets"):root.activePage==="weather"?root.tr("Погода","Weather"):root.activePage==="shader"?root.tr("Редактор шейдеров","Shader Lab"):root.activePage==="displays"?root.tr("Мониторы","Displays"):root.activePage==="widgets"?root.tr("Виджеты рабочего стола","Desktop widgets"):root.activePage==="widget-layout"?root.tr("Редактор макета виджетов","Widget layout editor"):root.activePage==="appearance"?root.tr("Студия внешнего вида","Appearance studio"):root.activePage==="models"?root.tr("Студия 3D-моделей","3D model studio"):root.activePage==="notifications"?root.tr("Центр уведомлений","Notification center"):root.activePage==="productivity"?root.tr("Твоё пространство","Your workspace"):root.tr("Сцены","Scenes"); color:"#f2f6ff"; font.pixelSize:25; font.bold:true }
                            Text { text:root.tr("Создавайте 3D-сцены и живые обои","Create immersive scenes and live wallpapers"); color:"#8393ad"; font.pixelSize:12 }
                        }
                        Item { Layout.fillWidth:true }
                        Rectangle { width:126; height:40; radius:12; color:root.themeAccent
                            Text { anchors.centerIn:parent; text:root.tr("＋  Новая сцена","＋  New scene"); color:"white"; font.bold:true; font.pixelSize:12 }
                            MouseArea { anchors.fill:parent; onClicked: root.activePage="gallery" }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth:true; Layout.fillHeight:true; spacing:16
                        Rectangle {
                            Layout.fillWidth:true; Layout.fillHeight:true; radius:appSettings.cornerRadius
                            color:root.activePage === "studio" || root.activePage === "scenes"
                                ? Qt.rgba(root.themeSurface.r,root.themeSurface.g,root.themeSurface.b,0.20)
                                : root.themePanel
                            opacity:1.0; border.color:root.themeBorder
                            ColumnLayout { anchors.fill:parent; anchors.margins:18; spacing:14; visible:root.activePage !== "widgets" && root.activePage !== "gallery" && root.activePage !== "effects" && root.activePage !== "desktop" && root.activePage !== "widget-layout" && root.activePage !== "appearance" && root.activePage !== "notifications"
                                RowLayout { Layout.fillWidth:true
                                    Text { text:root.tr("ПРЕДПРОСМОТР","LIVE PREVIEW"); color:"#9bb1d1"; font.pixelSize:10; font.bold:true; font.letterSpacing:1.5 }
                                    Item { Layout.fillWidth:true }
                                    Text { text:"●  " + root.previewFps + " FPS"; color:root.previewFps >= 45 ? "#7eddb4" : "#e5bd70"; font.pixelSize:10 }
                                }
                                Item { Layout.fillWidth:true; Layout.fillHeight:true }
                                ColumnLayout { Layout.alignment:Qt.AlignHCenter; spacing:5
                                    Text { text:root.activeScene; color:"#f1f5ff"; font.pixelSize:19; font.bold:true; Layout.alignment:Qt.AlignHCenter }
                                    Text { text:root.tr("Предпросмотр 3D-сцены в реальном времени","Real-time 3D scene preview"); color:"#8192ad"; font.pixelSize:11; Layout.alignment:Qt.AlignHCenter }
                                }
                                RowLayout { Layout.alignment:Qt.AlignHCenter
                                    Rectangle { width:112;height:36;radius:10;color:root.themeAccent;Text{anchors.centerIn:parent;text:root.previewPaused?"▶  Resume":"Ⅱ  Pause";color:"white";font.pixelSize:11} MouseArea{anchors.fill:parent;onClicked:root.previewPaused=!root.previewPaused} }
                                    Rectangle { width:112;height:36;radius:10;color:"#1d2b40";Text{anchors.centerIn:parent;text:"⛶  Fullscreen";color:"#d5e2f5";font.pixelSize:11} MouseArea{anchors.fill:parent;onClicked:root.visibility=root.visibility===Window.FullScreen?Window.Windowed:Window.FullScreen} }
                                }
                            }
                            DiagnosticsPanel {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "diagnostics"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                            }
                            ProductivityPanel {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "productivity"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                                textColor: "#f2f6ff"
                                mutedColor: "#91a3bd"
                            }
                            WallpaperGallery {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "gallery"
                                language: appSettings.language
                                accent: root.themeAccent
                                panel: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                                scenes: root.scenes
                                selectedScene: root.activeScene
                                onSceneChosen: function(scene) {
                                    root.activeScene = scene
                                    appSettings.pixelModelMode = ["Voxel Hero", "Retro Console", "Game Controller"].indexOf(scene) >= 0
                                    root.activePage = "studio"
                                }
                            }
                            EffectsPanel {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "effects"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                                frameRate: root.previewFps
                            }
                            DesktopPreview {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "desktop"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                            }
                            WidgetsDashboard {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "widgets"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                textColor: "#f2f6ff"
                                mutedColor: "#91a3bd"
                                cornerRadius: appSettings.cornerRadius
                                monitorData: systemMonitor
                                frameRate: root.previewFps
                                musicData: nowPlaying
                                wallpaperData: wallpaperManager
                                flagsData: featureFlags
                                sceneName: root.activeScene
                                onOpenScenes: root.activePage = "scenes"
                                onOpenLayoutEditor: root.activePage = "widget-layout"
                            }
                            WidgetLayoutEditor {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "widget-layout"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                textColor: "#f2f6ff"
                                mutedColor: "#91a3bd"
                            }
                            ModelStudio {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "models"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                modelType: root.activeScene
                                importedStatus: root.importedModelStatus
                                importedError: root.importedModelError
                                models: root.scenes
                                cameraDistance: root.cameraDistance
                                onCameraDistanceRequested: function(distance) { root.cameraDistance = distance }
                                onModelSelected: function(modelName) { root.activeScene = modelName }
                                onResetViewRequested: {
                                    root.viewerYawDelta = 0
                                    root.viewerTiltDelta = 0
                                    root.cameraDistance = 430
                                    root.autoRotationReady = false
                                    if (root.isModelAssetScene(root.activeScene) && appSettings.modelViewerSettings.autoRotate)
                                        autoRotateDelayTimer.restart()
                                }
                            }
                            AppearanceStudio {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "appearance"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                            }
                            NotificationCenter {
                                anchors.fill: parent
                                anchors.margins: 16
                                visible: root.activePage === "notifications"
                                language: appSettings.language
                                accent: root.themeAccent
                                surface: root.themeCard
                                borderColor: root.themeBorder
                                cornerRadius: appSettings.cornerRadius
                            }
                        }
                        Rectangle {
                            Layout.preferredWidth:(root.activePage === "productivity" || root.activePage === "widget-layout" || root.activePage === "appearance" || root.activePage === "notifications" || root.activePage === "models" || root.activePage === "diagnostics") ? 0 : 268; Layout.fillHeight:true; visible:root.activePage !== "productivity" && root.activePage !== "gallery" && root.activePage !== "effects" && root.activePage !== "desktop" && root.activePage !== "widget-layout" && root.activePage !== "appearance" && root.activePage !== "notifications" && root.activePage !== "models" && root.activePage !== "diagnostics"; radius:appSettings.cornerRadius; color:root.themePanel; opacity:1.0; border.color:root.themeBorder
                            ColumnLayout { anchors.fill:parent; anchors.margins:17; spacing:13
                                Text { text:root.activePage === "weather" ? "WEATHER EFFECTS" : root.activePage === "widgets" ? "DESKTOP WIDGETS" : root.activePage === "gallery" ? "WALLPAPER GALLERY" : root.activePage === "desktop" ? "PC DESKTOP" : root.activePage === "effects" ? "AMBIENT EFFECTS" : "SCENE SETTINGS"; color:"#9bb1d1"; font.pixelSize:10; font.bold:true; font.letterSpacing:1.2 }
                                Text { visible:root.activePage !== "weather" && root.activePage !== "displays" && root.activePage !== "widgets"; text:root.tr("Выберите сцену","Choose a scene"); color:"#e9f0fc"; font.pixelSize:14; font.bold:true }
                                Text { visible:root.activePage === "weather"; text:root.tr("Атмосфера","Atmosphere"); color:"#e9f0fc"; font.pixelSize:14; font.bold:true }
                                HelpTip {
                                    visible:root.activePage === "weather"
                                    Layout.alignment:Qt.AlignRight
                                    title:root.tr("Погодные слои","Weather layers")
                                    description:root.tr("Дождь, снег, туман и северное сияние включаются независимо. Выключенные слои не создают свои QML-элементы сцены.","Rain, snow, fog and aurora can be toggled independently. Disabled layers do not create their scene QML items.")
                                    accentColor:root.themeAccent
                                }
                                Text { visible:root.activePage === "displays"; text:root.tr("Подключённые дисплеи","Connected displays"); color:"#e9f0fc"; font.pixelSize:14; font.bold:true }
                                Text { visible:root.activePage === "displays"; text:root.tr("Найдено экранов: ","Detected screens: ")+displayManager.screenCount; color:"#9bb1d1"; font.pixelSize:11 }
                                PoidesterComboBox {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    model:displayManager.screens
                                    textRole:"name"
                                    currentIndex:displayManager.activeScreenIndex
                                    onActivated:displayManager.activeScreenIndex=currentIndex
                                }
                                Rectangle {
                                    visible:root.activePage === "displays" && displayManager.screenCount > 0
                                    Layout.fillWidth:true
                                    height:94
                                    radius:11
                                    color:"#1a2940"
                                    Column {
                                        anchors.fill:parent
                                        anchors.margins:11
                                        spacing:6
                                        Text {
                                            text: displayManager.screens.length > displayManager.activeScreenIndex ? displayManager.screens[displayManager.activeScreenIndex].resolution : "—"
                                            color:"#f0f5ff"
                                            font.pixelSize:16
                                            font.bold:true
                                        }
                                        Text {
                                            text: displayManager.screens.length > displayManager.activeScreenIndex ? displayManager.screens[displayManager.activeScreenIndex].geometry : ""
                                            color:"#a8bad4"
                                            font.pixelSize:10
                                        }
                                        Text {
                                            text: displayManager.screens.length > displayManager.activeScreenIndex && displayManager.screens[displayManager.activeScreenIndex].primary ? root.tr("Основной дисплей","Primary display") : root.tr("Дополнительный дисплей","Secondary display")
                                            color:root.themeAccent
                                            font.pixelSize:10
                                        }
                                    }
                                }
                                PoidesterButton {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    text:root.tr("Обновить список экранов","Refresh displays")
                                    onClicked:displayManager.refresh()
                                }
                                PoidesterButton {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    enabled:Qt.platform.os === "windows" && featureFlags.isEnabled("live-wallpaper")
                                    text:root.tr("Запустить обои на выбранном экране","Start wallpaper on selected display")
                                    onClicked:{ root.wallpaperError=""; wallpaperManager.startSelected() }
                                }
                                PoidesterButton {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    enabled:Qt.platform.os === "windows" && featureFlags.isEnabled("live-wallpaper")
                                    text:root.tr("Запустить на всех экранах","Start on all displays")
                                    onClicked:{ root.wallpaperError=""; wallpaperManager.startAll() }
                                }
                                PoidesterButton {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    enabled:wallpaperManager.running
                                    text:root.tr("Остановить живые обои","Stop live wallpapers")
                                    onClicked:wallpaperManager.stopAll()
                                }
                                Text {
                                    visible:root.activePage === "displays" && wallpaperError.length > 0
                                    Layout.fillWidth:true
                                    wrapMode:Text.WordWrap
                                    text:wallpaperError
                                    color:"#ff9b9b"
                                    font.pixelSize:10
                                }
                                Text {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    wrapMode:Text.WordWrap
                                    text:root.tr("Активных обоев: ","Active wallpapers: ")+wallpaperManager.activeWallpaperCount
                                    color:root.themeAccent
                                    font.pixelSize:11
                                }
                                Text {
                                    visible:root.activePage === "displays"
                                    Layout.fillWidth:true
                                    wrapMode:Text.WordWrap
                                    text:root.tr("Живые 3D-обои размещаются в слое рабочего стола Windows. Для завершения работы используйте кнопку остановки.","Live 3D wallpapers are hosted in the Windows desktop layer. Use Stop live wallpapers to remove them.")
                                    color:"#8294af"
                                    font.pixelSize:10
                                }
                                Text { visible:root.activePage === "widgets"; text:root.tr("ВИДЖЕТЫ И МОДУЛИ","WIDGETS & MODULES"); color:"#9bb1d1"; font.pixelSize:10; font.bold:true; font.letterSpacing:1.1 }
                                Text { visible:root.activePage === "widgets"; text:root.tr("Включай нужные карточки. Данные обновляются автоматически.","Enable the cards you need. Live data refreshes automatically."); color:"#92a4bf"; font.pixelSize:11; wrapMode:Text.WordWrap; Layout.fillWidth:true }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Часы и время","Clock"); checked:featureFlags.isEnabled("widget-clock"); onToggled:featureFlags.setEnabled("widget-clock",checked); palette.windowText: "#e1eaf8" }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Календарь","Calendar"); checked:featureFlags.isEnabled("widget-calendar"); onToggled:featureFlags.setEnabled("widget-calendar",checked); palette.windowText:"#e1eaf8" }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Состояние системы","System status"); checked:featureFlags.isEnabled("widget-system-monitor"); onToggled:featureFlags.setEnabled("widget-system-monitor",checked); palette.windowText:"#e1eaf8" }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Сейчас играет","Now playing"); checked:featureFlags.isEnabled("widget-music"); onToggled:featureFlags.setEnabled("widget-music",checked); palette.windowText:"#e1eaf8" }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Мысль дня","Daily thought"); checked:featureFlags.isEnabled("widget-quote"); onToggled:featureFlags.setEnabled("widget-quote",checked); palette.windowText:"#e1eaf8" }
                                PoidesterCheckBox { visible:root.activePage === "widgets"; Layout.fillWidth:true; text:root.tr("Pomodoro","Pomodoro focus"); checked:featureFlags.isEnabled("widget-pomodoro"); onToggled:featureFlags.setEnabled("widget-pomodoro",checked); palette.windowText:"#e1eaf8" }
                                Text { visible:root.activePage === "audio"; text:root.tr("Реакция сцены на звук","Audio-reactive scene"); color:"#e9f0fc"; font.pixelSize:14; font.bold:true }
                                Text { visible:root.activePage === "audio" && nowPlaying.playing && featureFlags.isEnabled("widget-music"); text:(nowPlaying.artist.length > 0 ? nowPlaying.artist + " — " : "") + nowPlaying.title; color:"#b8d7ff"; font.pixelSize:11; wrapMode:Text.WordWrap; Layout.fillWidth:true }
                                HelpTip {
                                    visible:root.activePage === "audio"
                                    Layout.alignment:Qt.AlignRight
                                    title:root.tr("Аудио-анализ","Audio analysis")
                                    description:root.tr("FFT разделяет сигнал на низкие, средние и высокие частоты. Сейчас используется входное устройство; системный loopback будет добавлен отдельно.","FFT separates the signal into bass, mid and high bands. Select a microphone/input device or capture Windows playback with WASAPI loopback.")
                                    accentColor:root.themeAccent
                                }
                                Text { visible:root.activePage === "audio"; text:root.tr("Можно анализировать микрофон или системный звук через WASAPI Loopback. Для второго режима включи переключатель в настройках.","Analyze microphone input or system playback through WASAPI Loopback. Enable its switch in Settings for the second mode."); color:"#92a4bf"; font.pixelSize:10; wrapMode:Text.WordWrap; Layout.fillWidth:true }
                                PoidesterButton {
                                    visible:root.activePage === "audio"
                                    Layout.fillWidth:true
                                    enabled:featureFlags.isEnabled("audio-reactive") && !audioReactive.active
                                    text:root.tr("Анализ микрофона / входа","Analyze microphone / input")
                                    onClicked:audioReactive.start()
                                }
                                PoidesterButton {
                                    visible:root.activePage === "audio"
                                    Layout.fillWidth:true
                                    enabled:featureFlags.isEnabled("audio-reactive") && featureFlags.isEnabled("audio-loopback") && !audioReactive.active
                                    text:root.tr("Захват системного звука (WASAPI)","Capture system audio (WASAPI)")
                                    onClicked:audioReactive.startLoopback()
                                }
                                PoidesterButton {
                                    visible:root.activePage === "audio" && audioReactive.active
                                    Layout.fillWidth:true
                                    text:root.tr("Остановить анализ","Stop analysis")
                                    onClicked:audioReactive.stop()
                                }
                                Text { visible:root.activePage === "audio" && audioReactive.error.length > 0; text:audioReactive.error; color:"#ff9b9b"; font.pixelSize:10; wrapMode:Text.WordWrap; Layout.fillWidth:true }
                                Text { visible:root.activePage === "audio"; text:"Bass  "+Math.round(audioReactive.bass*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterProgressBar { visible:root.activePage === "audio"; Layout.fillWidth:true; from:0; to:1; value:audioReactive.bass }
                                Text { visible:root.activePage === "audio"; text:"Mid  "+Math.round(audioReactive.mid*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterProgressBar { visible:root.activePage === "audio"; Layout.fillWidth:true; from:0; to:1; value:audioReactive.mid }
                                Text { visible:root.activePage === "audio"; text:"High  "+Math.round(audioReactive.high*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterProgressBar { visible:root.activePage === "audio"; Layout.fillWidth:true; from:0; to:1; value:audioReactive.high }
                                Text { visible:root.activePage === "color"; text:root.tr("Основной цвет сцены","Scene base color"); color:"#e9f0fc"; font.pixelSize:14; font.bold:true }
                                PoidesterButton {
                                    visible:root.activePage === "color"
                                    Layout.fillWidth:true
                                    text:appSettings.sceneTextureUrl.length > 0 ? root.tr("Заменить текстуру","Replace texture") : root.tr("Импортировать текстуру","Import texture")
                                    onClicked:appSettings.importSceneTexture()
                                }
                                PoidesterButton {
                                    visible:root.activePage === "color"
                                    Layout.fillWidth:true
                                    text:appSettings.environmentMapUrl.length > 0 ? root.tr("Заменить HDRI окружение","Replace environment map") : root.tr("Импортировать HDRI окружение","Import environment map")
                                    onClicked:appSettings.importEnvironmentMap()
                                }
                                PoidesterButton {
                                    visible:root.activePage === "color" && appSettings.environmentMapUrl.length > 0
                                    Layout.fillWidth:true
                                    text:root.tr("Убрать HDRI окружение","Clear environment map")
                                    onClicked:appSettings.clearEnvironmentMap()
                                }
                                Text {
                                    visible:root.activePage === "color" && appSettings.environmentMapUrl.length > 0
                                    text:root.tr("Карта окружения активна для освещения PBR-сцены. Поддержка HDR/EXR зависит от декодера Qt на целевой системе.","Environment lighting is active for the PBR scene. HDR/EXR decoding depends on Qt image plugins on the target system.")
                                    color:"#8294af"; font.pixelSize:10; wrapMode:Text.WordWrap; Layout.fillWidth:true
                                }
                                PoidesterButton {
                                    visible:root.activePage === "color" && appSettings.sceneTextureUrl.length > 0
                                    Layout.fillWidth:true
                                    text:root.tr("Убрать текстуру","Remove texture")
                                    onClicked:appSettings.clearSceneTexture()
                                }
                                Text { visible:root.activePage === "color"; text:"Metalness  "+Math.round(appSettings.sceneMetalness*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterSlider { visible:root.activePage === "color"; Layout.fillWidth:true; from:0; to:1; value:appSettings.sceneMetalness; onMoved:appSettings.sceneMetalness=value }
                                Text { visible:root.activePage === "color"; text:"Roughness  "+Math.round(appSettings.sceneRoughness*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterSlider { visible:root.activePage === "color"; Layout.fillWidth:true; from:0.02; to:1; value:appSettings.sceneRoughness; onMoved:appSettings.sceneRoughness=value }
                                HelpTip {
                                    visible:root.activePage === "shader"
                                    Layout.alignment:Qt.AlignRight
                                    title:root.tr("Материалы PBR","PBR materials")
                                    description:root.tr("Металличность управляет отражениями, а шероховатость — шириной и мягкостью блика. Изменения применяются к активной 3D-сфере.","Metalness controls reflections; roughness controls highlight width and softness. Changes apply to the active 3D sphere.")
                                    accentColor:root.themeAccent
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("ПРОФИЛИ МАТЕРИАЛОВ PBR","PBR MATERIAL PROFILES")
                                    color:"#9bb1d1"
                                    font.pixelSize:10
                                    font.bold:true
                                    font.letterSpacing:1.1
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Выбери базовый профиль, затем настрой металличность и шероховатость. Изменения сразу применяются к 3D-сфере.","Choose a base profile, then tune metalness and roughness. Changes are applied to the 3D sphere immediately.")
                                    color:"#92a4bf"
                                    font.pixelSize:10
                                    wrapMode:Text.WordWrap
                                    Layout.fillWidth:true
                                }
                                PoidesterComboBox {
                                    id: materialProfile
                                    visible:root.activePage === "shader"
                                    Layout.fillWidth:true
                                    model:[root.tr("Жидкий металл","Liquid metal"),root.tr("Матовая керамика","Matte ceramic"),root.tr("Неоновое стекло","Neon glass"),root.tr("Обсидиан","Obsidian")]
                                    onActivated: {
                                        if (currentIndex === 0) {
                                            appSettings.sceneColor = "#6e9fff";
                                            appSettings.sceneMetalness = 0.96;
                                            appSettings.sceneRoughness = 0.08;
                                        } else if (currentIndex === 1) {
                                            appSettings.sceneColor = "#d5c9b8";
                                            appSettings.sceneMetalness = 0.04;
                                            appSettings.sceneRoughness = 0.82;
                                        } else if (currentIndex === 2) {
                                            appSettings.sceneColor = "#a65cff";
                                            appSettings.sceneMetalness = 0.62;
                                            appSettings.sceneRoughness = 0.16;
                                        } else {
                                            appSettings.sceneColor = "#171b2b";
                                            appSettings.sceneMetalness = 0.88;
                                            appSettings.sceneRoughness = 0.24;
                                        }
                                    }
                                }
                                Text { visible:root.activePage === "shader"; text:root.tr("Металличность","Metalness")+"  "+Math.round(appSettings.sceneMetalness*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterSlider { visible:root.activePage === "shader"; Layout.fillWidth:true; from:0; to:1; value:appSettings.sceneMetalness; onMoved:appSettings.sceneMetalness=value }
                                Text { visible:root.activePage === "shader"; text:root.tr("Шероховатость","Roughness")+"  "+Math.round(appSettings.sceneRoughness*100)+"%"; color:"#dce8f8"; font.pixelSize:11 }
                                PoidesterSlider { visible:root.activePage === "shader"; Layout.fillWidth:true; from:0.02; to:1; value:appSettings.sceneRoughness; onMoved:appSettings.sceneRoughness=value }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("ПОСТОБРАБОТКА СЦЕНЫ","SCENE POST-PROCESSING")
                                    color:"#9bb1d1"
                                    font.pixelSize:10
                                    font.bold:true
                                    font.letterSpacing:1.1
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Glow / Bloom","Glow / Bloom")
                                    checked:appSettings.postGlowEnabled
                                    onToggled:appSettings.postGlowEnabled=checked
                                }
                                Text {
                                    visible:root.activePage === "shader" && appSettings.postGlowEnabled
                                    text:root.tr("Интенсивность свечения","Glow intensity")+"  "+appSettings.postGlowIntensity.toFixed(1)
                                    color:"#dce8f8"
                                    font.pixelSize:11
                                }
                                PoidesterSlider {
                                    visible:root.activePage === "shader" && appSettings.postGlowEnabled
                                    Layout.fillWidth:true
                                    from:0
                                    to:4
                                    value:appSettings.postGlowIntensity
                                    onMoved:appSettings.postGlowIntensity=value
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Vignette","Vignette")
                                    checked:appSettings.postVignetteEnabled
                                    onToggled:appSettings.postVignetteEnabled=checked
                                }
                                Text {
                                    visible:root.activePage === "shader" && appSettings.postVignetteEnabled
                                    text:root.tr("Сила виньетки","Vignette strength")+"  "+Math.round(appSettings.postVignetteStrength*100)+"%"
                                    color:"#dce8f8"
                                    font.pixelSize:11
                                }
                                PoidesterSlider {
                                    visible:root.activePage === "shader" && appSettings.postVignetteEnabled
                                    Layout.fillWidth:true
                                    from:0
                                    to:1
                                    value:appSettings.postVignetteStrength
                                    onMoved:appSettings.postVignetteStrength=value
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Цветокоррекция","Color adjustments")
                                    checked:appSettings.postColorAdjustmentsEnabled
                                    onToggled:appSettings.postColorAdjustmentsEnabled=checked
                                }

                                PoidesterCheckBox {
                                    visible:root.activePage === "shader"
                                    text:root.tr("CRT / Scanlines","CRT / Scanlines")
                                    checked:appSettings.postCrtEnabled
                                    onToggled:appSettings.postCrtEnabled=checked
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Glitch","Glitch")
                                    checked:appSettings.postGlitchEnabled
                                    onToggled:appSettings.postGlitchEnabled=checked
                                }
                                Text {
                                    visible:root.activePage === "shader" && appSettings.postGlitchEnabled
                                    text:root.tr("Интенсивность Glitch","Glitch intensity")+"  "+Math.round(appSettings.postGlitchIntensity*100)+"%"
                                    color:"#dce8f8"
                                    font.pixelSize:11
                                }
                                PoidesterSlider {
                                    visible:root.activePage === "shader" && appSettings.postGlitchEnabled
                                    Layout.fillWidth:true
                                    from:0
                                    to:1
                                    value:appSettings.postGlitchIntensity
                                    onMoved:appSettings.postGlitchIntensity=value
                                }
                                RowLayout {
                                    visible:root.activePage === "shader" && featureFlags.isEnabled("undo-redo")
                                    Layout.fillWidth:true
                                    PoidesterButton { Layout.fillWidth:true; text:root.tr("↶ Отменить","↶ Undo"); enabled:appSettings.canUndo; onClicked:appSettings.undo() }
                                    PoidesterButton { Layout.fillWidth:true; text:root.tr("Повторить ↷","Redo ↷"); enabled:appSettings.canRedo; onClicked:appSettings.redo() }
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Шейдер Qt Quick 3D (CustomMaterial)","Qt Quick 3D shader (CustomMaterial)")
                                    color:"#dce8f8"
                                    font.pixelSize:11
                                    font.bold:true
                                    Layout.fillWidth:true
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("ГОТОВЫЕ ШЕЙДЕРЫ","SHADER PRESETS")
                                    color:"#9bb1d1"
                                    font.pixelSize:10
                                    font.bold:true
                                    font.letterSpacing:1.1
                                }
                                Flow {
                                    visible:root.activePage === "shader"
                                    Layout.fillWidth:true
                                    spacing:7
                                    PoidesterButton {
                                        text:"Dither"
                                        onClicked:shaderSourceEditor.text = "void MAIN()\n{\n    float grain = mod(floor(UV0.x * 320.0) + floor(UV0.y * 180.0) * 2.0, 4.0) / 4.0;\n    vec3 colorA = vec3(0.035, 0.08, 0.16);\n    vec3 colorB = vec3(0.12, 0.72, 0.88);\n    vec3 base = mix(colorA, colorB, smoothstep(0.15, 0.9, UV0.y + 0.18 * sin(UV0.x * 18.0)));\n    base = floor(base * 7.0 + grain) / 7.0;\n    BASE_COLOR = vec4(base, 1.0);\n    EMISSIVE_COLOR = base * 0.22;\n}"
                                    }
                                    PoidesterButton {
                                        text:root.tr("Голограмма","Hologram")
                                        onClicked:shaderSourceEditor.text = "void MAIN()\n{\n    float scan = 0.5 + 0.5 * sin(UV0.y * 240.0);\n    float wave = 0.5 + 0.5 * sin(UV0.x * 19.0 + UV0.y * 12.0);\n    vec3 cyan = vec3(0.08, 0.82, 0.95);\n    vec3 violet = vec3(0.52, 0.18, 0.95);\n    vec3 base = mix(cyan, violet, wave);\n    base *= 0.72 + scan * 0.28;\n    BASE_COLOR = vec4(base, 1.0);\n    EMISSIVE_COLOR = base * 0.38;\n}"
                                    }
                                    PoidesterButton {
                                        text:root.tr("Жидкий свет","Liquid light")
                                        onClicked:shaderSourceEditor.text = "void MAIN()\n{\n    float a = sin(UV0.x * 13.0 + sin(UV0.y * 9.0) * 2.0);\n    float b = cos(UV0.y * 17.0 - UV0.x * 5.0);\n    float flow = 0.5 + 0.5 * sin(a + b);\n    vec3 deep = vec3(0.025, 0.045, 0.14);\n    vec3 light = vec3(0.18, 0.72, 0.95);\n    vec3 base = mix(deep, light, smoothstep(0.25, 0.88, flow));\n    BASE_COLOR = vec4(base, 1.0);\n    EMISSIVE_COLOR = base * 0.32;\n}"
                                    }
                                    PoidesterButton {
                                        text:root.tr("Призма","Prism")
                                        onClicked:shaderSourceEditor.text = "void MAIN()\n{\n    float bands = 0.5 + 0.5 * sin(UV0.x * 24.0 + UV0.y * 15.0);\n    vec3 spectrum = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + bands * 5.0);\n    BASE_COLOR = vec4(spectrum, 1.0);\n    EMISSIVE_COLOR = spectrum * 0.24;\n}"
                                    }
                                }
                                PoidesterTextArea {
                                    id: shaderSourceEditor
                                    visible:root.activePage === "shader"
                                    Layout.fillWidth:true
                                    Layout.preferredHeight:210
                                    text:shaderCompiler.defaultFragmentShader()
                                    color:"#dce8f8"
                                    selectionColor:"#426da8"
                                    selectedTextColor:"#ffffff"
                                    wrapMode:TextEdit.NoWrap
                                    font.family:"Consolas"
                                    font.pixelSize:10
                                    background:Rectangle { color:"#0b1220"; radius:9; border.color:"#31445f" }
                                }
                                RowLayout {
                                    visible:root.activePage === "shader"
                                    Layout.fillWidth:true
                                    PoidesterButton {
                                        Layout.fillWidth:true
                                        text:root.tr("Применить к 3D-сцене","Apply to 3D scene")
                                        onClicked:shaderCompiler.compileFragment(shaderSourceEditor.text)
                                    }
                                    PoidesterButton {
                                        Layout.fillWidth:true
                                        text:root.tr("Экспорт .frag","Export .frag")
                                        enabled:shaderCompiler.compiled
                                        onClicked:shaderCompiler.exportCompiledShader()
                                    }
                                    PoidesterButton {
                                        Layout.fillWidth:true
                                        text:root.tr("Сбросить","Reset")
                                        enabled:shaderCompiler.hasAppliedShader
                                        onClicked:shaderCompiler.clearAppliedShader()
                                    }
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:shaderCompiler.status
                                    color:shaderCompiler.statusIsError ? "#ff8b8b" : "#8bd9ae"
                                    font.pixelSize:10
                                    wrapMode:Text.WordWrap
                                    Layout.fillWidth:true
                                }
                                Text {
                                    visible:root.activePage === "shader"
                                    text:root.tr("Используется формат Qt Quick 3D CustomMaterial: функция MAIN() изменяет BASE_COLOR и другие параметры материала. После применения движок Qt компилирует фрагмент для активного графического API.","Uses the Qt Quick 3D CustomMaterial format: MAIN() can modify BASE_COLOR and other material values. Qt compiles the snippet for the active graphics API when rendering.")
                                    color:"#8294af"
                                    font.pixelSize:10
                                    wrapMode:Text.WordWrap
                                    Layout.fillWidth:true
                                }
                                PoidesterButton {
                                    visible:root.activePage === "shader"
                                    Layout.fillWidth:true
                                    text:root.tr("Открыть цветовую студию","Open Color Studio")
                                    onClicked:root.activePage="color"
                                }
                                ColorPicker {
                                    visible: root.activePage === "color"
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 350
                                    value: appSettings.sceneColor
                                    language: appSettings.language
                                    surface: root.themeCard
                                    borderColor: root.themeBorder
                                    accent: root.themeAccent
                                    onColorPicked: function(selectedColor) { appSettings.sceneColor = selectedColor }
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "weather"
                                    text:"Rain"
                                    checked:appSettings.weatherRain
                                    onToggled:appSettings.weatherRain=checked
                                    palette.windowText:"#dce8f8"
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "weather"
                                    text:"Snow"
                                    checked:appSettings.weatherSnow
                                    onToggled:appSettings.weatherSnow=checked
                                    palette.windowText:"#dce8f8"
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "weather"
                                    text:"Fog"
                                    checked:appSettings.weatherFog
                                    onToggled:appSettings.weatherFog=checked
                                    palette.windowText:"#dce8f8"
                                }
                                PoidesterCheckBox {
                                    visible:root.activePage === "weather"
                                    text:"Aurora glow"
                                    checked:appSettings.weatherAurora
                                    onToggled:appSettings.weatherAurora=checked
                                    palette.windowText:"#dce8f8"
                                }
                                PoidesterTextField {
                                    id: customPresetName
                                    visible:root.activePage === "presets"
                                    Layout.fillWidth:true
                                    placeholderText:"Name your preset"
                                    color:"#eaf1ff"
                                    placeholderTextColor:"#8192ad"
                                }
                                GlideSelect {
                                    id: presetSaveTarget
                                    visible: root.activePage === "presets"
                                    Layout.fillWidth: true
                                    accent: root.themeAccent
                                    value: "library"
                                    placeholder: root.tr("Куда сохранить?", "Choose save destination")
                                    options: [
                                        { value: "library", label: root.tr("В библиотеку poidester", "Save to poidester library") },
                                        { value: "export", label: root.tr("Экспортировать JSON-файл", "Export JSON file") },
                                        { value: "import", label: root.tr("Импортировать JSON-файл", "Import JSON file") }
                                    ]
                                }
                                DownloadActionButton {
                                    visible: root.activePage === "presets"
                                    Layout.fillWidth: true
                                    label: presetSaveTarget.value === "library" ? root.tr("Сохранить пресет", "Save preset")
                                        : presetSaveTarget.value === "export" ? root.tr("Скачать JSON", "Download JSON")
                                        : root.tr("Выбрать JSON для импорта", "Choose JSON to import")
                                    successLabel: root.tr("Готово", "Done")
                                    accent: root.themeAccent
                                    success: root.presetIoMessage.indexOf(root.tr("успеш", "success")) >= 0
                                    onClicked: {
                                        if (presetSaveTarget.value === "library") {
                                            const ok = appSettings.savePreset(customPresetName.text, root.activeScene, appSettings.theme, appSettings.sceneColor, appSettings.sceneMetalness, appSettings.sceneRoughness, appSettings.weatherRain, appSettings.weatherSnow, appSettings.weatherFog, appSettings.weatherAurora)
                                            root.presetIoMessage = ok ? root.tr("Пресет сохранён в библиотеку", "Preset saved to library") : root.tr("Не удалось сохранить пресет", "Could not save preset")
                                            if (ok) customPresetName.clear()
                                        } else if (presetSaveTarget.value === "export") {
                                            root.presetIoMessage = appSettings.exportPresets() ? root.tr("Экспорт успешно завершён", "Export success") : root.tr("Экспорт отменён или не удался", "Export cancelled or failed")
                                        } else {
                                            root.presetIoMessage = appSettings.importPresets() ? root.tr("Импорт успешно завершён", "Import success") : root.tr("Импорт отменён или файл некорректен", "Import cancelled or invalid")
                                        }
                                    }
                                }
                                Text {
                                    visible:root.activePage === "presets" && root.presetIoMessage.length > 0
                                    Layout.fillWidth:true
                                    text:root.presetIoMessage
                                    color:"#8fb6e8"
                                    font.pixelSize:10
                                    wrapMode:Text.WordWrap
                                }
                                Repeater {
                                    visible:root.activePage !== "weather" && root.activePage !== "color"
                                    model: root.activePage === "presets" ? root.presets : root.scenes
                                    delegate: Rectangle {
                                        required property string modelData
                                        required property int index
                                        Layout.fillWidth:true; height:37; radius:10
                                        color:root.activeScene===modelData?root.themeSelection:"#19263a"
                                        Text { anchors.left:parent.left; anchors.leftMargin:11; anchors.verticalCenter:parent.verticalCenter; text:modelData; color:"#dce8f8"; font.pixelSize:11 }
                                        MouseArea {
                                            anchors.fill:parent
                                            onClicked: {
                                                if (root.activePage === "presets") {
                                                    root.applyBuiltinPreset(index);
                                                } else {
                                                    root.activeScene=modelData;
                                                    root.activePage="scenes";
                                                }
                                            }
                                        }
                                    }
                                }
                                Repeater {
                                    visible:root.activePage === "presets"
                                    model:appSettings.userPresets
                                    delegate: RowLayout {
                                        required property var modelData
                                        required property int index
                                        Layout.fillWidth:true
                                        spacing:5
                                        Rectangle {
                                            Layout.fillWidth:true
                                            height:36
                                            radius:9
                                            color:"#20334d"
                                            Text { anchors.left:parent.left; anchors.leftMargin:10; anchors.verticalCenter:parent.verticalCenter; text:modelData.name; color:"#e2edff"; font.pixelSize:11; elide:Text.ElideRight; width:parent.width-18 }
                                            MouseArea {
                                                anchors.fill:parent
                                                onClicked: {
                                                    root.activeScene=modelData.scene;
                                                    appSettings.theme=modelData.theme;
                                                    appSettings.sceneColor=modelData.color;
                                                    appSettings.sceneMetalness=modelData.metalness;
                                                    appSettings.sceneRoughness=modelData.roughness;
                                                    appSettings.weatherRain=!!modelData.rain;
                                                    appSettings.weatherSnow=!!modelData.snow;
                                                    appSettings.weatherFog=!!modelData.fog;
                                                    appSettings.weatherAurora=!!modelData.aurora;
                                                    root.activePage="studio";
                                                }
                                            }
                                        }
                                        PoidesterButton {
                                            text:"×"
                                            implicitWidth:34
                                            onClicked:appSettings.removePreset(index)
                                        }
                                    }
                                }
                                Item { Layout.fillHeight:true }
                                Text { text:root.tr("КАЧЕСТВО РЕНДЕРА","RENDER QUALITY"); color:"#8294af"; font.pixelSize:10; font.bold:true }
                                PoidesterComboBox { Layout.fillWidth:true; model:["Eco","Balanced","Ultra"]; currentIndex:appSettings.performance==="eco"?0:appSettings.performance==="ultra"?2:1; onActivated:appSettings.performance=currentIndex===0?"eco":currentIndex===2?"ultra":"balanced" }
                            }
                        }
                    }
                    RowLayout { Layout.fillWidth:true
                        Text { text:"●  Renderer: Qt Quick 3D"; color:"#7387a5"; font.pixelSize:10 }
                        Item { Layout.fillWidth:true }
                        Text { text:"Theme: "+appSettings.theme; color:"#7387a5"; font.pixelSize:10 }
                    }
                }
            }
        }
        Popup {
            id: quickHub
            parent: Overlay.overlay
            width: 520
            height: 450
            x: Math.max(12, (parent.width - width) / 2)
            y: Math.max(12, (parent.height - height) / 2)
            modal: true
            focus: true
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            padding: 18
            background: Rectangle {
                radius: 20
                color: "#f0111d2d"
                border.color: "#536b8e"
                border.width: 1
            }
            contentItem: ColumnLayout {
                spacing: 12
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.tr("Быстрое меню", "Quick Hub"); color: "#f2f6ff"; font.pixelSize: 19; font.bold: true }
                    Item { Layout.fillWidth: true }
                    PoidesterButton { text: "×"; onClicked: quickHub.close() }
                }
                Text {
                    text: root.tr("Быстрый выбор сцены и основных инструментов", "Quick access to scenes and core tools")
                    color: "#92a4bf"
                    font.pixelSize: 11
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8
                    Repeater {
                        model: root.presets
                        delegate: PoidesterButton {
                            required property string modelData
                            required property int index
                            Layout.fillWidth: true
                            text: modelData
                            onClicked: {
                                root.applyBuiltinPreset(index)
                                quickHub.close()
                            }
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#30415b" }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    PoidesterButton { Layout.fillWidth: true; text: root.tr("Аудио", "Audio"); onClicked: { root.activePage = "audio"; quickHub.close() } }
                    PoidesterButton { Layout.fillWidth: true; text: root.tr("Погода", "Weather"); onClicked: { root.activePage = "weather"; quickHub.close() } }
                    PoidesterButton { Layout.fillWidth: true; text: root.tr("Шейдеры", "Shader Lab"); onClicked: { root.activePage = "shader"; quickHub.close() } }
                    PoidesterButton { Layout.fillWidth: true; text: root.tr("Цвет", "Color"); onClicked: { root.activePage = "color"; quickHub.close() } }
                    PoidesterButton { Layout.fillWidth: true; text: root.tr("Мониторы", "Displays"); onClicked: { root.activePage = "displays"; quickHub.close() } }
                    PoidesterButton { Layout.fillWidth: true; text: root.previewPaused ? root.tr("Продолжить", "Resume") : root.tr("Пауза", "Pause"); onClicked: { root.previewPaused = !root.previewPaused; quickHub.close() } }
                    PoidesterButton {
                        Layout.fillWidth:true
                        text:videoCapture.recording ? root.tr("Остановить запись","Stop recording") : root.tr("Записать WebM","Record WebM")
                        enabled:featureFlags.isEnabled("video-capture")
                        onClicked:{
                            quickHub.close()
                            if(videoCapture.recording) videoCapture.stopRecording()
                            else videoCapture.startRecording()
                        }
                    }
                    Text {
                        Layout.columnSpan:3
                        Layout.fillWidth:true
                        visible:videoCapture.error.length>0
                        text:videoCapture.error
                        color:"#ff9a9a"; wrapMode:Text.WordWrap; font.pixelSize:10
                    }
                }
            }
        }
        // Settings modal
        Rectangle {
            anchors.fill:parent; visible:root.settingsOpen; color:"#99040a14"; z:20
            MouseArea { anchors.fill:parent; onClicked:root.settingsOpen=false }
            Rectangle {
                width:Math.min(parent.width-32,760); height:Math.min(parent.height-32,840); anchors.centerIn:parent; radius:appSettings.cornerRadius; color:"#172338"; border.color:root.themeBorder
                MouseArea { anchors.fill:parent; onClicked:function(mouse){mouse.accepted=true} }
                Flickable {
                    anchors.fill:parent; anchors.margins:18; clip:true
                    contentWidth:width; contentHeight:settingsColumn.implicitHeight
                    ScrollBar.vertical: PoidesterScrollBar { policy: ScrollBar.AsNeeded }
                    ColumnLayout { id:settingsColumn; width:parent.width; spacing:14
                    RowLayout { Layout.fillWidth:true
                        Text { text:root.tr("Внешний вид интерфейса","Interface appearance"); color:"#f0f5ff"; font.pixelSize:21; font.bold:true }
                        Item { Layout.fillWidth:true }
                        Text { text:"×"; color:"#aebed5"; font.pixelSize:22; MouseArea{anchors.fill:parent;onClicked:root.settingsOpen=false} }
                    }
                    Text { text:root.tr("Выберите оформление poidester","Choose the visual language for poidester"); color:"#92a4bf"; font.pixelSize:12 }
                    Text { text:root.tr("ЦВЕТ АКЦЕНТА","ACCENT COLOR"); color:root.themeAccent; font.pixelSize:10; font.bold:true; font.letterSpacing:1.2 }
                    Flow {
                        Layout.fillWidth:true; spacing:9
                        Repeater {
                            model:["#78a8ff","#42cfa8","#e17cff","#ff9a68","#8bdcff","#b7e36a","#f08bb4","#5fd7d0","#f2c66d","#f4f6fb","#f05d72","#9a83ff"]
                            delegate: Rectangle {
                                required property string modelData
                                width:34; height:34; radius:17
                                color:modelData
                                border.width:appSettings.accentColor===modelData?3:1
                                border.color:appSettings.accentColor===modelData?"#ffffff":"#66758c"
                                scale:appSettings.accentColor===modelData?1.08:1.0
                                Behavior on scale { NumberAnimation { duration:140 } }
                                MouseArea { anchors.fill:parent; onClicked:appSettings.accentColor=parent.modelData }
                            }
                        }
                        PoidesterButton { text:root.tr("Свой цвет…","Custom color…"); onClicked:appSettings.chooseAccentColor() }
                    }
                    Text { text:root.tr("ПРОЗРАЧНОСТЬ ПАНЕЛЕЙ","PANEL OPACITY"); color:"#cbd8eb"; font.pixelSize:11; font.bold:true }
                    PoidesterSlider { Layout.fillWidth:true; from:0.55; to:1.0; value:appSettings.surfaceOpacity; onMoved:appSettings.surfaceOpacity=value }
                    Text { text:Math.round(appSettings.surfaceOpacity*100)+"%"; color:root.themeAccent; font.pixelSize:10 }
                    PoidesterCheckBox { text:root.tr("Сильное свечение 3D-сцены","Enhanced 3D glow"); checked:appSettings.postGlowEnabled; onToggled:appSettings.postGlowEnabled=checked; palette.windowText:"#e1eaf8" }
                    Text { text:root.tr("ИНТЕНСИВНОСТЬ СВЕЧЕНИЯ","GLOW INTENSITY"); color:"#cbd8eb"; font.pixelSize:11; font.bold:true }
                    PoidesterSlider { Layout.fillWidth:true; from:0.4; to:2.8; value:appSettings.postGlowIntensity; onMoved:appSettings.postGlowIntensity=value }
                    Text { text:root.tr("СКРУГЛЕНИЕ УГЛОВ","CORNER ROUNDNESS"); color:"#cbd8eb"; font.pixelSize:11; font.bold:true }
                    PoidesterSlider { Layout.fillWidth:true; from:8; to:30; stepSize:1; value:appSettings.cornerRadius; onMoved:appSettings.cornerRadius=Math.round(value) }
                    Text { text:appSettings.cornerRadius+" px"; color:root.themeAccent; font.pixelSize:10 }
                    Text { text:root.tr("МАСШТАБ ИНТЕРФЕЙСА","INTERFACE SCALE"); color:"#cbd8eb"; font.pixelSize:11; font.bold:true }
                    PoidesterSlider { Layout.fillWidth:true; from:0.85; to:1.15; stepSize:0.01; value:appSettings.interfaceScale; onMoved:appSettings.interfaceScale=value }
                    Text { text:Math.round(appSettings.interfaceScale*100)+"%"; color:root.themeAccent; font.pixelSize:10 }
                    Text { text:root.tr("Язык интерфейса","Interface language"); color:"#cbd8eb"; font.pixelSize:12 }
                    PoidesterCheckBox {
                        visible:Qt.platform.os === "windows"
                        Layout.fillWidth:true
                        text:root.tr("Запускать вместе с Windows","Start with Windows")
                        checked:systemIntegration.autoStartEnabled
                        onClicked:systemIntegration.setAutoStartEnabled(checked)
                        palette.windowText:"#e1eaf8"
                    }
                    Text {
                        visible:systemIntegration.autoStartError.length > 0
                        text:systemIntegration.autoStartError
                        color:"#ff9a9a"
                        font.pixelSize:11
                        wrapMode:Text.WordWrap
                        Layout.fillWidth:true
                    }
                    Text {
                        visible:systemIntegration.trayAvailable
                        text:root.tr("При закрытии окно будет сворачиваться в системный трей. Для выхода используйте меню значка poidester.","Closing the window hides it to the system tray. Use the poidester tray menu to exit.")
                        color:"#92a4bf"
                        font.pixelSize:11
                        wrapMode:Text.WordWrap
                        Layout.fillWidth:true
                    }
                    PoidesterComboBox { Layout.fillWidth:true; model:["Русский","English"]; currentIndex:appSettings.language === "ru" ? 0 : 1; onActivated:appSettings.language=currentIndex===0?"ru":"en" }
                    Repeater {
                        model:root.themes
                        delegate: Rectangle {
                            required property string modelData
                            Layout.fillWidth:true; height:48; radius:12
                            property string themeId: modelData === "Black Aura" ? "black-aura" : modelData === "Liquid Glass" ? "liquid-glass" : modelData === "Rose Quartz" ? "rose" : modelData === "Graphite Lime" ? "graphite" : modelData === "Oceanic" ? "oceanic" : modelData.toLowerCase().split(" ")[0]
                            property bool selected: appSettings.theme === themeId
                            color: selected ? Qt.darker(root.themeAccent, 3.0) : root.themeSurfaceGlass
                            border.width: selected ? 1 : 0
                            border.color: selected ? root.themeAccent : "transparent"
                            Behavior on color { ColorAnimation { duration: 180 } }
                            Row { anchors.fill:parent; anchors.leftMargin:14; anchors.rightMargin:12; spacing:12
                                Rectangle {
                                    width:22; height:22; radius:11; anchors.verticalCenter:parent.verticalCenter
                                    color: themeId === "black-aura" ? "#9b78ff" : themeId === "liquid-glass" ? "#70d9ff" : themeId === "sunset" ? "#ff9a68"
                                        : themeId === "arctic" ? "#8bdcff"
                                        : themeId === "graphite" ? "#b7e36a"
                                        : themeId === "rose" ? "#f08bb4"
                                        : themeId === "oceanic" ? "#5fd7d0"
                                        : themeId === "aurora" ? "#42cfa8"
                                        : themeId === "neon" ? "#d66cff"
                                        : themeId === "minimal" ? "#aebbd0"
                                        : themeId === "midnight" ? "#58b8e8" : "#6e9fff"
                                    Rectangle { anchors.centerIn:parent; width:8; height:8; radius:4; color:"#ffffff"; opacity:selected?1:0 }
                                }
                                Text { text:modelData; color:"#e5edfb"; anchors.verticalCenter:parent.verticalCenter; font.pixelSize:13; Layout.fillWidth:true }
                                Text { text:selected ? "✓" : ""; color:root.themeAccent; anchors.verticalCenter:parent.verticalCenter; font.pixelSize:15; font.bold:true }
                            }
                            MouseArea { anchors.fill:parent; onClicked: {
                                appSettings.theme = parent.themeId
                                appSettings.accentColor = root.accentForTheme(parent.themeId)
                                appSettings.cardStyle = parent.themeId === "black-aura" ? "solid" : "glass"
                                if (parent.themeId === "black-aura") {
                                    appSettings.surfaceOpacity = 0.96
                                    appSettings.cornerRadius = 12
                                    appSettings.navigationStyle = "gooey"
                                    appSettings.uiDensity = "compact"
                                } else if (parent.themeId === "liquid-glass") {
                                    appSettings.surfaceOpacity = 0.80
                                    appSettings.cornerRadius = 24
                                    appSettings.navigationStyle = "glass"
                                    appSettings.uiDensity = "comfortable"
                                }
                            } }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth:true
                        height:1
                        color:"#30415b"
                    }
                    Text {
                        text:root.tr("Модульные функции","Modular features")
                        color:"#f0f5ff"
                        font.pixelSize:15
                        font.bold:true
                    }
                    Text {
                        text:root.tr("Отключённые модули не запускают соответствующие эффекты сцены.","Disabled modules do not schedule their scene effects.")
                        color:"#92a4bf"
                        font.pixelSize:11
                        wrapMode:Text.WordWrap
                        Layout.fillWidth:true
                    }
                    GridLayout {
                        Layout.fillWidth:true
                        columns:2
                        columnSpacing:12
                        rowSpacing:2
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Дождь","Rain"); checked:featureFlags.isEnabled("weather-rain"); onToggled:featureFlags.setEnabled("weather-rain",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Снег","Snow"); checked:featureFlags.isEnabled("weather-snow"); onToggled:featureFlags.setEnabled("weather-snow",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Туман","Fog"); checked:featureFlags.isEnabled("weather-fog"); onToggled:featureFlags.setEnabled("weather-fog",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Сияние","Aurora"); checked:featureFlags.isEnabled("weather-aurora"); onToggled:featureFlags.setEnabled("weather-aurora",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Аудио-реакция","Audio reactive"); checked:featureFlags.isEnabled("audio-reactive"); onToggled:featureFlags.setEnabled("audio-reactive",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Системный звук (WASAPI)","System audio (WASAPI)"); checked:featureFlags.isEnabled("audio-loopback"); onToggled:featureFlags.setEnabled("audio-loopback",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Живые обои","Live wallpaper"); checked:featureFlags.isEnabled("live-wallpaper"); onToggled:featureFlags.setEnabled("live-wallpaper",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Эко-режим от батареи","Battery eco mode"); checked:featureFlags.isEnabled("battery-profile"); onToggled:featureFlags.setEnabled("battery-profile",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Сейчас играет","Now Playing"); checked:featureFlags.isEnabled("widget-music"); onToggled:featureFlags.setEnabled("widget-music",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Авто-пауза при простое","Pause after idle"); checked:featureFlags.isEnabled("auto-pause"); onToggled:featureFlags.setEnabled("auto-pause",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Пауза в полноэкранных приложениях","Pause for fullscreen apps"); checked:featureFlags.isEnabled("fullscreen-pause"); onToggled:featureFlags.setEnabled("fullscreen-pause",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Частицы","Particles"); checked:featureFlags.isEnabled("scene-particles"); onToggled:featureFlags.setEnabled("scene-particles",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Текстуры","Textures"); checked:featureFlags.isEnabled("scene-texture"); onToggled:featureFlags.setEnabled("scene-texture",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Океан","Ocean scene"); checked:featureFlags.isEnabled("scene-ocean"); onToggled:featureFlags.setEnabled("scene-ocean",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Планета","Planet scene"); checked:featureFlags.isEnabled("scene-planet"); onToggled:featureFlags.setEnabled("scene-planet",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Чёрная дыра","Black hole scene"); checked:featureFlags.isEnabled("scene-black-hole"); onToggled:featureFlags.setEnabled("scene-black-hole",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Нейротуннель","Neuro tunnel"); checked:featureFlags.isEnabled("scene-neuro-tunnel"); onToggled:featureFlags.setEnabled("scene-neuro-tunnel",checked); palette.windowText:"#e1eaf8" }
                        PoidesterCheckBox { Layout.fillWidth:true; text:root.tr("Астероиды","Asteroids"); checked:featureFlags.isEnabled("scene-asteroids"); onToggled:featureFlags.setEnabled("scene-asteroids",checked); palette.windowText:"#e1eaf8" }
                    }
                    Item { Layout.fillHeight:true }
                    Rectangle { Layout.fillWidth:true; height:42; radius:12; color:"#315b9a"
                        Text { anchors.centerIn:parent; text:root.tr("Готово","Done"); color:"white"; font.bold:true }
                        MouseArea { anchors.fill:parent; onClicked:root.settingsOpen=false }
                    }
                    }
                }
            }
        }
    }

    NotificationToast {
        anchors.fill: parent
        z: 1100
        visible: !productivityManager.minimalMode
        language: appSettings.language
        accent: root.themeAccent
        onOpenRequested: root.activePage = "notifications"
    }

    Rectangle {
        anchors.fill: parent
        z: 1000
        visible: productivityManager.minimalMode
        color: "#cc080d18"
        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 40, 360)
            spacing: 12
            ElectricLogo {
                Layout.preferredWidth: 58
                Layout.preferredHeight: 58
                Layout.alignment: Qt.AlignHCenter
                accent: root.themeAccent
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.tr("Минималистичный режим", "Minimal mode")
                color: "#f2f6ff"
                font.pixelSize: 21
                font.bold: true
            }
            Text {
                Layout.fillWidth: true
                text: root.tr("Интерфейс студии скрыт. Живые обои и выбранная сцена продолжают работать.", "The studio UI is hidden. Live wallpapers and the selected scene continue running.")
                color: "#a9bad2"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
            AnimatedActionButton {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 210
                text: root.tr("Вернуть интерфейс", "Restore interface")
                accent: "#35105f"
                onClicked: productivityManager.toggleMinimalMode()
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Ctrl + Shift + M"
                color: root.themeAccent
                font.pixelSize: 10
                font.bold: true
            }
        }
    }

}
