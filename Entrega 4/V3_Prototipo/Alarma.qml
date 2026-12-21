import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

// C-04 y C-05 ocupan la misma franja. Cancelar mantiene la alarma.
Panel {
    id: aviso
    property int caso: 0
    property bool reconocida: false
    property string pendiente: ""
    property string maniobra: ""
    readonly property bool perdida: caso === 2
    readonly property bool gps: caso === 4
    readonly property bool elegible: !perdida && !pendiente && !maniobra
    signal reconocer()
    signal elegir(string orden)
    signal cancelar()
    signal confirmar()
    signal recuperar()
    signal terminar()
    signal perder()

    color: T.rosa
    border.color: T.rojo
    border.width: 3
    Texto {
        x: 24; y: 15; width: 790; tam: 21; fuerte: true; color: T.rojo
        text: aviso.pendiente ? "▲   CONFIRMACIÓN DE MANIOBRA" :
              "▲   CRÍTICA   /   " + (aviso.reconocida ? "RECONOCIDA" : "ACTIVA") + "    10:34:12"
    }
    Texto {
        x: 24; y: 44; width: 784; height: 76; tam: 25; fuerte: true; color: T.rojo
        text: aviso.pendiente ? "¿Confirmar «" + aviso.pendiente + "»?" :
              ["", "Autonomía justa para volver al origen. Viento fuerte en contra.",
               "Enlace perdido hace 8 s. Protocolo de respaldo (failsafe) activo.",
               "Entrada en zona prohibida. El dron ha cruzado la geovalla.",
               "Señal GPS insuficiente. El retorno automático no es fiable.",
               "Viento excesivo. El vuelo automático está en riesgo."][aviso.caso] || ""
    }
    Row {
        x: 824; y: 43; spacing: 16
        visible: aviso.elegible
        Repeater {
            model: aviso.gps ? ["Aterrizaje inmediato", "Modo manual"] :
                               ["Retorno al origen", "Mantener posición", "Aterrizaje inmediato"]
            Boton {
                objectName: "maniobra" + index
                text: modelData; width: 254; height: 70; tam: 20
                principal: index === 0
                onClicked: aviso.elegir(text)
            }
        }
    }
    Texto {
        x: 824; y: 10; visible: aviso.elegible
        text: "Recomendada"; color: T.rojo; tam: 19; fuerte: true
    }
    Boton {
        objectName: "reconocer"; x: 1640; width: 220; y: 43; height: 70
        visible: aviso.elegible || aviso.perdida

        text: aviso.reconocida ? "Reconocida" : "Reconocer y silenciar"
        enabled: !aviso.reconocida; peligro: true
        onClicked: aviso.reconocer()
    }
    Row {
        x: 1040; y: 29; spacing: 64; visible: aviso.pendiente !== ""
        Boton { objectName: "cancelarOrden"; width: 300; height: 76; text: "Cancelar"; onClicked: aviso.cancelar() }
        Boton { objectName: "confirmarOrden"; width: 440; height: 76; principal: true; peligro: true; text: "Confirmar  ·  " + aviso.pendiente; onClicked: aviso.confirmar() }
    }
    Shortcut { sequence: "Esc"; enabled: aviso.visible && aviso.pendiente !== ""; onActivated: aviso.cancelar() }
    Row {
        x: 880; y: 30; spacing: 30
        visible: aviso.maniobra !== "" && !aviso.perdida
        Boton { objectName: "perder"; visible: aviso.maniobra === "Retorno al origen"; width: 435; height: 72; text: "Probar pérdida de enlace"; onClicked: aviso.perder() }
        Boton {
            objectName: "finCaso"; width: 456; height: 72
            text: aviso.maniobra === "Retorno al origen" || aviso.maniobra === "Aterrizaje inmediato" ?
                  "Ver aterrizaje de ejemplo" : "Ver final de la escena"
            onClicked: aviso.terminar()
        }
    }
    Boton {
        id: radio
        objectName: "radio"; x: 984; y: 32; width: 488; height: 72
        property bool disponible: false
        visible: aviso.perdida
        onVisibleChanged: disponible = false
        text: disponible ? "Reconectar" : "Simular señal disponible"
        onClicked: {
            if (disponible) aviso.recuperar()
            else disponible = true
        }
    }
    Boton {
        objectName: "extra"; visible: aviso.caso === 1 && aviso.elegible; x: 495; y: 5; height: 38
        tam: 17; text: "+1 aviso activo"; onClicked: extra.open()
    }
    Popup {
        id: extra
        transformOrigin: Popup.TopLeft
        scale: Math.min(aviso.Window.width / 1920, aviso.Window.height / 1080)
        x: 36; y: 140; width: 690; height: 150; padding: 18
        background: Panel { color: T.crema; border.color: T.ocre }
        contentItem: Column {
            spacing: 7
            Texto { text: "!   Advertencia    /    Viento en contra"; color: T.ocre; fuerte: true }
            Texto { text: "38 km/h. El consumo ha subido."; color: T.ocre }
            Boton { text: "Cerrar"; height: 44; onClicked: extra.close() }
        }
    }
}
