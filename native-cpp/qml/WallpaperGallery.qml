import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color panel: "#17243a"
    property color borderColor: "#344a69"
    property int cornerRadius: 18
    property var scenes: []
    property string selectedScene: "PBR Sphere"
    signal sceneChosen(string scene)
    property string searchText: ""
    property string category: "all"
    property string appliedName: ""
    function tr(ru, en) { return language === "ru" ? ru : en }
    function description(name) {
        const d = {
            "PBR Sphere": tr("Объёмная металлическая сфера с настраиваемыми материалами и отражениями.","A metallic 3D sphere with adjustable materials and reflections."),
            "Voxel Hero": tr("Пиксельный персонаж из объёмных блоков с неоновыми акцентами.","A block-built voxel character with neon accents."),
            "Retro Console": tr("Ретро-техника в пиксельной эстетике — для игрового рабочего стола.","Retro hardware in a pixel-inspired style for a gaming desktop."),
            "Game Controller": tr("Игровой контроллер в объёмном low-poly стиле.","A game controller in a dimensional low-poly style."),
            "Planet": tr("Планета с мягкой атмосферой, вращением и погодными слоями.","A planet with a soft atmosphere, rotation and weather layers."),
            "Ocean": tr("Абстрактный океанический горизонт с холодной палитрой.","An abstract ocean horizon with a cool palette."),
            "Black Hole": tr("Тёмный центр и светящиеся орбитальные кольца.","A dark core surrounded by luminous orbital rings."),
            "Particles": tr("Движущееся поле частиц с аудиореактивным масштабированием.","A moving particle field with audio-reactive scaling."),
            "Neuro Tunnel": tr("Глубокий неоновый тоннель с эффектом движения.","A deep neon tunnel with a sense of motion."),
            "Asteroids": tr("Космическое поле с астероидами и медленным дрейфом.","A space field with asteroids and slow drift.")
        }
        return d[name] || tr("Анимированная сцена poidester.","An animated poidester scene.")
    }
    function glyph(name) {
        const g = {"PBR Sphere":"◉","Planet":"◌","Ocean":"≈","Black Hole":"◎","Particles":"✧","Neuro Tunnel":"⌁","Asteroids":"✦","Voxel Hero":"▦","Retro Console":"▣","Game Controller":"⌘"}
        return g[name] || "✧"
    }
    function colorFor(index) {
        const palette = ["#6e9fff","#42cfa8","#e17cff","#ff9a68","#8bdcff","#f08bb4","#b7e36a"]
        return palette[index % palette.length]
    }
    function isPixelScene(name) {
        return ["Voxel Hero", "Retro Console", "Game Controller"].indexOf(name) >= 0
    }
    function isSpaceScene(name) {
        return ["Planet", "Ocean", "Black Hole", "Asteroids"].indexOf(name) >= 0
    }
    function categoryIndex(name) {
        return ["all", "space", "objects", "pixel", "favorites"].indexOf(name)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 3
                Text { text: root.tr("КАТАЛОГ ЖИВЫХ ОБОЕВ","LIVE WALLPAPER GALLERY"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.6 }
                Text { text: root.tr("Выбери атмосферу рабочего стола","Choose your desktop atmosphere"); color: "#f2f6ff"; font.pixelSize: 23; font.bold: true }
                Text { text: root.tr("Карточки показывают тип сцены и описание — без маленьких превью. Нажми, чтобы применить.","Cards show the scene type and details — no tiny previews. Click to apply."); color: "#93a5c1"; font.pixelSize: 11 }
            }
            Item { Layout.fillWidth: true }
            PoidesterTextField {
                Layout.preferredWidth: 230
                placeholderText: root.tr("Найти сцену…","Search scenes…")
                text: root.searchText
                onTextChanged: root.searchText = text
                color: "#edf4ff"
                background: Rectangle { radius: 13; color: "#101a2b"; border.color: root.borderColor }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: appSettings.sceneTextureUrl.length > 0 ? 116 : 88
            radius: root.cornerRadius
            color: root.panel
            border.color: root.borderColor
            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12
                Rectangle {
                    Layout.preferredWidth: appSettings.sceneTextureUrl.length > 0 ? 126 : 44
                    Layout.fillHeight: true
                    radius: Math.max(8, root.cornerRadius - 6)
                    color: "#0d1728"
                    clip: true
                    Image {
                        anchors.fill: parent
                        source: appSettings.sceneTextureUrl
                        visible: appSettings.sceneTextureUrl.length > 0
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: appSettings.sceneTextureUrl.length === 0
                        text: "▧"
                        color: root.accent
                        font.pixelSize: 24
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: root.tr("ТВОЁ ФОТО", "YOUR PHOTO"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2 }
                    Text {
                        Layout.fillWidth: true
                        text: appSettings.sceneTextureUrl.length > 0
                            ? root.tr("Изображение подключено как текстура 3D-сцены и живых обоев.", "Image is connected as a texture for the 3D scene and live wallpaper.")
                            : root.tr("Добавь собственное изображение — оно станет текстурой сцены и живых обоев.", "Import an image to use it as the scene and live-wallpaper texture.")
                        color: "#9badc7"; font.pixelSize: 10; wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        spacing: 8
                        PoidesterButton {
                            text: appSettings.sceneTextureUrl.length > 0 ? root.tr("Заменить", "Replace") : root.tr("Загрузить фото", "Import photo")
                            onClicked: {
                                if (appSettings.importSceneTexture()) {
                                    root.sceneChosen("PBR Sphere")
                                    root.selectedScene = "PBR Sphere"
                                    root.appliedName = root.tr("Моё фото", "My photo")
                                }
                            }
                        }
                        PoidesterButton {
                            visible: appSettings.sceneTextureUrl.length > 0
                            text: root.tr("Убрать", "Remove")
                            onClicked: appSettings.clearSceneTexture()
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.cornerRadius + 4
            color: Qt.rgba(root.panel.r, root.panel.g, root.panel.b, 0.76)
            border.color: root.borderColor
            clip: true
            Flickable {
                id: scroll
                anchors.fill: parent
                anchors.margins: 16
                contentWidth: width
                contentHeight: content.implicitHeight
                clip: true
                ScrollBar.vertical: PoidesterScrollBar { }
                ScrollBar.vertical: PoidesterScrollBar { }
                ColumnLayout {
                    id: content
                    width: scroll.width
                    spacing: 18
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        clip: true
                        Rectangle {
                            id: activeTabPill
                            x: root.categoryIndex(root.category) * (width + 6)
                            y: 1
                            width: Math.max(54, (parent.width - 24) / 5)
                            height: 36
                            radius: root.cornerRadius
                            color: root.accent
                            Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                        }
                        Row {
                            anchors.fill: parent
                            spacing: 6
                            Repeater {
                                model: [
                                    {id:"all",label:root.tr("Все","All")},
                                    {id:"space",label:root.tr("Космос","Space")},
                                    {id:"objects",label:root.tr("Объекты","Objects")},
                                    {id:"pixel",label:root.tr("Пиксели","Pixel")},
                                    {id:"favorites",label:root.tr("Избранное","Saved")}
                                ]
                                delegate: Item {
                                    required property var modelData
                                    width: 92
                                    height: 38
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        color: root.category === modelData.id ? "#08111f" : "#c5d3e7"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                    MouseArea { anchors.fill: parent; onClicked: root.category = modelData.id }
                                }
                            }
                        }
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: width > 980 ? 3 : width > 600 ? 2 : 1
                        columnSpacing: 13
                        rowSpacing: 13
                        Repeater {
                            model: root.scenes.filter(function(s) {
                                const query = root.searchText.toLowerCase()
                                const matchesSearch = s.toLowerCase().indexOf(query) >= 0 ||
                                    root.description(s).toLowerCase().indexOf(query) >= 0
                                const space = root.isSpaceScene(s)
                                const pixel = root.isPixelScene(s)
                                const favorite = appSettings.favoriteScenes.indexOf(s) >= 0
                                const matchesCategory = root.category === "all" ||
                                    (root.category === "space" ? space :
                                     root.category === "objects" ? !space && !pixel :
                                     root.category === "pixel" ? pixel :
                                     root.category === "favorites" ? favorite : true)
                                return matchesSearch && matchesCategory
                            })
                            delegate: Item {
                                id: cardDelegate
                                required property string modelData
                                required property int index
                                Layout.fillWidth: true
                                Layout.preferredHeight: 226
                                property bool flipped: false
                                Rectangle {
                                    id: card
                                    anchors.fill: parent
                                    radius: root.cornerRadius
                                    color: Qt.darker(root.panel, 1.10)
                                    border.width: root.selectedScene === modelData ? 2 : 1
                                    border.color: root.selectedScene === modelData ? root.accent : root.borderColor
                                    clip: true
                                    transform: Rotation { origin.x: card.width/2; origin.y: card.height/2; axis.x: 0; axis.y: 1; axis.z: 0; angle: cardDelegate.flipped ? 180 : 0 }
                                    scale: 1.0
                                    Rectangle { anchors.fill: parent; opacity: 0.18; gradient: Gradient { GradientStop { position: 0; color: root.colorFor(index) } GradientStop { position: 1; color: Qt.darker(root.panel, 1.10) } } }
                                    ColumnLayout {
                                        anchors.fill: parent; anchors.margins: 14; spacing: 7
                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 64
                                            radius: 13
                                            clip: true
                                            gradient: Gradient {
                                                GradientStop { position: 0; color: Qt.lighter(root.colorFor(index), 1.15) }
                                                GradientStop { position: 1; color: Qt.darker(root.colorFor(index), 2.0) }
                                            }
                                            Rectangle {
                                                width: 84; height: 84; radius: 42
                                                x: parent.width - 66; y: -27
                                                color: "#66ffffff"; opacity: 0.18
                                            }
                                            Rectangle {
                                                width: 54; height: 54; radius: 27
                                                x: parent.width - 110; y: 30
                                                color: "#aaffffff"; opacity: 0.13
                                            }
                                            Text {
                                                anchors.centerIn: parent
                                                text: root.glyph(modelData)
                                                color: "#f8fbff"
                                                font.pixelSize: 38
                                                font.bold: true
                                            }
                                            Text {
                                                anchors.right: parent.right; anchors.bottom: parent.bottom
                                                anchors.margins: 8
                                                text: root.selectedScene === modelData ? "●" : "○"
                                                color: "#f5f8ff"; font.pixelSize: 12
                                            }
                                        }
                                        Text { text: modelData; color: "#f1f5ff"; font.pixelSize: 16; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true }
                                        Text {
                                            Layout.fillWidth: true
                                            text: root.description(modelData)
                                            color: "#91a4c1"; font.pixelSize: 10
                                            wrapMode: Text.WordWrap
                                            maximumLineCount: 2
                                            elide: Text.ElideRight
                                        }
                                        Item { Layout.fillHeight: true }
                                        AnimatedActionButton {
                                            z: 1
                                            Layout.fillWidth: true
                                            height: 34
                                            text: root.tr("Применить обои","Apply wallpaper")
                                            accent: root.accent
                                            onClicked: {
                                                root.sceneChosen(modelData)
                                                root.appliedName = modelData
                                                successTimer.restart()
                                            }
                                        }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: false
                                        onClicked: {
                                            root.sceneChosen(modelData)
                                            root.appliedName = modelData
                                            successTimer.restart()
                                        }
                                    }
                                    PoidesterToolButton {
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.margins: 8
                                        z: 3
                                        text: appSettings.favoriteScenes.indexOf(modelData) >= 0 ? "★" : "☆"
                                        palette.buttonText: appSettings.favoriteScenes.indexOf(modelData) >= 0 ? root.accent : "#c5d3e7"
                                        onClicked: appSettings.toggleFavoriteScene(modelData)
                                    }
                                    PoidesterToolButton {
                                        anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8
                                        text: "i"; z: 2
                                        onClicked: cardDelegate.flipped = !cardDelegate.flipped
                                    }
                                    Item {
                                        anchors.fill: parent
                                        visible: cardDelegate.flipped
                                        rotation: 180
                                        Rectangle { anchors.fill: parent; radius: root.cornerRadius; color: Qt.lighter(root.panel, 1.08); border.color: root.accent }
                                        ColumnLayout {
                                            anchors.fill: parent; anchors.margins: 18; spacing: 10
                                            Text { text: root.tr("О СЦЕНЕ","ABOUT THIS SCENE"); color: root.accent; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                                            Text { text: modelData; color: "#f3f6ff"; font.pixelSize: 17; font.bold: true }
                                            Text { Layout.fillWidth: true; text: root.description(modelData); color: "#aebdd2"; font.pixelSize: 11; wrapMode: Text.WordWrap }
                                            Item { Layout.fillHeight: true }
                                            AnimatedActionButton { z: 1; Layout.fillWidth: true; height: 38; text: root.tr("Применить","Apply"); accent: "#35105f"; onClicked: { root.sceneChosen(modelData); root.appliedName = modelData; successTimer.restart(); cardDelegate.flipped = false } }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 16
                        color: "#111d31"
                        border.color: "#30445f"
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 15; spacing: 13
                            Text { text: "✦"; color: root.accent; font.pixelSize: 30 }
                            ColumnLayout {
                                spacing: 3
                                Text { text: root.tr("Сцена применяется сразу","The scene is applied instantly"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                                Text { text: root.tr("Нажми ☆, чтобы сохранить сцену в избранное. Для запуска на рабочем столе открой «Мониторы».","Tap ☆ to save a scene. To run it on the desktop, open Displays."); color: "#91a4c1"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: root.appliedName.length > 0
        color: "#99060b14"
        z: 20
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Rectangle {
            width: 340; height: 166; anchors.centerIn: parent; radius: root.cornerRadius + 4
            color: "#18283f"; border.color: root.accent; border.width: 1.5
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 22; spacing: 9
                Text { text: "✓"; color: "#7de0b0"; font.pixelSize: 30; Layout.alignment: Qt.AlignHCenter }
                Text { text: root.tr("Обои применены","Wallpaper applied"); color: "#f3f7ff"; font.pixelSize: 17; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                Text { text: root.appliedName; color: root.accent; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.appliedName = "" }
    }
    Timer { id: successTimer; interval: 1500; onTriggered: root.appliedName = "" }
}
