import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Window {
    id: wallpaper
    width: Screen.width
    height: Screen.height
    visible: false
    property bool paused: false
    readonly property bool motionEnabled: !paused && appSettings.performance !== "eco"
    readonly property bool ultraQuality: appSettings.performance === "ultra"
    property bool lowFpsMode: false

    // Adapt the live desktop wallpaper independently from the app preview.
    // The sample loop runs only while this desktop window is actually visible.
    FrameAnimation {
        id: wallpaperFrameMeter
        running: wallpaper.visible && !wallpaper.paused && appSettings.performance !== "eco"
    }
    Timer {
        interval: 1000
        repeat: true
        running: wallpaper.visible && !wallpaper.paused && appSettings.performance !== "eco"
        onTriggered: {
            if (wallpaperFrameMeter.smoothFrameTime > 1 / 28)
                wallpaper.lowFpsMode = true
            else if (wallpaperFrameMeter.smoothFrameTime > 0 && wallpaperFrameMeter.smoothFrameTime < 1 / 42)
                wallpaper.lowFpsMode = false
        }
    }
    color: "#070b18"
    flags: Qt.FramelessWindowHint | Qt.Tool

    View3D {
        anchors.fill: parent
        camera: camera
        environment: ExtendedSceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: "#070b18"
            lightProbe: appSettings.environmentMapUrl.length > 0 ? wallpaperEnvironmentTexture : null
            // Balanced deliberately avoids SSAA: it multiplies the wallpaper's
            // render cost on every monitor. Ultra opts into MSAA and post FX.
            antialiasingMode: wallpaper.ultraQuality ? SceneEnvironment.MSAA : SceneEnvironment.NoAA
            glowEnabled: wallpaper.ultraQuality && !wallpaper.lowFpsMode && appSettings.postGlowEnabled
            glowBloom: 0.32
            glowIntensity: appSettings.postGlowIntensity
            glowStrength: 1.15
            vignetteEnabled: wallpaper.ultraQuality && !wallpaper.lowFpsMode && appSettings.postVignetteEnabled
            vignetteStrength: appSettings.postVignetteStrength * 15.0
            vignetteRadius: 0.38
            vignetteColor: "#050812"
            colorAdjustmentsEnabled: wallpaper.ultraQuality && !wallpaper.lowFpsMode && appSettings.postColorAdjustmentsEnabled
            adjustmentSaturation: 1.18
            adjustmentContrast: 1.06
        }
        Texture { id: wallpaperEnvironmentTexture; source: appSettings.environmentMapUrl }
        Texture { id: wallpaperSceneTexture; source: appSettings.sceneTextureUrl }
        PerspectiveCamera {
            id: camera
            position: Qt.vector3d(0, 0, 520)
            clipFar: 3000
        }
        DirectionalLight {
            eulerRotation: Qt.vector3d(-35, -35, 0)
            brightness: 1.4
        }
        Model {
            source: "#Sphere"
            visible: appSettings.currentScene === "PBR Sphere" || appSettings.currentScene === "Planet" || appSettings.currentScene === "Ocean"
            scale: appSettings.currentScene === "Ocean" ? Qt.vector3d(2.2, 0.18, 2.2) : appSettings.currentScene === "Planet" ? Qt.vector3d(1.7, 1.7, 1.7) : Qt.vector3d(2.1, 2.1, 2.1)
            materials: PrincipledMaterial {
                baseColor: appSettings.currentScene === "Ocean" ? "#167ebc" : appSettings.currentScene === "Planet" ? "#368c64" : appSettings.sceneColor
                baseColorMap: appSettings.sceneTextureUrl.length > 0 ? wallpaperSceneTexture : null
                metalness: appSettings.sceneMetalness
                roughness: appSettings.sceneRoughness
            }
            NumberAnimation on eulerRotation.y {
                from: 0
                to: 360
                duration: 48000
                loops: Animation.Infinite
                running: wallpaper.motionEnabled
                easing.type: Easing.Linear
            }
            NumberAnimation on position.y {
                from: -9; to: 9; duration: 6800
                loops: Animation.Infinite; running: wallpaper.motionEnabled
                easing.type: Easing.InOutSine
            }
        }
        Model {
            visible: appSettings.currentScene === "PBR Sphere"
            source: "#Sphere"
            scale: Qt.vector3d(3.2, 3.2, 3.2)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColor: "#163b7b"
                opacity: 0.13
            }
        }
        Model {
            visible: appSettings.currentScene === "Black Hole"
            source: "#Sphere"
            scale: Qt.vector3d(1.45, 1.45, 1.45)
            materials: PrincipledMaterial { baseColor: "#02030a"; metalness: 1.0; roughness: 0.02 }
        }
        Model {
            visible: appSettings.currentScene === "Black Hole"
            source: "#Sphere"
            scale: Qt.vector3d(1.9, 0.10, 1.9)
            eulerRotation.x: 18
            materials: PrincipledMaterial { baseColor: "#d16bff"; emissiveFactor: Qt.vector3d(0.8, 0.08, 1.0); metalness: 0.7; roughness: 0.18 }
            NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 9000; loops: Animation.Infinite; running: wallpaper.motionEnabled }
        }
        Model {
            visible: appSettings.currentScene === "Planet"
            source: "#Sphere"
            position: Qt.vector3d(145, 75, -15)
            scale: Qt.vector3d(0.24, 0.24, 0.24)
            materials: PrincipledMaterial { baseColor: "#c5d4e8"; roughness: 0.82 }
        }
        Repeater3D {
            model: appSettings.currentScene === "Neuro Tunnel" && featureFlags.isEnabled("scene-neuro-tunnel") ? 22 : 0
            delegate: Model {
                required property int index
                source: "#Cylinder"
                position: Qt.vector3d(0, 0, 210 - index * 62)
                scale: Qt.vector3d(1.35 + index * 0.045, 0.025, 1.35 + index * 0.045)
                eulerRotation: Qt.vector3d(0, 0, index * 11)
                materials: PrincipledMaterial { baseColor: index % 2 === 0 ? "#47d9ff" : "#c46bff"; emissiveFactor: Qt.vector3d(0.12, 0.35, 0.65); metalness: 0.55; roughness: 0.24 }
                NumberAnimation on eulerRotation.z { from: index * 11; to: index * 11 + 360; duration: 5200 + index * 170; loops: Animation.Infinite; running: wallpaper.motionEnabled }
            }
        }
        Repeater3D {
            model: appSettings.currentScene === "Asteroids" && featureFlags.isEnabled("scene-asteroids") ? (appSettings.performance === "eco" ? 8 : wallpaper.lowFpsMode ? 12 : appSettings.performance === "ultra" ? 42 : 20) : 0
            delegate: Model {
                required property int index
                source: "#Sphere"
                position: Qt.vector3d(Math.sin(index * 2.399) * (125 + (index % 5) * 13), Math.cos(index * 1.71) * (95 + (index % 7) * 9), Math.sin(index * 0.83) * 125)
                scale: Qt.vector3d(0.08 + (index % 4) * 0.025, 0.08 + (index % 3) * 0.03, 0.08 + (index % 5) * 0.018)
                materials: PrincipledMaterial { baseColor: index % 3 === 0 ? "#9aa7bb" : "#6e7890"; roughness: 0.92 }
                NumberAnimation on eulerRotation.y { from: 0; to: 360; duration: 6000 + index * 310; loops: Animation.Infinite; running: wallpaper.motionEnabled }
            }
        }
        Repeater3D {
            model: appSettings.currentScene === "Particles" && featureFlags.isEnabled("scene-particles") ? (appSettings.performance === "eco" ? 8 : wallpaper.lowFpsMode ? 10 : appSettings.performance === "ultra" ? 28 : 16) : 0
            delegate: Model {
                required property int index
                source: "#Sphere"
                position: Qt.vector3d(Math.sin(index*2.4)*190, Math.cos(index*1.7)*130, Math.cos(index*2.1)*90)
                scale: Qt.vector3d(0.10, 0.10, 0.10)
                materials: PrincipledMaterial { baseColor: "#7cbcff"; emissiveFactor: Qt.vector3d(0.2, 0.4, 0.9) }
            }
        }
    }


    AmbientEffects {
        anchors.fill: parent
        z: 1
        effects: appSettings.backgroundEffects
        accent: appSettings.accentColor
        motionEnabled: !wallpaper.paused && appSettings.performance !== "eco"
    }

    Rectangle {
        anchors.fill: parent
        z: 1
        visible: appSettings.weatherFog && featureFlags.isEnabled("weather-fog")
        color: "#9bb6cf"
        opacity: 0.10
    }
    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width * 0.9
        height: parent.height * 0.48
        z: 1
        visible: appSettings.weatherAurora && featureFlags.isEnabled("weather-aurora")
        opacity: 0.28
        SequentialAnimation on opacity {
            loops: Animation.Infinite
            running: wallpaper.motionEnabled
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
            z: 1
            width: 2
            height: 24 + (index % 5) * 5
            radius: 1
            x: (index * 79 + 23) % Math.max(1, wallpaper.width)
            color: "#a9d8ff"
            rotation: -12
            opacity: 0.42
            NumberAnimation on y {
                from: -70
                to: wallpaper.height + 70
                duration: 850 + (index % 8) * 115
                loops: Animation.Infinite
                running: wallpaper.motionEnabled
            }
        }
    }
    Repeater {
        model: appSettings.weatherSnow && featureFlags.isEnabled("weather-snow") ? 30 : 0
        delegate: Rectangle {
            required property int index
            z: 1
            width: 4 + (index % 4) * 2
            height: width
            radius: width / 2
            x: (index * 97 + 31) % Math.max(1, wallpaper.width)
            color: "#e5f4ff"
            opacity: 0.72
            rotation: 12
            NumberAnimation on rotation { from:8; to:16; duration:3200+(index%5)*360; loops:Animation.Infinite; running:!wallpaper.paused; easing.type:Easing.InOutSine }
            NumberAnimation on y {
                from: -35
                to: wallpaper.height + 35
                duration: 4200 + (index % 7) * 550
                loops: Animation.Infinite
                running: wallpaper.motionEnabled
            }
        }
    }

    Item {
        anchors.fill: parent
        z: 2
        enabled: false
        visible: appSettings.postCrtEnabled
        Repeater {
            model: Math.ceil(wallpaper.height / 4)
            delegate: Rectangle {
                required property int index
                x: 0
                y: index * 4
                width: wallpaper.width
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
                    running: wallpaper.motionEnabled
                    NumberAnimation { to: wallpaper.width * 0.58; duration: 90 + index * 45 }
                    NumberAnimation { to: wallpaper.width * 0.08; duration: 65 + index * 55 }
                }
            }
        }
    }
}
