import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Window {
    id: wallpaper
    width: Screen.width
    height: Screen.height
    visible: false
    property bool paused: false
    color: "#070b18"
    flags: Qt.FramelessWindowHint | Qt.Tool

    View3D {
        anchors.fill: parent
        camera: camera
        environment: ExtendedSceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: "#070b18"
            antialiasingMode: appSettings.performance === "eco" ? SceneEnvironment.NoAA : SceneEnvironment.MSAA
            glowEnabled: appSettings.postGlowEnabled && appSettings.performance !== "eco"
            glowBloom: 0.32
            glowIntensity: appSettings.postGlowIntensity
            glowStrength: 1.15
            vignetteEnabled: appSettings.postVignetteEnabled
            vignetteStrength: appSettings.postVignetteStrength * 15.0
            vignetteRadius: 0.38
            vignetteColor: "#050812"
            colorAdjustmentsEnabled: appSettings.postColorAdjustmentsEnabled
            adjustmentSaturation: 1.18
            adjustmentContrast: 1.06
        }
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
            scale: Qt.vector3d(2.1, 2.1, 2.1)
            materials: PrincipledMaterial {
                baseColor: "#527fe8"
                metalness: 0.45
                roughness: 0.24
            }
            NumberAnimation on eulerRotation.y {
                from: 0
                to: 360
                duration: 48000
                loops: Animation.Infinite
                running: !wallpaper.paused
            }
        }
        Model {
            source: "#Sphere"
            scale: Qt.vector3d(3.2, 3.2, 3.2)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColor: "#163b7b"
                opacity: 0.13
            }
        }
    }

    Item {
        anchors.fill: parent
        z: 2
        enabled: false
        visible: appSettings.postCrtEnabled && featureFlags.isEnabled("crt-post-fx")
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
        visible: appSettings.postGlitchEnabled && featureFlags.isEnabled("glitch-post-fx") && appSettings.performance !== "eco"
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
                    running: !wallpaper.paused
                    NumberAnimation { to: parent.width * 0.58; duration: 90 + index * 45 }
                    NumberAnimation { to: parent.width * 0.08; duration: 65 + index * 55 }
                }
            }
        }
    }
}
