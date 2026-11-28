import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property string modelType: "PBR Sphere"
    property var models: ["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Imported Model", "Planet", "Ocean", "Black Hole", "Neuro Tunnel", "Asteroids", "Particles"]
    signal modelSelected(string modelName)
    function tr(ru, en) { return language === "ru" ? ru : en }

    Flickable {
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: content.implicitHeight
        ColumnLayout {
            id: content
            width: parent.width
            spacing: 16
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text { text: root.tr("СТУДИЯ 3D-МОДЕЛЕЙ", "3D MODEL STUDIO"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.8 }
                Text { text: root.tr("Форма, материал и стиль рендера", "Shape, material and rendering style"); color: "#f3f6ff"; font.pixelSize: 25; font.bold: true }
                Text { text: root.tr("Настройки применяются к живому предпросмотру сцены.", "Settings apply directly to the live scene preview."); color: "#91a4c0"; font.pixelSize: 11 }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 128
                radius: 20
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 9
                    Text { text: root.tr("ВЫБОР МОДЕЛИ / СЦЕНЫ", "MODEL / SCENE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                    ComboBox {
                        Layout.fillWidth: true
                        model: root.models
                        currentIndex: Math.max(0, root.models.indexOf(root.modelType))
                        onActivated: function(index) { root.modelSelected(root.models[index]) }
                    }
                    Text { Layout.fillWidth: true; text: root.tr("Доступны примитивы, планета, океан, чёрная дыра и процедурные сцены.", "Choose primitives, planet, ocean, black hole and procedural scenes."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                radius: 20
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 12
                    Text { text: root.tr("СТИЛЬ ОТОБРАЖЕНИЯ", "RENDER STYLE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 10
                        Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 74; radius: 14
                            color: !appSettings.pixelModelMode ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.18) : "#101a2b"
                            border.color: !appSettings.pixelModelMode ? root.accent : "#30435e"
                            Column {
                                anchors.centerIn: parent; spacing: 4
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "◉"; color: root.accent; font.pixelSize: 24 }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Обычный 3D", "Smooth 3D"); color: "#edf3ff"; font.pixelSize: 10 }
                            }
                            MouseArea { anchors.fill: parent; onClicked: appSettings.pixelModelMode = false }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 74; radius: 14
                            enabled: root.modelType !== "Imported Model"
                            opacity: enabled ? 1.0 : 0.42
                            color: appSettings.pixelModelMode ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.18) : "#101a2b"
                            border.color: appSettings.pixelModelMode ? root.accent : "#30435e"
                            Column {
                                anchors.centerIn: parent; spacing: 4
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "▦"; color: root.accent; font.pixelSize: 24 }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Пиксельный / voxel", "Pixel / voxel"); color: "#edf3ff"; font.pixelSize: 10 }
                            }
                            MouseArea { anchors.fill: parent; enabled: parent.enabled; onClicked: appSettings.pixelModelMode = true }
                        }
                    }
                    Text { text: appSettings.pixelModelMode ? root.tr("Модель перестраивается из объёмных пикселей.", "The model is rebuilt from volumetric pixels.") : root.tr("Гладкая геометрия с PBR-материалами и освещением.", "Smooth geometry with PBR materials and lighting."); color: "#91a4c0"; font.pixelSize: 10 }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 94
                radius: 18; color: root.surface; border.color: root.borderColor
                RowLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 3
                        Text { text: root.tr("СВОЯ 3D-МОДЕЛЬ", "CUSTOM 3D MODEL"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Text { text: appSettings.customModelUrl.length > 0 ? root.tr("GLB-модель загружена", "GLB model loaded") : root.tr("Импортируй свою модель в формате GLB.", "Import your own GLB model."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                    }
                    Button { text: root.tr("Импорт GLB…", "Import GLB…"); onClicked: { if (appSettings.importModel()) { appSettings.pixelModelMode = false; root.modelSelected("Imported Model") } } }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 246
                radius: 20; color: root.surface; border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 10
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("МАСШТАБ МОДЕЛИ", "MODEL SCALE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelScale * 100) + "%"; color: root.accent; font.pixelSize: 11; font.bold: true }
                    }
                    Slider { Layout.fillWidth: true; from: 0.55; to: 1.65; value: appSettings.modelScale; onMoved: appSettings.modelScale = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Металличность", "Metalness"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.sceneMetalness * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    Slider { Layout.fillWidth: true; from: 0; to: 1; value: appSettings.sceneMetalness; onMoved: appSettings.sceneMetalness = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Шероховатость", "Roughness"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.sceneRoughness * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    Slider { Layout.fillWidth: true; from: 0.02; to: 1; value: appSettings.sceneRoughness; onMoved: appSettings.sceneRoughness = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Скорость вращения", "Rotation speed"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelRotationSpeed.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    Slider { Layout.fillWidth: true; from: 0.25; to: 2.5; value: appSettings.modelRotationSpeed; onMoved: appSettings.modelRotationSpeed = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Сила освещения", "Light intensity"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelLightIntensity.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    Slider { Layout.fillWidth: true; from: 0.25; to: 2.5; value: appSettings.modelLightIntensity; onMoved: appSettings.modelLightIntensity = value }

                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: root.tr("Текстуры и HDRI настраиваются в Цветовой студии.", "Textures and HDRI are configured in Color Studio."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            }
        }
    }
}
