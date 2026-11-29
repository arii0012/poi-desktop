import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick3D

Item {
    id: root
    width: 34
    height: 30
    property string title: "Help"
    property string description: ""
    property color accentColor: "#6e9fff"

    PoidesterButton {
        id: trigger
        anchors.fill: parent
        text: "?"
        font.pixelSize: 14
        font.bold: true
        hoverEnabled: true
        onClicked: preview.open()
        onHoveredChanged: {
            if (hovered) hoverOpen.start()
            else hoverOpen.stop()
        }
        background: Rectangle {
            radius: 9
            color: trigger.down ? "#38577f" : trigger.hovered ? "#2a405f" : "#1b2b42"
            border.color: root.accentColor
            border.width: 1
        }
        contentItem: Text {
            text: trigger.text
            color: "#f0f6ff"
            font: trigger.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        ToolTip.visible: trigger.hovered
        ToolTip.delay: 450
        ToolTip.text: root.title
    }

    Timer { id: hoverOpen; interval: 700; repeat: false; onTriggered: preview.open() }

    Popup {
        id: preview
        parent: Overlay.overlay
        width: 330
        height: 300
        x: Math.max(12, (parent.width - width) / 2)
        y: Math.max(12, (parent.height - height) / 2)
        padding: 14
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle {
            radius: 18
            color: "#ed111d2d"
            border.color: "#536b8e"
            border.width: 1
        }
        contentItem: ColumnLayout {
            spacing: 9
            Text {
                Layout.fillWidth: true
                text: root.title
                color: "#f2f6ff"
                font.pixelSize: 16
                font.bold: true
                elide: Text.ElideRight
            }
            View3D {
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                camera: helpCamera
                environment: SceneEnvironment {
                    backgroundMode: SceneEnvironment.Color
                    clearColor: "#0a1322"
                    antialiasingMode: SceneEnvironment.MSAA
                }
                PerspectiveCamera {
                    id: helpCamera
                    position: Qt.vector3d(0, 0, 360)
                    clipFar: 1200
                }
                DirectionalLight {
                    eulerRotation: Qt.vector3d(-35, -25, 0)
                    brightness: 1.8
                }
                PointLight {
                    position: Qt.vector3d(-100, 110, 150)
                    color: root.accentColor
                    brightness: 35
                }
                Model {
                    source: "#Sphere"
                    scale: Qt.vector3d(1.45, 1.45, 1.45)
                    materials: PrincipledMaterial {
                        baseColor: root.accentColor
                        metalness: 0.78
                        roughness: 0.16
                        emissiveFactor: Qt.vector3d(root.accentColor.r * 0.16,
                                                     root.accentColor.g * 0.16,
                                                     root.accentColor.b * 0.16)
                    }
                    NumberAnimation on eulerRotation.y {
                        from: 0
                        to: 360
                        duration: 9000
                        loops: Animation.Infinite
                    }
                }
            }
            Text {
                Layout.fillWidth: true
                text: root.description
                color: "#b8c8df"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
            Item { Layout.fillHeight: true }
            PoidesterButton {
                Layout.alignment: Qt.AlignRight
                text: qsTr("Закрыть")
                onClicked: preview.close()
            }
        }
    }
}
