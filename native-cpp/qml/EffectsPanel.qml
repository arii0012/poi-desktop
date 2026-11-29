import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string language: "ru"
    property color accent: "#78a8ff"
    property color surface: "#17243a"
    property color borderColor: "#344a69"
    property int cornerRadius: 18
    property int frameRate: 0
    function tr(ru, en) { return language === "ru" ? ru : en }
    function effectOn(name) { return !!appSettings.backgroundEffects[name] }
    function setEnabled(name, value) { appSettings.setBackgroundEffectEnabled(name, value) }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: effectsColumn.implicitHeight
        clip: true
        ScrollBar.vertical: PoidesterScrollBar { }
        ColumnLayout {
            id: effectsColumn
            width: parent.width
            spacing: 15
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 3
                    Text { text: root.tr("АТМОСФЕРНЫЕ ЭФФЕКТЫ","AMBIENT BACKGROUNDS"); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
                    Text { text: root.tr("Собери свой фон","Compose your own background"); color: "#f3f7ff"; font.pixelSize: 23; font.bold: true }
                    Text { text: root.tr("Каждый слой можно включать отдельно. Изменения сохраняются автоматически.","Each layer can be toggled separately. Changes are saved automatically."); color: "#9badc8"; font.pixelSize: 11 }
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    width: 154; height: 142; radius: root.cornerRadius + 2; color: "#101a2b"; border.color: root.borderColor
                    Canvas {
                        id: dial
                        anchors.centerIn: parent
                        width: 112; height: 112
                        property real progress: Math.max(0, Math.min(1, root.frameRate / 120))
                        onProgressChanged: requestPaint()
                        onPaint: {
                            const c = getContext("2d")
                            c.clearRect(0,0,width,height)
                            const cx=width/2, cy=height/2, r=42
                            c.lineWidth=5; c.lineCap="round"
                            c.beginPath(); c.arc(cx,cy,r,Math.PI*0.78,Math.PI*2.22)
                            c.strokeStyle="#2a3a53"; c.stroke()
                            c.beginPath(); c.arc(cx,cy,r,Math.PI*0.78,Math.PI*0.78+Math.PI*1.44*progress)
                            c.strokeStyle=root.accent; c.stroke()
                            c.shadowColor=root.accent; c.shadowBlur=10
                            c.beginPath(); c.arc(cx+Math.cos(Math.PI*0.78+Math.PI*1.44*progress)*r,cy+Math.sin(Math.PI*0.78+Math.PI*1.44*progress)*r,4,0,Math.PI*2)
                            c.fillStyle=root.accent; c.fill(); c.shadowBlur=0
                        }
                    }
                    Column {
                        anchors.centerIn: parent; spacing: 0
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.frameRate; color: "#f4f7ff"; font.pixelSize: 24; font.bold: true }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "FPS"; color: "#90a3c0"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                    }
                    Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 8; anchors.horizontalCenter: parent.horizontalCenter; text: root.tr("Частота кадров","Frame rate"); color: "#7f93b2"; font.pixelSize: 9 }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                radius: Math.max(10, root.cornerRadius * 0.88)
                color: "#111d30"
                border.color: root.borderColor
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 14
                    ColumnLayout {
                        Layout.preferredWidth: 170
                        spacing: 3
                        Text { text: root.tr("Яркость эффектов","Effect intensity"); color: "#eef4ff"; font.pixelSize: 12; font.bold: true }
                        Text { text: Math.round(appSettings.backgroundEffectsIntensity * 100) + "%"; color: root.accent; font.pixelSize: 10 }
                    }
                    PoidesterSlider {
                        Layout.fillWidth: true
                        from: 0.35
                        to: 1.0
                        value: appSettings.backgroundEffectsIntensity
                        onMoved: appSettings.backgroundEffectsIntensity = value
                    }
                    PoidesterButton {
                        text: root.tr("Максимум","Max")
                        onClicked: appSettings.backgroundEffectsIntensity = 1.0
                    }
                }
            }
            GridLayout {
                Layout.fillWidth: true
                columns: width > 680 ? 2 : 1
                columnSpacing: 12; rowSpacing: 12
                Repeater {
                    model: [
                        {id:"boids",title:"Boids ecosystem",ru:"Рой частиц",desc:"Частицы движутся группами и обходят курсор.",descEn:"Particles move in groups and flow around the cursor.",icon:"✧"},
                        {id:"beam",title:"Animated beam",ru:"Световые лучи",desc:"Диагональные лучи проходят через фон.",descEn:"Diagonal light beams sweep across the background.",icon:"╱"},
                        {id:"grid",title:"Interactive grid",ru:"Интерактивная сетка",desc:"Точки подсвечиваются рядом с курсором.",descEn:"Dots glow near the cursor.",icon:"▦"},
                        {id:"gradient",title:"Moving gradient",ru:"Движущийся градиент",desc:"Мягкая цветовая подложка медленно меняется.",descEn:"A soft color wash shifts slowly.",icon:"◒"},
                        {id:"stars",title:"Shooting stars",ru:"Падающие звёзды",desc:"Светящиеся следы пересекают пространство.",descEn:"Glowing trails cross the scene.",icon:"✦"},
                        {id:"zigzag",title:"Zigzag waves",ru:"Волны-зигзаги",desc:"Тонкие волны создают глубину и движение.",descEn:"Thin waves add depth and motion.",icon:"〰"},
                        {id:"cursorGlow",title:"Glow cursor",ru:"Свечение курсора",desc:"Мягкое свечение следует за указателем.",descEn:"A soft glow follows the pointer.",icon:"◎"},
                        {id:"plasma",title:"Plasma wave",ru:"Плазменные волны",desc:"Несколько ярких слоёв плазмы с плавным движением.",descEn:"Layered plasma waves move smoothly across the screen.",icon:"≋"},
                        {id:"flux",title:"Flux lines",ru:"Потоки энергии",desc:"Тонкие световые нити образуют динамические потоки.",descEn:"Fine luminous strands form flowing energy streams.",icon:"〰"},
                        {id:"liquid",title:"Liquid ether",ru:"Жидкий эфир",desc:"Мягкие цветные световые облака движутся по экрану.",descEn:"Soft colored light clouds drift across the screen.",icon:"◉"},
                        {id:"dotfield",title:"Luminous dot field",ru:"Световое поле точек",desc:"Пульсирующие точки реагируют на положение курсора.",descEn:"Pulsing dots react to the cursor position.",icon:"⠿"},
                        {id:"rings",title:"Magic rings",ru:"Магические кольца",desc:"Объёмные орбитальные кольца медленно вращаются.",descEn:"Volumetric orbital rings rotate slowly.",icon:"◎"}
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true; Layout.preferredHeight: 86
                        radius: Math.max(10, root.cornerRadius * 0.88)
                        color: effectOn(modelData.id) ? Qt.rgba(root.accent.r,root.accent.g,root.accent.b,0.12) : "#111d30"
                        border.width: effectOn(modelData.id) ? 1.5 : 1
                        border.color: effectOn(modelData.id) ? root.accent : root.borderColor
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 13; spacing: 12
                            Text { text: modelData.icon; color: root.accent; font.pixelSize: 25; Layout.preferredWidth: 32 }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text { text: root.language === "ru" ? modelData.ru : modelData.title; color: "#eff4ff"; font.pixelSize: 12; font.bold: true }
                                Text { text: root.language === "ru" ? modelData.desc : modelData.descEn; color: "#91a4c0"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            }
                            PoidesterSwitch { checked: effectOn(modelData.id); onToggled: setEnabled(modelData.id, checked) }
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 74
                radius: Math.max(10, root.cornerRadius * 0.88); color: "#111d30"; border.color: root.borderColor
                RowLayout {
                    anchors.fill: parent; anchors.margins: 14
                    Text { text: root.tr("Быстрые пресеты","Quick mixes"); color: "#eaf1ff"; font.pixelSize: 12; font.bold: true }
                    Item { Layout.fillWidth: true }
                    PoidesterButton {
                        text: root.tr("Космос","Cosmic")
                        onClicked: {
                            setEnabled("stars",true); setEnabled("beam",true); setEnabled("gradient",true)
                            setEnabled("grid",false); setEnabled("boids",false); setEnabled("zigzag",false); setEnabled("cursorGlow",true); setEnabled("plasma",false); setEnabled("flux",false); setEnabled("liquid",true); setEnabled("dotfield",false); setEnabled("rings",true)
                        }
                    }
                    PoidesterButton {
                        text: root.tr("Техно","Tech")
                        onClicked: {
                            setEnabled("grid",true); setEnabled("beam",true); setEnabled("zigzag",true)
                            setEnabled("boids",true); setEnabled("stars",false); setEnabled("gradient",true); setEnabled("cursorGlow",true); setEnabled("plasma",true); setEnabled("flux",true); setEnabled("liquid",false); setEnabled("dotfield",true); setEnabled("rings",false)
                        }
                    }
                    PoidesterButton {
                        text: root.tr("Очистить","Clear")
                        onClicked: {
                            setEnabled("boids",false); setEnabled("beam",false); setEnabled("grid",false)
                            setEnabled("gradient",false); setEnabled("stars",false); setEnabled("zigzag",false); setEnabled("cursorGlow",false); setEnabled("plasma",false); setEnabled("flux",false); setEnabled("liquid",false); setEnabled("dotfield",false); setEnabled("rings",false)
                        }
                    }
                }
            }
        }
    }
}
