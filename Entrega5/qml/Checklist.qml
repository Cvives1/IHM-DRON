import QtQuick
import "Estilo.js" as T

Item {
    id: lista
    property bool viento: false
    property bool permisos: false
    readonly property var v: estacion.vuelo
    readonly property var ok: [v.bateriaOk && v.conectado, v.gpsOk && v.conectado, v.radioOk, v.rutaOk && v.conectado]
    readonly property int total: ok.filter(function (a) {
        return a;
    }).length + Number(viento && v.vientoOk) + Number(permisos)
    signal volver
    signal aceptar
    function reiniciar() {
        viento = false;
        permisos = false;
    }
    onVChanged: if (!v.vientoOk)
        viento = false

    Texto {
        x: 170
        y: 50
        text: "Checklist previo al despegue"
        tam: 40
        fuerte: true
    }
    Texto {
        x: 172
        y: 113
        text: estacion.plan.nombre + "    /    Comprobación de la misión"
        tam: 24
        color: T.gris
    }
    Panel {
        x: 170
        y: 194
        width: 920
        height: 546
        Texto {
            x: 36
            y: 26
            text: "Comprobaciones automáticas"
            fuerte: true
            tam: 29
        }
        Column {
            x: 36
            y: 100
            spacing: 16
            Repeater {
                model: ["Batería", "Señal GPS", "Enlace", "Geovalla"]
                Panel {
                    width: 848
                    height: 90
                    readonly property bool bien: lista.ok[index]
                    color: bien ? T.menta : T.rosa
                    border.color: bien ? T.verde : T.rojo
                    Texto {
                        x: 24
                        height: 90
                        tam: 26
                        text: modelData
                        fuerte: true
                    }
                    Texto {
                        x: 245
                        height: 90
                        tam: 22
                        text: !lista.v.conectado ? "Sin datos" : [Math.round(lista.v.bateria) + " %   /   mín. 25 %", lista.v.sat + " sat.   /   mín. 6", lista.v.enlace + " %   /   mín. 40 %", lista.v.rutaOk ? "Dentro del límite" : "Fuera del límite"][index]
                    }
                    Texto {
                        x: 624
                        height: 90
                        fuerte: true
                        text: parent.bien ? "✓  Correcto" : "×  Fallo"
                        color: parent.bien ? T.verde : T.rojo
                    }
                }
            }
        }
    }
    Panel {
        x: 1114
        y: 194
        width: 636
        height: 546
        Texto {
            x: 32
            y: 26
            tam: 29
            fuerte: true
            text: "Confirmación del piloto"
        }
        Boton {
            objectName: "viento"
            x: 32
            y: 100
            width: 572
            height: 90
            text: (lista.viento ? "✓  Viento comprobado" : "Comprobar viento") + "   ·   " + lista.v.viento + " km/h"
            enabled: lista.v.vientoOk && lista.v.conectado
            principal: lista.viento
            acento: T.verde
            onClicked: lista.viento = !lista.viento
        }
        Boton {
            objectName: "permisos"
            x: 32
            y: 206
            width: 572
            height: 90
            text: lista.permisos ? "✓  Permisos confirmados" : "Confirmar permisos"
            principal: lista.permisos
            acento: T.verde
            onClicked: lista.permisos = !lista.permisos
        }
        Texto {
            x: 32
            y: 342
            tam: 33
            fuerte: true
            text: lista.total + " de 6 comprobaciones"
            color: lista.total === 6 ? T.verde : T.tinta
        }
        Texto {
            x: 32
            y: 408
            width: 560
            tam: 23
            text: !lista.v.conectado ? "Retira el fallo y pulsa Reconectar." : !lista.v.vientoOk ? "Viento de 35 km/h o más. Salida bloqueada." : !lista.v.check ? "Corrige los fallos marcados en rojo antes de despegar." : lista.total === 6 ? "Todo listo. Al confirmar se inicia el vuelo automático." : "Confirma los dos puntos manuales para habilitar el despegue."
        }
    }
    Boton {
        objectName: "volver"
        x: 170
        y: 792
        width: 400
        height: 72
        text: "Volver a planificación"
        onClicked: lista.volver()
    }
    Boton {
        objectName: "despegar"
        x: 1114
        y: 792
        width: 636
        height: 72
        principal: true
        text: "Confirmar despegue"
        enabled: lista.total === 6 && lista.v.check
        onClicked: if (estacion.iniciar(lista.viento, lista.permisos))
            lista.aceptar()
    }
}
