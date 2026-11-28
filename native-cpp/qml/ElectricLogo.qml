import QtQuick

Item {
    id: root
    property color accent: "#78a8ff"
    property int frame: 0
    Canvas {
        id: logoCanvas
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0,0,width,height)
            const pulse = 0.72 + Math.sin(root.frame * 0.08) * 0.2
            c.lineCap = "round"
            c.lineJoin = "round"
            c.strokeStyle = root.accent
            c.lineWidth = 2.4
            c.shadowColor = root.accent
            c.shadowBlur = 7 + pulse * 7
            c.beginPath()
            c.arc(width/2,height/2,width*0.34,Math.PI*0.22,Math.PI*1.78)
            c.stroke()
            c.beginPath()
            c.moveTo(width*0.61,height*0.20)
            c.lineTo(width*0.39,height*0.51)
            c.lineTo(width*0.57,height*0.51)
            c.lineTo(width*0.34,height*0.82)
            c.stroke()
            c.shadowBlur = 0
        }
    }
    Timer { interval: 60; repeat: true; running: root.visible; onTriggered: { root.frame = (root.frame+1)%10000; logoCanvas.requestPaint() } }
}