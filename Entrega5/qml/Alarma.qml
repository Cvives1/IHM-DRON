import QtQuick
import "Estilo.js" as T

Item {
    id: banda
    readonly property var v: estacion.vuelo
    readonly property var avisos: estacion.alertas
    readonly property var principal: avisos[0] || ({
            codigo: "",
            prioridad: "",
            causa: "",
            accion: ""
        })
    readonly property bool critica: principal.prioridad === "Crítica"
    readonly property bool gps: principal.codigo === "ALM-04"
    readonly property bool deficit: principal.codigo === "ALM-01" && v.margen < 0
    readonly property bool elegir: estacion.pendiente !== ""
    readonly property bool reconocida: avisos.every(function (a) {
        return a.reconocida;
    })
    readonly property bool grande: critica || elegir
    property bool desplegar: false
    onAvisosChanged: desplegar = false
    onVisibleChanged: desplegar = false
    Panel {
        width: parent.width
        height: banda.grande ? 124 : 57
        color: banda.critica ? T.rosa : banda.elegir ? T.suave : T.crema
        border.color: banda.critica ? T.rojo : banda.elegir ? T.azul : T.ocre
        SequentialAnimation on border.width {
            running: banda.critica && !banda.reconocida
            loops: Animation.Infinite
            NumberAnimation {
                from: 2
                to: 5
                duration: 600
            }
            NumberAnimation {
                from: 5
                to: 2
                duration: 600
            }
        }
        Texto {
            x: 20
            width: 1390
            height: 56
            tam: 24
            fuerte: true
            color: parent.border.color
            wrapMode: Text.NoWrap
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 18
            text: !banda.avisos.length ? "Confirma la maniobra antes de enviarla al simulador" : (banda.critica ? "▲  CRÍTICA" : "!  ADVERTENCIA") + "    /    " + banda.principal.causa + "    ·    " + banda.principal.accion
        }
        Boton {
            x: 1416
            y: 6
            width: 160
            height: 45
            tam: 18
            visible: banda.avisos.length > 1
            text: banda.desplegar ? "Ocultar" : "+" + (banda.avisos.length - 1) + " avisos"
            onClicked: banda.desplegar = !banda.desplegar
        }
        Boton {
            objectName: "silenciar"
            x: 1587
            y: 6
            width: 280
            height: 45
            tam: 18
            visible: banda.avisos.length > 0
            text: banda.reconocida ? "Avisos reconocidos" : "Reconocer y silenciar"
            peligro: banda.critica
            enabled: !banda.reconocida
            onClicked: estacion.reconocer("")
        }
        Row {
            x: 18
            y: 60
            spacing: 18
            visible: banda.critica && !banda.elegir && banda.v.conectado && banda.v.modo !== "Aterrizando"
            Boton {
                objectName: "volverBase"
                text: "Retorno al origen"
                principal: !banda.deficit
                width: 330
                height: 54
                visible: !banda.gps
                enabled: banda.v.modo !== "Retorno"
                onClicked: estacion.elegir("Retorno")
            }
            Boton {
                objectName: "mantener"
                text: "Mantener posición"
                width: 330
                height: 54
                visible: !banda.gps
                onClicked: estacion.elegir("En pausa")
            }
            Boton {
                objectName: "aterrizarYa"
                text: "Aterrizaje inmediato"
                peligro: true
                principal: banda.gps || banda.deficit
                width: 330
                height: 54
                onClicked: estacion.elegir("Aterrizando")
            }
            Boton {
                text: "Modo manual"
                width: 330
                height: 54
                visible: banda.gps
                onClicked: estacion.elegir("Manual")
            }
            Texto {
                height: 54
                text: "Estado actual   /   " + banda.v.modo
                fuerte: true
            }
        }
        Row {
            x: 18
            y: 60
            spacing: 22
            visible: banda.elegir
            Boton {
                objectName: "confirmar"
                principal: true
                peligro: true
                width: 588
                height: 54
                text: estacion.pendiente ? "Confirmar  ·  " + ({
                        "Retorno": "Retorno al origen",
                        "En pausa": "Mantener posición",
                        "Manual": "Modo manual",
                        "Aterrizando": "Aterrizaje inmediato"
                    })[estacion.pendiente] : ""
                onClicked: estacion.confirmar()
            }
            Boton {
                objectName: "cancelar"
                text: "Cancelar"
                width: 230
                height: 54
                onClicked: estacion.cancelar()
            }
        }
        Texto {
            x: 20
            y: 60
            height: 54
            fuerte: true
            visible: banda.critica && !banda.elegir && (!banda.v.conectado || banda.v.modo === "Aterrizando")
            text: banda.v.conectado ? "Aterrizaje en curso" : (banda.v.sat < 6 || banda.v.modo === "Aterrizando" ? "Aterrizaje" : "Retorno") + " de respaldo   /   " + banda.v.sinDatos + " s sin datos   /   " + (banda.v.disponible ? "Señal disponible. Pulsa Reconectar." : "Esperando señal")
        }
    }
    Panel {
        x: 924
        y: 128
        width: 954
        height: otros.height + 24
        visible: banda.desplegar
        Column {
            id: otros
            x: 12
            y: 12
            spacing: 12
            Repeater {
                model: banda.avisos.slice(1)
                Texto {
                    width: 920
                    text: modelData.prioridad + "  ·  " + modelData.causa + "   /   " + modelData.accion
                    color: modelData.prioridad === "Crítica" ? T.rojo : T.ocre
                    fuerte: true
                    tam: 20
                }
            }
        }
    }
}
