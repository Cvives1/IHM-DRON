import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

// C-00. El prototipo conserva las pantallas mientras se cambia de sección.
Window {
    id: raiz
    title: "Estación de tierra  /  IHM  /  V3"
    visible: true
    width: Math.min(1920, Screen.width * 0.9)
    height: Math.min(1080, Screen.height * 0.85)
    minimumWidth: 800
    minimumHeight: 450
    color: T.fondo

    property int seccion: 0
    readonly property bool revision: seccion === 3

    function ir(indice) {
        seccion = indice
        lienzo.forceActiveFocus()
    }

    Shortcut { sequence: "F11"; onActivated: raiz.visibility === Window.FullScreen ? raiz.showNormal() : raiz.showFullScreen() }
    Shortcut { sequence: "Ctrl+1"; onActivated: raiz.ir(0) }
    Shortcut { sequence: "Ctrl+2"; onActivated: raiz.ir(1) }
    Shortcut { sequence: "Ctrl+3"; onActivated: raiz.ir(2) }
    Shortcut { sequence: "Ctrl+4"; onActivated: raiz.ir(3) }
    Shortcut { sequence: "Ctrl+E"; onActivated: escenarios.open() }
    Shortcut { sequence: "Ctrl+M"; enabled: raiz.seccion === 1 && vuelo.libre; onActivated: vuelo.manual = !vuelo.manual }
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
            Rectangle { width: parent.width; height: 2; y: 90; color: T.linea }
            Canvas {
                x: 30; y: 20; width: 50; height: 50
                onPaint: {
                    var c = getContext("2d")
                    c.fillStyle = T.azul
                    c.beginPath()
                    c.moveTo(24, 1)
                    c.lineTo(48, 47)
                    c.lineTo(24, 34)
                    c.lineTo(0, 47)
                    c.closePath()
                    c.fill()
                    c.fillStyle = "white"
                    c.fillRect(22, 18, 4, 17)
                }
            }
            Texto { x: 94; y: 13; text: "NADIR"; tam: 28; fuerte: true; font.letterSpacing: 3 }
            Texto { x: 94; y: 49; text: "ESTACIÓN DE TIERRA"; tam: 15; fuerte: true; color: T.gris }
            Row {
                x: 298; height: 90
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
                            text: pestana.text; tam: 23; fuerte: pestana.actual
                            color: pestana.actual ? T.azul : T.tinta
                            horizontalAlignment: Text.AlignHCenter
                        }
                        background: Rectangle {
                            color: pestana.actual || pestana.hovered ? T.suave : "white"
                            border.width: pestana.visualFocus ? 3 : 0
                            border.color: T.azul
                            Rectangle { visible: pestana.actual; width: parent.width; y: 84; height: 6; color: T.azul }
                        }
                        onClicked: raiz.ir(index)
                    }
                }
            }
            Texto {
                x: 1080; y: 16; tam: 17; color: T.gris
                text: "PROTOTIPO V3"
            }
            Texto {
                x: 1080; y: 40; tam: 22; fuerte: true
                text: raiz.revision ? "Inspector" : "Piloto"
            }
            Texto {
                x: 1273; height: 90; tam: 20; fuerte: true
                color: vuelo.sinEnlace ? T.rojo : T.verde
                text: vuelo.sinEnlace ? "×  Sin enlace" : "●  Conectado"
            }
            Boton {
                objectName: "alarmaGlobal"; x: 1463; y: 18; width: 188; height: 54
                visible: vuelo.alerta
                text: vuelo.reconocida ? "Reconocida" : "Ver aviso"
                peligro: true; principal: true
                onClicked: raiz.ir(1)
            }
            Boton {
                objectName: "escenarios"; x: 1674; y: 18; width: 220; height: 54
                text: "Escenarios  ▾"
                onClicked: escenarios.open()
            }
        }
        Item {
            y: 92
            width: parent.width
            height: 988
            Planificacion {
                id: plan
                anchors.fill: parent; visible: raiz.seccion === 0
                onDespegar: { vuelo.preparar(); raiz.ir(1) }
                sinEnlace: vuelo.sinEnlace
                marcas: revision.marcasPlan
                onRecuperar: raiz.ir(1)
            }
            Vuelo {
                id: vuelo
                anchors.fill: parent; visible: raiz.seccion === 1
                onVerHistorico: raiz.ir(2)
                onPlanificar: raiz.ir(0)
                onElegirCaso: escenarios.open()
            }
            Historico { anchors.fill: parent; visible: raiz.seccion === 2 }
            Revision { id: revision; anchors.fill: parent; visible: raiz.seccion === 3 }
        }
        Popup {
            id: escenarios
            parent: lienzo
            transformOrigin: Popup.TopLeft
            scale: lienzo.scale
            x: 1172; y: 98; width: 720; height: contenido.height + 54
            padding: 26
            modal: true
            focus: true
            background: Panel { border.color: T.azul }
            contentItem: Item {
                Column {
                    id: contenido; spacing: 14
                    Texto { text: "Escenarios de prueba"; tam: 30; fuerte: true }
                    Texto { text: "Datos de ejemplo. No se envían órdenes al dron."; color: T.gris }
                    Repeater {
                        model: ["Vuelo normal", "Autonomía justa y viento", "Enlace perdido en retorno",
                                "Entrada en geovalla", "Pérdida de GPS", "Viento excesivo",
                                "Advertencias preventivas", "Checklist con fallo de GPS"]
                        Boton {
                            objectName: "caso" + index
                            width: 664; text: modelData
                            onClicked: {
                                escenarios.close()
                                if (index === 7) {
                                    vuelo.preparar()
                                    vuelo.listo = false
                                    plan.probarFallo()
                                    raiz.ir(0)
                                    return
                                }
                                vuelo.mostrarCaso(index)
                                raiz.ir(1)
                            }
                        }
                    }
                    Boton { width: 664; principal: true; text: "Cerrar"; onClicked: escenarios.close() }
                }
            }
        }
    }
}
