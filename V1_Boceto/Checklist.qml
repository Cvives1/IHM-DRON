import QtQuick
import "Estilo.js" as T

// C-02. El único bloqueo es visual. Los cuatro estados automáticos son ejemplos.
Item {
    id: lista
    property bool viento: false
    property bool permisos: false
    property bool fallo: false
    property bool desconectado: false
    signal volver()
    signal aceptar()
    signal reconectar()
    readonly property int total: 4 - Number(fallo) - Number(desconectado) + Number(viento) + Number(permisos)

    Texto { x: 170; y: 50; tam: 40; fuerte: true; text: "Checklist previo al despegue" }
    Texto { x: 172; y: 113; tam: 24; color: T.gris; text: "Planta Solar Sur    /    Comprobación de la misión" }
    Panel {
        x: 170; y: 194; width: 920; height: 546
        Texto { x: 36; y: 26; text: "Comprobaciones automáticas"; fuerte: true; tam: 29 }
        Column {
            x: 36; y: 100; spacing: 16
            Repeater {
                model: ["Batería", "Señal GPS", "Enlace", "Geovalla"]
                Panel {
                    width: 848; height: 90
                    readonly property bool mal: (index === 1 && lista.fallo) || (index === 2 && lista.desconectado)
                    color: mal ? T.rosa : T.menta
                    border.color: mal ? T.rojo : T.verde
                    Texto { x: 24; height: 90; tam: 26; text: modelData; fuerte: true }
                    Texto {
                        x: 305; height: 90; tam: 24
                        text: ["96 %", lista.fallo ? "4 satélites" : "14 satélites", lista.desconectado ? "Sin datos" : "98 %", "Dentro del límite"][index]
                    }
                    Texto {
                        x: 620; height: 90; fuerte: true
                        text: parent.mal ? "×   Fallo" : "✓   Correcto"
                        color: parent.mal ? T.rojo : T.verde
                    }
                }
            }
        }
    }
    Panel {
        x: 1114; y: 194; width: 636; height: 546
        Texto { x: 32; y: 26; tam: 29; fuerte: true; text: "Confirmación del piloto" }
        Boton {
            objectName: "viento"; x: 32; y: 100; width: 572; height: 90
            text: lista.viento ? "✓  Viento comprobado" : "Comprobar viento"
            principal: lista.viento; acento: T.verde
            onClicked: lista.viento = !lista.viento
        }
        Boton {
            objectName: "permisos"; x: 32; y: 206; width: 572; height: 90
            text: lista.permisos ? "✓  Permisos confirmados" : "Confirmar permisos"
            principal: lista.permisos; acento: T.verde
            onClicked: lista.permisos = !lista.permisos
        }
        Texto {
            x: 32; y: 350; tam: 33; fuerte: true
            text: lista.total + " de 6 comprobaciones"
            color: lista.total === 6 ? T.verde : T.tinta
        }
        Texto {
            x: 32; y: 411; width: 560; tam: 23
            text: lista.fallo ? "Despegue bloqueado. Revisa la señal GPS antes de continuar." :
                  lista.desconectado ? "Falta recuperar el enlace." :
                  lista.total === 6 ? "Todo listo para el despegue de prueba." : "Confirma los dos puntos manuales para habilitar el despegue."
        }
    }
    Boton { objectName: "volverPlan"; x: 170; y: 792; width: 400; height: 72; text: "Volver a planificación"; onClicked: lista.volver() }
    Boton {
        objectName: "despegar"; x: 1114; y: 792; width: 636; height: 72
        principal: true; text: lista.desconectado ? "Recuperar enlace" : "Confirmar despegue"
        enabled: lista.desconectado || lista.total === 6
        onClicked: lista.desconectado ? lista.reconectar() : lista.aceptar()
    }
}
