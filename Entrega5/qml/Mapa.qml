import QtQuick
import "Estilo.js" as T

// El lienzo mide 1200 x 600 m. La escala es la misma en los dos ejes.
Panel {
    id: mapa
    clip: true
    property bool enVuelo: false
    property bool inspeccion: false
    property int elegido: -1
    property var puntos: estacion.plan.puntos
    property var camino: puntos
    property var marcas: []
    property real zoom: 1
    property int giro: 0
    property bool sinFondo: false
    property int borde: estacion.plan.borde
    property bool editar: false
    property var v: enVuelo ? estacion.vuelo : ({
            x: 186,
            y: 456,
            rumbo: 0
        })
    property bool retorno: enVuelo && (v.modo === "Retorno" || !v.conectado || estacion.alertas.length > 0)
    property bool seguir: false
    readonly property real escala: Math.min(width / 1200, height / 600) * zoom
    signal seleccionar(int numero)
    signal colocar(real px, real py)
    color: "#dbe6d6"
    Item {
        id: plano
        width: 1200
        height: 600
        x: mapa.width / 2 - 600
        y: mapa.height / 2 - 300
        scale: mapa.escala
        rotation: mapa.giro
        Item {
            id: terreno
            width: 1200
            height: 600
            x: mapa.seguir && mapa.enVuelo ? 600 - mapa.v.x : 0
            y: mapa.seguir && mapa.enVuelo ? 300 - mapa.v.y : 0
            Canvas {
                id: suelo
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    var w = width, h = height;
                    ctx.reset();
                    ctx.fillStyle = T.fondo;
                    ctx.fillRect(0, 0, w, h);
                    if (!mapa.sinFondo) {
                        ctx.fillStyle = "#dbe6d6";
                        ctx.fillRect(0, 0, w, h);
                        ctx.fillStyle = "#ccddc6";
                        ctx.fillRect(0, 0, w * .32, h);
                        ctx.fillRect(w * .56, h * .17, w * .38, h * .74);
                        ctx.fillStyle = "#f3f0e2";
                        ctx.fillRect(w * .11, h * .16, w * .74, h * .67);
                        ctx.fillRect(0, h * .48, w, h * .046);
                        ctx.fillRect(w * .078, 0, w * .025, h);
                        ctx.fillRect(w * .87, 0, w * .024, h);
                        ctx.fillStyle = "#a3c8d8";
                        ctx.fillRect(w * .92, 0, w * .035, h);
                        for (var i = 0; i < 3; i++) {
                            for (var j = 0; j < 2; j++) {
                                var x0 = (.133 + i * .247) * w;
                                var y0 = (.193 + j * .346) * h;
                                ctx.fillStyle = "#d5dcd6";
                                ctx.fillRect(x0, y0, w * .20, h * .26);
                                for (var f = 0; f < 6; f++) {
                                    for (var p = 0; p < 10; p++) {
                                        ctx.fillStyle = (p + f) % 3 ? "#91aab8" : "#849eae";
                                        ctx.fillRect(x0 + .005 * w + p * w * .019, y0 + h * (.013 + f * .041), w * .018, h * .027);
                                    }
                                }
                            }
                        }
                    } else {
                        ctx.strokeStyle = "#bac6cd";
                        ctx.lineWidth = 1;
                        ctx.beginPath();
                        for (var a = 0; a < w; a += 54) {
                            ctx.moveTo(a, 0);
                            ctx.lineTo(a, h);
                        }
                        for (var b = 0; b < h; b += 54) {
                            ctx.moveTo(0, b);
                            ctx.lineTo(w, b);
                        }
                        ctx.stroke();
                    }
                    ctx.lineWidth = 5;
                    ctx.strokeStyle = mapa.enVuelo && (mapa.v.borde < 0 || mapa.v.altura > mapa.v.techo) ? T.rojo : mapa.enVuelo && mapa.v.borde < 15 ? T.ocre : T.verde;
                    ctx.setLineDash([17, 9]);
                    ctx.strokeRect(mapa.borde, mapa.borde, w - 2 * mapa.borde, h - 2 * mapa.borde);
                    ctx.setLineDash([]);
                    var pts = mapa.camino;
                    ctx.beginPath();
                    ctx.moveTo(186, 456);
                    for (var k = 0; k < pts.length; k++)
                        ctx.lineTo(pts[k].x, pts[k].y);
                    ctx.strokeStyle = "white";
                    ctx.lineWidth = 9;
                    ctx.stroke();
                    ctx.strokeStyle = T.azul;
                    ctx.lineWidth = 4;
                    ctx.stroke();
                }
            }
            MouseArea {
                anchors.fill: parent
                enabled: mapa.editar
                cursorShape: Qt.CrossCursor
                onClicked: function (mouse) {
                    mapa.colocar(mouse.x, mouse.y);
                }
            }
            Repeater {
                model: mapa.enVuelo ? [] : mapa.puntos
                delegate: Boton {
                    width: 48
                    height: 48
                    objectName: (mapa.inspeccion ? "foto" : "punto") + index
                    x: modelData.x - 24
                    y: modelData.y - 24
                    scale: Math.min(1.6, 1 / mapa.escala)
                    rotation: -mapa.giro
                    principal: mapa.elegido === index
                    text: String(index + 1)
                    tam: 18
                    onClicked: mapa.seleccionar(index)
                    Rectangle {
                        visible: mapa.marcas.indexOf(index) >= 0
                        x: 32
                        y: -14
                        width: 30
                        height: 30
                        radius: 15
                        color: T.rojo
                        Texto {
                            anchors.centerIn: parent
                            text: "!"
                            color: "white"
                            fuerte: true
                        }
                    }
                }
            }
            Repeater {
                model: mapa.enVuelo ? mapa.puntos : []
                Rectangle {
                    x: modelData.x - 11
                    y: modelData.y - 11
                    width: 22
                    height: 22
                    radius: 11
                    border.width: 4
                    border.color: T.azul
                    color: "white"
                }
            }
            Rectangle {
                visible: mapa.retorno
                x: 186
                y: 453
                height: 6
                color: T.rojo
                width: Math.hypot(mapa.v.x - 186, mapa.v.y - 456)
                transformOrigin: Item.Left
                rotation: Math.atan2(mapa.v.y - 456, mapa.v.x - 186) * 180 / Math.PI
            }
            Rectangle {
                x: 163
                y: 433
                width: 46
                height: 46
                radius: 23
                color: T.verde
                border.color: "white"
                border.width: 3
                rotation: -mapa.giro
                Texto {
                    anchors.centerIn: parent
                    text: "H"
                    fuerte: true
                    color: "white"
                }
            }
            Rectangle {
                visible: mapa.enVuelo && mapa.v.intrusion
                x: mapa.v.x - 77
                y: mapa.v.y - 77
                width: 154
                height: 154
                radius: 77
                color: "#44a30527"
                border.color: T.rojo
                border.width: 5
            }
            Rectangle {
                visible: mapa.enVuelo && mapa.v.activo
                x: mapa.v.x - 31
                y: mapa.v.y - 31
                width: 62
                height: 62
                radius: 31
                color: mapa.v.conectado ? T.tinta : T.rojo
                border.color: "white"
                border.width: 4
                Texto {
                    anchors.centerIn: parent
                    text: "▲"
                    tam: 37
                    color: "white"
                    rotation: mapa.v.rumbo
                }
            }
        }
    }
    readonly property int proximidad: enVuelo ? (v.borde < 0 || v.altura > v.techo ? 2 : v.borde < 15 ? 1 : 0) : 0
    onProximidadChanged: suelo.requestPaint()
    onCaminoChanged: suelo.requestPaint()
    onSinFondoChanged: suelo.requestPaint()
    onBordeChanged: suelo.requestPaint()
    Panel {
        x: 16
        y: 14
        width: 343
        height: 49
        Texto {
            anchors.centerIn: parent
            tam: 18
            fuerte: true
            text: mapa.inspeccion ? "Ruta recorrida   /   Capturas" : mapa.retorno ? "H   Origen   /   Regreso en rojo" : "H   Origen   /   Geovalla discontinua"
        }
    }
    Panel {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 14
        width: 68
        height: 66
        Texto {
            anchors.centerIn: parent
            text: "▲\nN"
            tam: 18
            fuerte: true
            rotation: mapa.giro
        }
    }
    Panel {
        x: 16
        y: parent.height - 72
        width: 172
        height: 53
        readonly property int metros: mapa.escala > 1.45 ? 50 : mapa.escala < .6 ? 200 : 100
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 3
            text: parent.metros + " m"
            tam: 18
            fuerte: true
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 33
            height: 5
            width: parent.metros * mapa.escala
            color: T.tinta
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: parent.height - 74
        spacing: 10
        Boton {
            text: "−"
            enabled: mapa.zoom > .81
            onClicked: mapa.zoom -= .2
        }
        Boton {
            text: "+"
            enabled: mapa.zoom < 1.79
            onClicked: {
                mapa.zoom += .2;
                mapa.seguir = mapa.enVuelo;
            }
        }
        Boton {
            text: "Girar"
            onClicked: {
                mapa.giro = (mapa.giro + 15) % 360;
                mapa.seguir = mapa.enVuelo;
            }
        }
        Boton {
            text: "Centrar"
            onClicked: {
                mapa.zoom = 1;
                mapa.giro = 0;
                mapa.seguir = false;
            }
        }
        Boton {
            text: "Cuadrícula"
            principal: mapa.sinFondo
            onClicked: mapa.sinFondo = !mapa.sinFondo
        }
    }
}
