import QtQuick
import "Estilo.js" as T

// Plano esquemático local. Los puntos son posiciones relativas del dibujo.
Panel {
    id: mapa
    clip: true
    property bool enVuelo: false
    property bool retorno: false
    property bool ruta: true
    property bool inspeccion: false
    property int elegido: -1
    property var puntos: [[0.21,0.69],[0.21,0.30],[0.47,0.30],[0.47,0.69],[0.74,0.69],[0.74,0.30]]
    property var marcas: []
    property real zoom: 1
    property int giro: 0
    property bool sinFondo: false
    property bool estrecha: false
    property bool editar: false
    property bool cerca: false
    property bool fuera: false
    readonly property real posicionX: fuera ? 0.875 : 0.61
    signal seleccionar(int numero)
    signal colocar(real px, real py)
    color: T.fondo

    Item {
        id: plano
        anchors.fill: parent
        scale: mapa.zoom
        rotation: mapa.giro
        Canvas {
            id: suelo
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                var w = width, h = height
                ctx.reset()
                ctx.fillStyle = T.fondo
                ctx.fillRect(0,0,w,h)
                if (!mapa.sinFondo) {
                    ctx.fillStyle = "#dbe6d6"
                    ctx.fillRect(0,0,w,h)
                    ctx.fillStyle = "#ccddc6"
                    ctx.fillRect(0,0,w*.32,h)
                    ctx.fillRect(w*.56,h*.17,w*.38,h*.74)
                    ctx.fillStyle = "#f3f0e2"
                    ctx.fillRect(w*.11,h*.16,w*.74,h*.67)
                    ctx.fillRect(0,h*.48,w,h*.046)
                    ctx.fillRect(w*.078,0,w*.025,h)
                    ctx.fillRect(w*.87,0,w*.024,h)
                    ctx.fillStyle = "#a3c8d8"
                    ctx.fillRect(w*.92,0,w*.035,h)
                    for (var i=0; i<3; i++) {
                        for (var j=0; j<2; j++) {
                            var x0 = (.133+i*.247)*w
                            var y0 = (.193+j*.346)*h
                            ctx.fillStyle = "#d5dcd6"
                            ctx.fillRect(x0,y0,w*.20,h*.26)
                            for (var f=0; f<6; f++) {
                                for (var p=0; p<10; p++) {
                                    ctx.fillStyle = (p+f)%3 ? "#91aab8" : "#849eae"
                                    ctx.fillRect(x0+.005*w+p*w*.019, y0+h*(.013+f*.041), w*.018, h*.027)
                                }
                            }
                        }
                    }
                } else {
                    ctx.strokeStyle = "#bac6cd"
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    for (var a=0;a<w;a+=54) { ctx.moveTo(a,0); ctx.lineTo(a,h) }
                    for (var b=0;b<h;b+=54) { ctx.moveTo(0,b); ctx.lineTo(w,b) }
                    ctx.stroke()
                }
                if (!mapa.ruta) return
                var limite = mapa.estrecha ? .155 : .115
                ctx.lineWidth = 5
                ctx.strokeStyle = mapa.cerca ? T.ocre : T.verde
                ctx.setLineDash([17,9])
                ctx.strokeRect(w*limite,h*.155,w*(.96-2*limite),h*.68)
                ctx.setLineDash([])
                var pts = mapa.puntos
                ctx.beginPath()
                ctx.moveTo(w*.155, h*.76)
                for (var k=0;k<pts.length;k++) ctx.lineTo(w*pts[k][0],h*pts[k][1])
                ctx.strokeStyle = "white"
                ctx.lineWidth = 10
                ctx.stroke()
                ctx.strokeStyle = T.azul
                ctx.lineWidth = 5
                ctx.stroke()
                if (mapa.retorno) {
                    ctx.beginPath()
                    ctx.moveTo(w*mapa.posicionX,h*.69)
                    ctx.lineTo(w*.155,h*.76)
                    ctx.setLineDash([15,8])
                    ctx.lineWidth = 7
                    ctx.strokeStyle = T.rojo
                    ctx.stroke()
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            enabled: mapa.editar
            cursorShape: Qt.CrossCursor
            onClicked: function(mouse) { mapa.colocar(mouse.x / width, mouse.y / height) }
        }
        Repeater {
            model: mapa.ruta ? mapa.puntos : []
            delegate: Boton {
                objectName: "punto" + index
                width: 52; height: 52
                x: modelData[0]*plano.width - 26
                y: modelData[1]*plano.height - 26
                rotation: -mapa.giro
                principal: mapa.elegido === index
                visible: !mapa.enVuelo
                text: String(index + 1)
                Accessible.name: (mapa.inspeccion ? "Captura " : "Punto ") + text
                onClicked: mapa.seleccionar(index)
                Rectangle {
                    visible: mapa.marcas.indexOf(index) !== -1
                    x: 36; y: -14; width: 32; height: 32; radius: 16
                    color: T.rojo
                    Texto { anchors.centerIn: parent; text: "!"; color: "white"; fuerte: true }
                }
            }
        }
        Repeater {
            model: mapa.enVuelo ? mapa.puntos : []
            Rectangle {
                x: modelData[0]*plano.width-11; y: modelData[1]*plano.height-11
                width: 22; height: 22; radius: 11; border.width: 4; border.color: T.azul; color: "white"
            }
        }
        Rectangle {
            visible: mapa.ruta
            x: plano.width*.155-23; y: plano.height*.76-23
            width: 46; height: 46; radius: 23
            color: T.verde; border.color: "white"; border.width: 3
            rotation: -mapa.giro
            Texto { anchors.centerIn: parent; text: "H"; fuerte: true; color: "white" }
        }
        Rectangle {
            visible: mapa.enVuelo
            x: plano.width*mapa.posicionX-34; y: plano.height*.69-34
            width: 68; height: 68; radius: 34
            color: T.tinta; border.color: "white"; border.width: 4
            Texto { anchors.centerIn: parent; text: "➤"; tam: 38; color: "white"; rotation: mapa.retorno && !mapa.cerca ? 174 : 0 }
        }
    }
    Connections {
        target: mapa
        function onRutaChanged() { suelo.requestPaint() }
        function onPuntosChanged() { suelo.requestPaint() }
        function onRetornoChanged() { suelo.requestPaint() }
        function onSinFondoChanged() { suelo.requestPaint() }
        function onEstrechaChanged() { suelo.requestPaint() }
        function onPosicionXChanged() { suelo.requestPaint() }
        function onCercaChanged() { suelo.requestPaint() }
    }
    Panel {
        x: 20; y: 20; width: leyenda.width+34; height: 54
        Texto {
            id: leyenda; anchors.centerIn: parent; tam: 19; fuerte: true
            text: !mapa.ruta ? "Mapa sin ruta" : mapa.retorno ? "H   Origen     /     Regreso estimado" :
                  mapa.inspeccion ? "Ruta y capturas" : "H   Origen     /     Geovalla discontinua"
        }
    }
    Panel {
        anchors.right: parent.right; anchors.rightMargin: 20; y: 20
        width: 64; height: 66
        Texto { anchors.centerIn: parent; text: "▲\nN"; tam: 19; fuerte: true; rotation: mapa.giro }
    }
    Panel {
        x: 20; y: parent.height - 75; width: 174; height: 55
        Texto { anchors.horizontalCenter: parent.horizontalCenter; y: 4; text: "100 m"; tam: 18; fuerte: true }
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 34; height: 5; width: 95*mapa.zoom; color: T.tinta }
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 20; y: parent.height-78
        spacing: 10
        Boton { objectName: "menos"; text: "−"; enabled: mapa.zoom > 0.81; onClicked: mapa.zoom -= 0.2 }
        Boton { objectName: "mas"; text: "+"; enabled: mapa.zoom < 1.39; onClicked: mapa.zoom += 0.2 }
        Boton { objectName: "girar"; text: "Girar"; onClicked: mapa.giro = (mapa.giro + 15) % 360 }
        Boton { objectName: "centrar"; text: "Centrar"; onClicked: { mapa.zoom = 1; mapa.giro = 0 } }
    }
}
