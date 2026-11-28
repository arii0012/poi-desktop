import QtQuick
import QtQuick3D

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
        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: "#070b18"
            antialiasingMode: SceneEnvironment.MSAA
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
}
