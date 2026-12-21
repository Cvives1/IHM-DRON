import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

// C-00. El menú de pruebas se superpone sin detener el simulador.
Window {
    id: raiz
    title: "Estación de tierra  /  Nadir  /  Simulación"
    visible: true
    width: Math.min(1920, Screen.width * 0.9)
    height: Math.min(1080, Screen.height * 0.85)
    minimumWidth: 800
    minimumHeight: 450
    color: T.fondo

    readonly property var v: estacion.vuelo
    readonly property var avisos: estacion.alertas
    Shortcut {
        sequence: "Escape"
        onActivated: {
            escenarios.visible = false;
            estacion.cancelar();
        }
    }
    Connections {
        target: estacion
        function onEmergencia() {
            raiz.ir(1);
        }
        function onMensaje(texto) {
            aviso.text = texto;
            limpiar.restart();
        }
    }
    Timer {
        id: limpiar
        interval: 1700
        onTriggered: aviso.text = ""
    }
    property int seccion: 0
    readonly property bool revision: seccion === 3

    function ir(indice) {
        estacion.cancelar();
        escenarios.visible = false;
        aviso.text = "";
        seccion = indice;
        lienzo.forceActiveFocus();
    }

    Shortcut {
        sequence: "F11"
        onActivated: raiz.visibility === Window.FullScreen ? raiz.showNormal() : raiz.showFullScreen()
    }
    Shortcut {
        sequence: "Ctrl+1"
        onActivated: raiz.ir(0)
    }
    Shortcut {
        sequence: "Ctrl+2"
        onActivated: raiz.ir(1)
    }
    Shortcut {
        sequence: "Ctrl+3"
        onActivated: raiz.ir(2)
    }
    Shortcut {
        sequence: "Ctrl+4"
        onActivated: raiz.ir(3)
    }
    Shortcut {
        sequence: "Ctrl+E"
        onActivated: escenarios.visible = !escenarios.visible
    }
    Shortcut {
        sequence: "Ctrl+M"
        enabled: raiz.seccion === 1 && vuelo.libre && !escenarios.visible
        onActivated: estacion.ordenar(vuelo.manual ? "Automático" : "Manual")
    }
    component TeclaVuelo : Shortcut {
        property string orden
        enabled: raiz.seccion === 1 && !escenarios.visible
        autoRepeat: false
        onActivated: estacion.ordenar(orden)
    }

    TeclaVuelo { sequence: "W"; orden: "N" }
    TeclaVuelo { sequence: "S"; orden: "S" }
    TeclaVuelo { sequence: "A"; orden: "O" }
    TeclaVuelo { sequence: "D"; orden: "E" }
    TeclaVuelo { sequence: "Q"; orden: "-" }
    TeclaVuelo { sequence: "E"; orden: "+" }
    TeclaVuelo { sequence: "F"; orden: "Foto" }
    TeclaVuelo {
        sequence: "P"
        orden: vuelo.v.modo === "En pausa" ? "Automático" : "En pausa"
    }
    Item {
        id: lienzo
        objectName: "lienzo"
        width: 1920
        height: 1080
        anchors.centerIn: parent
        scale: Math.min(raiz.width / width, raiz.height / height)
        clip: true
        Rectangle {
            width: parent.width
            height: 92
            color: "white"
            Rectangle {
                width: parent.width
                height: 2
                y: 90
                color: T.linea
            }
            Canvas {
                x: 30
                y: 20
                width: 50
                height: 50
                onPaint: {
                    var c = getContext("2d");
                    c.fillStyle = T.azul;
                    c.beginPath();
                    c.moveTo(24, 1);
                    c.lineTo(48, 47);
                    c.lineTo(24, 34);
                    c.lineTo(0, 47);
                    c.closePath();
                    c.fill();
                    c.fillStyle = "white";
                    c.fillRect(22, 18, 4, 17);
                }
            }
            Texto {
                x: 94
                y: 13
                text: "NADIR"
                tam: 28
                fuerte: true
                font.letterSpacing: 3
            }
            Texto {
                x: 94
                y: 49
                text: "ESTACIÓN DE TIERRA"
                tam: 15
                fuerte: true
                color: T.gris
            }
            Row {
                x: 298
                height: 90
                Repeater {
                    model: ["Planificación", "Vuelo", "Histórico", "Revisión"]
                    delegate: Button {
                        id: pestana
                        objectName: "nav" + index
                        width: index === 0 ? 226 : 173
                        height: 90
                        readonly property bool actual: raiz.seccion === index
                        text: modelData
                        contentItem: Texto {
                            text: pestana.text
                            tam: 23
                            fuerte: pestana.actual
                            color: pestana.actual ? T.azul : T.tinta
                            horizontalAlignment: Text.AlignHCenter
                        }
                        background: Rectangle {
                            color: pestana.actual || pestana.hovered ? T.suave : "white"
                            border.width: pestana.visualFocus ? 3 : 0
                            border.color: T.azul
                            Rectangle {
                                visible: pestana.actual
                                width: parent.width
                                y: 84
                                height: 6
                                color: T.azul
                            }
                        }
                        onClicked: raiz.ir(index)
                    }
                }
            }
            Texto {
                x: 1080
                y: 16
                tam: 16
                color: T.gris
                text: "SIMULACIÓN  ×" + simulador.ritmo
            }
            Texto {
                x: 1080
                y: 40
                fuerte: true
                text: raiz.revision ? "Inspector" : "Piloto"
            }
            Texto {
                x: 1265
                height: 90
                tam: 20
                fuerte: true
                color: raiz.v.conectado ? T.verde : T.rojo
                text: raiz.v.conectado ? "●  Conectado" : "×  Sin enlace"
            }
            Boton {
                objectName: "global"
                x: 1450
                y: 18
                width: 194
                height: 54
                visible: !raiz.v.conectado || raiz.avisos.length > 0 || (raiz.v.activo && raiz.seccion !== 1)
                text: !raiz.v.conectado && raiz.v.disponible ? "Reconectar" : raiz.avisos.length ? raiz.avisos.length + (raiz.avisos.length === 1 ? " aviso" : " avisos") : "Ver vuelo"
                peligro: !raiz.v.conectado || (raiz.avisos.length > 0 && raiz.avisos[0].prioridad === "Crítica")
                principal: true
                acento: peligro ? T.rojo : raiz.avisos.length ? T.ocre : T.azul
                onClicked: {
                    if (!raiz.v.conectado && raiz.v.disponible)
                        estacion.reconectar();
                    else
                        raiz.ir(1);
                }
            }
            Boton {
                objectName: "escenarios"
                x: 1662
                y: 18
                width: 230
                height: 54
                text: "Simulador  ▾"
                onClicked: escenarios.visible = true
            }
        }
        Item {
            y: 92
            width: 1920
            height: 988
            Planificacion {
                anchors.fill: parent
                visible: raiz.seccion === 0
                onDespegar: raiz.ir(1)
            }
            Vuelo {
                id: vuelo
                anchors.fill: parent
                visible: raiz.seccion === 1
                onPlanificar: raiz.ir(0)
                onRevisar: raiz.ir(3)
            }
            Historico {
                anchors.fill: parent
                visible: raiz.seccion === 2
            }
            Revision {
                anchors.fill: parent
                visible: raiz.seccion === 3
            }
        }
        Panel {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 988
            height: 70
            width: estacion.error ? 1310 : aviso.implicitWidth + 52
            visible: aviso.text.length > 0 || estacion.error !== ""
            color: estacion.error ? T.rojo : T.azul
            Texto {
                id: aviso
                anchors.centerIn: parent
                color: "white"
                fuerte: true
                visible: !estacion.error
            }
            Texto {
                anchors.centerIn: parent
                color: "white"
                fuerte: true
                text: estacion.error
            }
        }
        Rectangle {
            id: escenarios
            anchors.fill: parent
            color: "#66102537"
            visible: false
            MouseArea {
                anchors.fill: parent
                onClicked: escenarios.visible = false
            }
            Panel {
                width: 755
                height: 894
                x: 1135
                y: 96
                MouseArea {
                    anchors.fill: parent
                }
                Column {
                    x: 30
                    y: 24
                    spacing: 12
                    Texto {
                        tam: 32
                        fuerte: true
                        text: "Simulador de vuelo"
                    }
                    Texto {
                        width: 690
                        text: "Pulsa un fallo para activarlo o retirarlo. Puedes combinar varios durante el vuelo."
                        color: T.gris
                    }
                    Repeater {
                        model: [["bateria", "Batería crítica"], ["radio", "Pérdida de enlace"], ["gps", "Pérdida de GPS"], ["zona", "Entrada en zona prohibida"], ["viento", "Viento excesivo · 48 km/h"], ["brisa", "Viento sostenido · 37 km/h"], ["debil", "Señal débil · 32 %"], ["margen", "Margen bajo de regreso"]]
                        Boton {
                            objectName: "fallo_" + modelData[0]
                            width: 695
                            height: 54
                            principal: simulador.fallos.indexOf(modelData[0]) >= 0
                            peligro: principal
                            text: (principal ? "Retirar  ·  " : "") + modelData[1]
                            onClicked: {
                                escenarios.visible = false;
                                simulador.alternar(modelData[0]);
                            }
                        }
                    }
                    Row {
                        spacing: 14
                        Texto {
                            text: "Ritmo del vuelo"
                            width: 270
                            height: 54
                            fuerte: true
                        }
                        Repeater {
                            model: [1, 4, 12]
                            Boton {
                                objectName: "ritmo" + modelData
                                width: 125
                                height: 54
                                text: "×" + modelData
                                principal: simulador.ritmo === modelData
                                onClicked: simulador.velocidad(modelData)
                            }
                        }
                    }
                    Row {
                        spacing: 14
                        Boton {
                            objectName: "limpiar"
                            text: "Retirar todos los fallos"
                            width: 440
                            onClicked: {
                                simulador.limpiar();
                                escenarios.visible = false;
                            }
                        }
                        Boton {
                            objectName: "cerrar"
                            text: "Cerrar"
                            width: 240
                            principal: true
                            onClicked: escenarios.visible = false
                        }
                    }
                    Texto {
                        width: 690
                        tam: 18
                        color: T.gris
                        text: "Tras retirar la pérdida de enlace, pulsa Reconectar. Los avisos temporizados usan segundos reales."
                    }
                }
            }
        }
    }
}
