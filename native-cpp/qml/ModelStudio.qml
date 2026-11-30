import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property real themeRadius: appSettings.theme === "liquid-glass" ? Math.max(22, appSettings.cornerRadius)
        : appSettings.theme === "black-aura" ? Math.max(10, appSettings.cornerRadius * 0.78)
        : appSettings.cornerRadius
    property string modelType: "PBR Sphere"
    property real cameraDistance: 430
    property string importedStatus: "empty"
    property string importedError: ""
    property string modelSearch: ""
    property string categoryFilter: "All"
    property var models: ["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase", "Imported Model", "Planet", "Ocean", "Black Hole", "Neuro Tunnel", "Asteroids", "Particles", "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone", "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset", "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL", "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite", "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"]
    signal modelSelected(string modelName)
    signal resetViewRequested()
    signal cameraDistanceRequested(real distance)
    function tr(ru, en) { return language === "ru" ? ru : en }
    function modelLabel(name) {
        if (language !== "ru") return name
        const labels = {
            "PBR Sphere": "PBR-сфера", "Cube": "Куб", "Torus": "Тор",
            "Cylinder": "Цилиндр", "Cone": "Конус", "Sofa": "Диван",
            "Armchair": "Кресло", "Coffee Table": "Журнальный столик",
            "Desk Lamp": "Настольная лампа", "Indoor Plant": "Комнатное растение",
            "Bookshelf": "Книжный стеллаж", "Floor Speaker": "Напольная колонка",
            "Bar Stool": "Барный стул", "Vase": "Ваза",
            "Imported Model": "Импортированная модель", "Planet": "Планета",
            "Ocean": "Океан", "Black Hole": "Чёрная дыра",
            "Neuro Tunnel": "Нейротуннель", "Asteroids": "Астероиды",
            "Particles": "Частицы",
            "Gaming PC": "Игровой ПК", "Retro Console": "Ретроконсоль", "Laptop": "Ноутбук",
            "Tablet": "Планшет", "Smartphone": "Смартфон", "Mechanical Keyboard": "Механическая клавиатура",
            "Studio Monitor": "Студийный монитор", "Headphones": "Наушники", "Camera": "Камера", "Drone": "Дрон",
            "Refrigerator": "Холодильник", "Microwave": "Микроволновка", "Coffee Machine": "Кофемашина",
            "Desk Fan": "Настольный вентилятор", "Robot Vacuum": "Робот-пылесос", "Washing Machine": "Стиральная машина",
            "Smart Speaker": "Умная колонка", "Projector": "Проектор", "Game Controller": "Геймпад", "VR Headset": "VR-шлем",
            "Modern Desk": "Современный стол", "Office Chair": "Офисное кресло", "Bookshelf XL": "Большой книжный шкаф",
            "Bed": "Кровать", "Wardrobe": "Шкаф", "Dining Table": "Обеденный стол", "Dining Chair": "Стул",
            "Floor Lamp": "Торшер", "Wall Clock": "Настенные часы", "Sofa XL": "Большой диван",
            "Plant Pot": "Горшок с растением", "Table Vase": "Настольная ваза", "Desk Organizer": "Органайзер",
            "Pendant Light": "Подвесной светильник", "Fish Tank": "Аквариум", "Skateboard": "Скейтборд",
            "Bicycle": "Велосипед", "Sports Car": "Спорткар", "Rocket": "Ракета", "Satellite": "Спутник",
            "Robot Character": "Робот-персонаж", "Astronaut": "Астронавт", "Alien": "Пришелец", "Knight": "Рыцарь",
            "Cute Monster": "Милый монстр", "Voxel Hero": "Воксельный герой", "Training Dummy": "Манекен",
            "Crystal": "Кристалл", "Mini Planet": "Мини-планета", "Portal": "Портал"
        }
        return labels[name] || name
    }
    function categoryFor(name) {
        const groups = {
            "Primitives": ["PBR Sphere","Cube","Torus","Cylinder","Cone"],
            "Electronics": ["Gaming PC","Retro Console","Laptop","Tablet","Smartphone","Mechanical Keyboard","Studio Monitor","Headphones","Camera","Drone","Refrigerator","Microwave","Coffee Machine","Desk Fan","Robot Vacuum","Washing Machine","Smart Speaker","Projector","Game Controller","VR Headset","Floor Speaker"],
            "Furniture": ["Sofa","Armchair","Coffee Table","Bookshelf","Bar Stool","Modern Desk","Office Chair","Bookshelf XL","Bed","Wardrobe","Dining Table","Dining Chair","Sofa XL"],
            "Decor": ["Desk Lamp","Indoor Plant","Vase","Plant Pot","Table Vase","Desk Organizer","Pendant Light","Fish Tank","Floor Lamp","Wall Clock"],
            "Transport": ["Skateboard","Bicycle","Sports Car","Rocket","Satellite"],
            "Characters": ["Robot Character","Astronaut","Alien","Knight","Cute Monster","Voxel Hero","Training Dummy"],
            "Fantasy": ["Crystal","Mini Planet","Portal"],
            "Scenes": ["Planet","Ocean","Black Hole","Neuro Tunnel","Asteroids","Particles"],
            "Imported": ["Imported Model"]
        }
        for (const key in groups) if (groups[key].indexOf(name) >= 0) return key
        return "Other"
    }
    property var visibleModels: root.models.filter(name =>
        (root.categoryFilter === "All" || root.categoryFor(name) === root.categoryFilter) &&
        (root.modelSearch.length === 0 || root.modelLabel(name).toLowerCase().indexOf(root.modelSearch.toLowerCase()) >= 0 || name.toLowerCase().indexOf(root.modelSearch.toLowerCase()) >= 0))
    property bool primitiveSelected: ["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone"].indexOf(modelType) >= 0
    property bool materialControlsVisible: primitiveSelected || root.categoryFor(root.modelType) !== "Other"
    function setViewerValue(key, value) {
        var next = Object.assign({}, appSettings.modelViewerSettings)
        next[key] = value
        appSettings.modelViewerSettings = next
    }
    function resetViewer() {
        appSettings.modelViewerSettings = {
            startAngle: -30, rotationX: 0, rotationY: 0, rotationZ: 0, tilt: 14, environmentIntensity: 1.8,
            autoRotateDelay: 4.1, shadowOpacity: 0.7, offsetX: 0, offsetY: 0, offsetZ: 0,
            exposure: 2, autoRotateSpeed: 0.3, autoRotate: true, floating: true
        }
    }
    function applyMaterialPreset(name) {
        const presets = {
            matte:   { metalness: 0.03, roughness: 0.94, light: 1.05 },
            plastic: { metalness: 0.04, roughness: 0.28, light: 1.2 },
            satin:   { metalness: 0.42, roughness: 0.38, light: 1.35 },
            chrome:  { metalness: 0.96, roughness: 0.075, light: 1.75 }
        }
        const preset = presets[name]
        if (!preset) return
        appSettings.sceneMetalness = preset.metalness
        appSettings.sceneRoughness = preset.roughness
        appSettings.modelLightIntensity = preset.light
    }


    Flickable {
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: content.implicitHeight
        ScrollBar.vertical: PoidesterScrollBar { }
        ColumnLayout {
            id: content
            width: parent.width
            spacing: 16
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text { text: root.tr("СТУДИЯ 3D-МОДЕЛЕЙ", "3D MODEL STUDIO"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.8 }
                Text { text: root.tr("Форма, материалы и стиль рендера", "Shape, materials and rendering style"); color: "#f3f6ff"; font.pixelSize: 25; font.bold: true }
                Text { text: root.tr("Настройки применяются к живому предпросмотру сцены.", "Settings apply directly to the live scene preview."); color: "#91a4c0"; font.pixelSize: 11 }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 246
                radius: root.themeRadius
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 9
                    Text { text: root.tr("ВЫБОР МОДЕЛИ / СЦЕНЫ", "MODEL / SCENE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                    PoidesterTextField {
                        Layout.fillWidth: true
                        placeholderText: root.tr("Поиск модели…", "Search models…")
                        text: root.modelSearch
                        onTextChanged: root.modelSearch = text
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        PoidesterComboBox {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            contentItem: Text {
                                leftPadding: 9
                                rightPadding: 30
                                text: parent.displayText
                                color: "#eaf1ff"
                                font.pixelSize: 11
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }
                            model: [
                                { value: "All", label: root.tr("Все категории", "All categories") },
                                { value: "Primitives", label: root.tr("Примитивы", "Primitives") },
                                { value: "Electronics", label: root.tr("Техника", "Electronics") },
                                { value: "Furniture", label: root.tr("Мебель", "Furniture") },
                                { value: "Decor", label: root.tr("Декор", "Decor") },
                                { value: "Transport", label: root.tr("Транспорт", "Transport") },
                                { value: "Characters", label: root.tr("Персонажи", "Characters") },
                                { value: "Fantasy", label: root.tr("Фантастика", "Fantasy") },
                                { value: "Scenes", label: root.tr("Сцены", "Scenes") },
                                { value: "Imported", label: root.tr("Импорт", "Imported") },
                                { value: "Other", label: root.tr("Другое", "Other") }
                            ]
                            textRole: "label"
                            onActivated: function(index) { root.categoryFilter = model[index].value }
                        }
                        Text {
                            text: root.visibleModels.length + " / " + root.models.length
                            color: root.accent
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                    PoidesterComboBox {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        contentItem: Text {
                            leftPadding: 9
                            rightPadding: 30
                            text: parent.displayText
                            color: "#eaf1ff"
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }
                        model: root.visibleModels
                        currentIndex: Math.max(0, root.visibleModels.indexOf(root.modelType))
                        displayText: root.modelLabel(root.modelType)
                        delegate: ItemDelegate {
                            required property var modelData
                            width: parent ? parent.width : 200
                            text: root.modelLabel(modelData)
                            highlighted: ComboBox.highlightedIndex === index
                        }
                        onActivated: function(index) { root.modelSelected(root.visibleModels[index]) }
                    }
                    Text { Layout.fillWidth: true; text: root.tr("Встроенная мебель, примитивы, планеты и процедурные сцены. Можно загрузить собственный GLB/glTF.", "Built-in furniture, primitives, planets and procedural scenes. You can also import your own GLB/glTF."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                radius: root.themeRadius
                color: root.surface
                border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 12
                    Text { text: root.tr("СТИЛЬ ОТОБРАЖЕНИЯ", "RENDER STYLE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 10
                        Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 74; radius: Math.max(9, root.themeRadius * 0.62)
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
                            Layout.fillWidth: true; Layout.preferredHeight: 74; radius: Math.max(9, root.themeRadius * 0.62)
                            enabled: ["PBR Sphere", "Cube", "Torus", "Cylinder", "Cone"].indexOf(root.modelType) >= 0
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
                radius: root.themeRadius; color: root.surface; border.color: root.borderColor
                RowLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 3
                        Text { text: root.tr("СВОЯ 3D-МОДЕЛЬ", "CUSTOM 3D MODEL"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Text {
                            Layout.fillWidth: true
                            text: root.importedStatus === "success" ? root.tr("Модель успешно загружена", "Model loaded successfully")
                                : root.importedStatus === "error" ? root.tr("Ошибка загрузки: ", "Load error: ") + root.importedError
                                : root.importedStatus === "loading" ? root.tr("Загрузка 3D-модели…", "Loading 3D model…")
                                : appSettings.customModelUrl.length > 0 ? root.tr("Файл выбран, ожидается загрузка", "File selected, waiting to load")
                                : root.tr("Импортируй модель GLB или glTF.", "Import a GLB or glTF model.")
                            color: root.importedStatus === "error" ? "#ff8a9b" : "#91a4c0"
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                    PoidesterButton { text: root.tr("Импорт GLB / glTF…", "Import GLB / glTF…"); onClicked: { if (appSettings.importModel()) { appSettings.pixelModelMode = false; root.modelSelected("Imported Model") } } }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: root.themeRadius
                color: root.surface
                border.color: root.borderColor
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text { text: root.tr("СВОЯ ФОТОГРАФИЯ / ТЕКСТУРА", "YOUR PHOTO / TEXTURE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Text {
                            Layout.fillWidth: true
                            text: appSettings.sceneTextureUrl.length > 0
                                ? root.tr("Изображение подключено к материалу предпросмотра.", "Image is applied to the preview material.")
                                : root.tr("Загрузи PNG, JPG, WebP или BMP — фото станет текстурой модели.", "Import PNG, JPG, WebP or BMP to use your photo as a model texture.")
                            color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap
                        }
                    }
                    PoidesterButton {
                        text: appSettings.sceneTextureUrl.length > 0
                            ? root.tr("Заменить фото", "Replace photo")
                            : root.tr("Загрузить фото", "Import photo")
                        onClicked: appSettings.importSceneTexture()
                    }
                    PoidesterButton {
                        visible: appSettings.sceneTextureUrl.length > 0
                        text: root.tr("Сбросить", "Clear")
                        onClicked: appSettings.clearSceneTexture()
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 490
                radius: root.themeRadius; color: root.surface; border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 10
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("МАСШТАБ МОДЕЛИ", "MODEL SCALE"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelScale * 100) + "%"; color: root.accent; font.pixelSize: 11; font.bold: true }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0.55; to: 1.65; value: appSettings.modelScale; onMoved: appSettings.modelScale = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { visible: root.materialControlsVisible; text: root.tr("Металличность", "Metalness"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.sceneMetalness * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0; to: 1; value: appSettings.sceneMetalness; onMoved: appSettings.sceneMetalness = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { visible: root.primitiveSelected; text: root.tr("Шероховатость", "Roughness"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.sceneRoughness * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { visible: root.primitiveSelected; Layout.fillWidth: true; from: 0.02; to: 1; value: appSettings.sceneRoughness; onMoved: appSettings.sceneRoughness = value }
                    Text { text: root.tr("ПРЕСЕТЫ МАТЕРИАЛА", "MATERIAL PRESETS"); color: "#91a4c0"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: 7
                        columnSpacing: 7
                        PoidesterButton { Layout.fillWidth: true; text: root.tr("Матовый", "Matte"); accentColor: "#a9b5c8"; onClicked: root.applyMaterialPreset("matte") }
                        PoidesterButton { Layout.fillWidth: true; text: root.tr("Пластик", "Plastic"); accentColor: "#6cbbff"; onClicked: root.applyMaterialPreset("plastic") }
                        PoidesterButton { Layout.fillWidth: true; text: root.tr("Сатин", "Satin"); accentColor: "#d3b9ff"; onClicked: root.applyMaterialPreset("satin") }
                        PoidesterButton { Layout.fillWidth: true; text: root.tr("Хром", "Chrome"); accentColor: "#e1e9f5"; onClicked: root.applyMaterialPreset("chrome") }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.tr("Пресеты управляют материалами процедурных объектов и примитивов. Импортированные GLB/glTF сохраняют материалы исходной модели.",
                                      "Presets control procedural objects and primitives. Imported GLB/glTF files keep their source materials.")
                        color: "#91a4c0"
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { visible: root.primitiveSelected; text: root.tr("Скорость вращения", "Rotation speed"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelRotationSpeed.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { visible: root.primitiveSelected; Layout.fillWidth: true; from: 0.25; to: 2.5; value: appSettings.modelRotationSpeed; onMoved: appSettings.modelRotationSpeed = value }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Сила освещения", "Light intensity"); color: "#eaf1ff"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelLightIntensity.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0.25; to: 2.5; value: appSettings.modelLightIntensity; onMoved: appSettings.modelLightIntensity = value }

                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1190
                radius: root.themeRadius; color: root.surface; border.color: root.borderColor
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 9
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("КАМЕРА И ОКРУЖЕНИЕ", "CAMERA & ENVIRONMENT"); color: "#eaf1ff"; font.pixelSize: 11; font.bold: true }
                        Item { Layout.fillWidth: true }
                        PoidesterButton { text: root.tr("В центр", "Center & fit"); onClicked: { root.resetViewer(); root.cameraDistanceRequested(430); root.resetViewRequested() } }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Дистанция камеры", "Camera distance"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(root.cameraDistance) + " u"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider {
                        Layout.fillWidth: true
                        from: 240; to: 760; stepSize: 5
                        value: root.cameraDistance
                        onMoved: root.cameraDistanceRequested(value)
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Начальный угол", "Start angle"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.startAngle) + "°"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -180; to: 180; value: appSettings.modelViewerSettings.startAngle; onMoved: root.setViewerValue("startAngle", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Наклон камеры", "Camera tilt"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.tilt) + "°"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -25; to: 75; value: appSettings.modelViewerSettings.tilt; onMoved: root.setViewerValue("tilt", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Интенсивность окружения", "Environment intensity"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.environmentIntensity.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0; to: 4; value: appSettings.modelViewerSettings.environmentIntensity; onMoved: root.setViewerValue("environmentIntensity", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Экспозиция", "Exposure"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.exposure.toFixed(2); color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0.25; to: 4; value: appSettings.modelViewerSettings.exposure; onMoved: root.setViewerValue("exposure", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Прозрачность контактной тени", "Contact shadow opacity"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.shadowOpacity * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0; to: 1; value: appSettings.modelViewerSettings.shadowOpacity; onMoved: root.setViewerValue("shadowOpacity", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Вертикальное смещение", "Vertical offset"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.offsetY.toFixed(2); color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -2; to: 2; value: appSettings.modelViewerSettings.offsetY; onMoved: root.setViewerValue("offsetY", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Смещение по X", "Horizontal offset X"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.offsetX.toFixed(2); color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -2; to: 2; value: appSettings.modelViewerSettings.offsetX; onMoved: root.setViewerValue("offsetX", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Смещение по Z", "Depth offset Z"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.offsetZ.toFixed(2); color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -2; to: 2; value: appSettings.modelViewerSettings.offsetZ; onMoved: root.setViewerValue("offsetZ", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Поворот по X", "Rotation X"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.rotationX) + "°"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -180; to: 180; stepSize: 1; value: appSettings.modelViewerSettings.rotationX; onMoved: root.setViewerValue("rotationX", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Поворот по Y", "Rotation Y"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.rotationY) + "°"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -180; to: 180; stepSize: 1; value: appSettings.modelViewerSettings.rotationY; onMoved: root.setViewerValue("rotationY", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Поворот по Z", "Rotation Z"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(appSettings.modelViewerSettings.rotationZ) + "°"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: -180; to: 180; stepSize: 1; value: appSettings.modelViewerSettings.rotationZ; onMoved: root.setViewerValue("rotationZ", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Задержка автоповорота", "Auto-rotate delay"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.autoRotateDelay.toFixed(1) + " s"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0; to: 30; value: appSettings.modelViewerSettings.autoRotateDelay; onMoved: root.setViewerValue("autoRotateDelay", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.tr("Скорость автоповорота", "Auto-rotate speed"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: appSettings.modelViewerSettings.autoRotateSpeed.toFixed(2) + "×"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider { Layout.fillWidth: true; from: 0.05; to: 2; value: appSettings.modelViewerSettings.autoRotateSpeed; onMoved: root.setViewerValue("autoRotateSpeed", value) }
                    RowLayout {
                        Layout.fillWidth: true
                        PoidesterSwitch { checked: appSettings.modelViewerSettings.autoRotate; onToggled: root.setViewerValue("autoRotate", checked) }
                        Text { text: root.tr("Автоматическое вращение", "Auto rotation"); color: "#cbd8eb"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        PoidesterSwitch { checked: appSettings.modelViewerSettings.floating; onToggled: root.setViewerValue("floating", checked) }
                        Text { text: root.tr("Плавание", "Float"); color: "#cbd8eb"; font.pixelSize: 10 }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { text: root.tr("Текстуры и HDRI настраиваются в Цветовой студии.", "Textures and HDRI are configured in Color Studio."); color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            }
        }
    }
}
