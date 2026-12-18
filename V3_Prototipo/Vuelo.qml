import QtQuick
import "Estilo.js" as T

// C-03. Las escenas son fotografías de estados de la interfaz.
// No hay temporizadores, cálculo de autonomía ni envío de órdenes.
Item {
    id: vuelo
    signal verHistorico()
    signal planificar()
    signal elegirCaso()
    property bool iniciado: false
    property bool listo: false
    property bool pausa: false
    property bool manual: false
    property bool reconocida: false
    property string maniobra: ""
    property string pendiente: ""
    property string mensaje: ""
    property int caso: 0
    property bool llegada: false
    readonly property bool sinEnlace: caso === 2
    readonly property bool alerta: caso > 0 && caso < 6
    readonly property bool libre: iniciado && !alerta && !llegada && !maniobra
    readonly property bool regreso: maniobra === "Retorno al origen"
    readonly property bool pocaBateria: caso === 1 || sinEnlace || regreso
    readonly property string modo: llegada ? "En tierra" : sinEnlace ? "Respaldo" : maniobra ? maniobra :
                                   !iniciado ? (listo ? "Preparado" : "Vista previa") : pausa ? "En pausa" : manual ? "Manual" : "Automático"
    function preparar() {
        mostrarCaso(0)
        listo = true
        iniciado = false
    }
    function mostrarCaso(numero) {
        listo = false
        caso = numero
        pendiente = ""
        mensaje = ""
        llegada = false
        iniciado = true
        pausa = false
        manual = false
        reconocida = false
        maniobra = numero === 2 ? "Retorno al origen" : ""
    }
    function recuperar() {
        caso = 0
        mensaje = "Enlace recuperado. Retorno en curso."
    }
    function confirmar() {
        maniobra = pendiente
        pendiente = ""
        reconocida = true
        mensaje = "Maniobra confirmada"
    }
    function terminar() {
        caso = 0
        llegada = true
        maniobra = ""
        mensaje = "Aterrizaje completado. Misión finalizada."
    }
    Rectangle {
        width: 1920; height: 112; color: "white"
        Row {
            x: 20; y: 4
            Repeater {
                model: [
                    ["Modo de vuelo", vuelo.modo, vuelo.llegada ? "Fin de misión" : "Planta Solar Sur"],
                    ["Batería", vuelo.pocaBateria ? "18 %" : "76 %", vuelo.pocaBateria ? "14,1 V   /   5 min 20 s" : "15,8 V   /   21 min"],
                    ["Margen de vuelta", vuelo.pocaBateria ? "+ 20 s" : "+ 16 min", "Regreso en 5 min"],
                    ["Altitud", vuelo.llegada || !vuelo.iniciado ? "0 m" : "35 m", "Límite 120 m"],
                    ["Velocidad", vuelo.llegada || !vuelo.iniciado || vuelo.pausa || vuelo.maniobra === "Mantener posición" ? "0 m/s" : "6 m/s",
                     vuelo.regreso ? "Rumbo 264°" : "Rumbo 090°"],
                    ["Enlace", vuelo.sinEnlace ? "0 %" : "98 %", vuelo.sinEnlace ? "Sin datos" : "Radio"],
                    ["Señal GPS", vuelo.caso === 4 ? "4 sat." : "14 sat.", vuelo.caso === 4 ? "Sin fijación" : "Posición 3D"]
                ]
                Item {
                    width: [370,265,280,236,255,225,249][index]; height: 116
                    readonly property bool critico: (vuelo.pocaBateria && (index === 1 || index === 2)) ||
                                                    (index === 5 && vuelo.sinEnlace) || (index === 6 && vuelo.caso === 4)
                    Rectangle { visible: index !== 0; width: 2; height: 96; y: 5; color: T.linea }
                    Texto { x: 20; y: 0; tam: 20; color: T.gris; text: modelData[0] }
                    Texto {
                        x: 20; y: 22; height: 52; width: parent.width-34
                        text: vuelo.sinEnlace && index !== 0 && index !== 5 ? "—" : modelData[1]
                        color: parent.critico ? T.rojo : index === 0 ? T.azul : T.tinta
                        tam: 39; fuerte: true
                        wrapMode: Text.NoWrap; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 21
                    }
                    Texto { x: 20; y: 77; tam: 18; color: T.gris; text: vuelo.sinEnlace && index !== 0 ? "Sin datos" : modelData[2] }
                }
            }
        }
    }
    Item {
        visible: !vuelo.alerta
        x: 20; y: 123; width: 1880; height: 76
        Row {
            y: 5; spacing: 16
            visible: !vuelo.llegada && !vuelo.maniobra
            Boton {
                objectName: "inicio"; width: 230; height: 64
                text: !vuelo.iniciado ? (vuelo.listo ? "Iniciar misión" : "Ir a planificación") : vuelo.pausa ? "Reanudar" : "Pausar misión"
                principal: !vuelo.iniciado
                onClicked: {
                    if (!vuelo.iniciado && !vuelo.listo) { vuelo.planificar(); return }
                    if (vuelo.iniciado) vuelo.pausa = !vuelo.pausa
                    else vuelo.iniciado = true
                    vuelo.mensaje = ""
                }
            }
            Boton {
                objectName: "modoAuto"; text: "Automático"; width: 218; height: 64
                enabled: vuelo.iniciado && !vuelo.pausa
                principal: !vuelo.manual; onClicked: { vuelo.manual = false; vuelo.mensaje = "" }
            }
            Boton {
                objectName: "modoManual"; text: "Manual"; width: 182; height: 64
                enabled: vuelo.iniciado && !vuelo.pausa
                principal: vuelo.manual; onClicked: vuelo.manual = true
            }
            Boton {
                objectName: "capturar"; text: "Tomar foto"; width: 200; height: 64
                visible: vuelo.manual && vuelo.iniciado
                enabled: !vuelo.pausa
                onClicked: vuelo.mensaje = "Captura de ejemplo realizada."
            }
        }
        Texto {
            x: vuelo.llegada || vuelo.maniobra ? 14 : 905
            width: vuelo.maniobra ? 1050 : 650; height: 76; color: T.verde; fuerte: true
            text: vuelo.mensaje
        }
        Boton {
            objectName: "probar"; x: 1560; width: 320; y: 5; height: 64
            visible: !vuelo.llegada && !vuelo.maniobra
            text: "Probar una alarma"; onClicked: vuelo.elegirCaso()
        }
        Boton {
            objectName: "finalizar"; x: 1450; y: 5; width: 430; height: 64
            visible: vuelo.llegada || vuelo.maniobra !== ""
            text: vuelo.llegada ? "Ver histórico" : "Ver final de la escena"
            onClicked: vuelo.llegada ? vuelo.verHistorico() : vuelo.terminar()
        }
        Boton {
            objectName: "reiniciar"; x: 1100; y: 5; width: 320; height: 64
            visible: vuelo.llegada; text: "Nueva demostración"
            onClicked: { vuelo.mostrarCaso(0); vuelo.iniciado = false; vuelo.planificar() }
        }
    }
    Mapa {
        id: mapa
        objectName: "mapaVuelo"
        x: 12; y: vuelo.alerta ? 252 : 208
        width: 1896; height: 976 - y
        enVuelo: vuelo.iniciado && !vuelo.llegada
        retorno: vuelo.regreso || vuelo.caso === 1 || vuelo.caso === 3 || vuelo.caso === 5
        cerca: vuelo.caso === 3
        fuera: vuelo.caso === 3
        Panel {
            x: 465; y: 20; width: 932; height: 54
            Texto {
                anchors.centerIn: parent; tam: 20; fuerte: true
                text: vuelo.sinEnlace ? "Última posición conocida     /     Telemetría sin actualizar" :
                      vuelo.llegada || !vuelo.iniciado ? "Base de la misión     /     Planta Solar Sur" :
                      "39,4801° N    0,3398° O      /      Origen  900 m      /      " +
                      (vuelo.caso === 3 ? "Fuera de geovalla" : "Geovalla  46 m")
            }
        }
        Avisos { visible: vuelo.caso === 6; x: 284; y: 110; onCerrar: vuelo.caso = 0 }
    }
    Alarma {
        x: 20; y: 116; width: 1880; height: 132
        visible: vuelo.alerta
        caso: vuelo.caso
        reconocida: vuelo.reconocida
        pendiente: vuelo.pendiente
        maniobra: vuelo.maniobra
        onReconocer: vuelo.reconocida = true
        onElegir: function(orden) { vuelo.pendiente = orden }
        onCancelar: vuelo.pendiente = ""
        onConfirmar: vuelo.confirmar()
        onRecuperar: vuelo.recuperar()
        onTerminar: vuelo.terminar()
        onPerder: vuelo.mostrarCaso(2)
    }
}
