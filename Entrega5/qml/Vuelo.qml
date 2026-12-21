import QtQuick
import "Estilo.js" as T

Item {
    id: vuelo
    signal planificar
    signal revisar
    readonly property var v: estacion.vuelo
    readonly property var alarmas: estacion.alertas
    readonly property bool critica: alarmas.length > 0 && alarmas[0].prioridad === "Crítica"
    readonly property bool manual: v.modo === "Manual"
    readonly property bool libre: v.activo && v.conectado && !critica && !estacion.pendiente && v.modo !== "Retorno" && v.modo !== "Aterrizando"
    readonly property bool excepcion: critica || estacion.pendiente !== "" || alarmas.length > 0
    readonly property bool mostrarControl: !critica && !estacion.pendiente
    function tiempo(segundos) {
        var t = Math.floor(Math.abs(segundos));
        return (segundos < 0 ? "−" : "") + (t >= 60 ? Math.floor(t / 60) + " min " : "") + (t % 60) + " s";
    }
    Rectangle {
        width: 1920
        height: 110
        color: "white"
        Row {
            x: 16
            y: 4
            Repeater {
                model: ["Modo de vuelo", "Batería", "Margen de vuelta", "Altitud", "Velocidad", "Enlace", "Señal GPS"]
                Item {
                    width: [345, 288, 300, 220, 246, 236, 253][index]
                    height: 102
                    readonly property var d: vuelo.v
                    readonly property bool rojo: (index === 1 && d.tension <= 13.2) || (index === 2 && d.autonomia <= 1.1 * d.vuelta && d.activo) || (index === 3 && d.altura > d.techo) || (index === 5 && !d.conectado) || (index === 6 && !d.gpsOk)
                    Rectangle {
                        visible: index !== 0
                        width: 2
                        height: 92
                        y: 5
                        color: T.linea
                    }
                    Texto {
                        x: 18
                        y: 0
                        tam: 19
                        color: T.gris
                        text: modelData
                    }
                    Texto {
                        x: 18
                        y: 22
                        height: 50
                        width: parent.width - 32
                        text: !parent.d.conectado ? (index === 0 ? "Sin enlace" : index === 5 ? parent.d.sinDatos + " s" : "—") : [parent.d.modo, Math.round(parent.d.bateria) + " %", (parent.d.margen >= 0 ? "+ " : "") + vuelo.tiempo(parent.d.margen), Math.round(parent.d.altura) + " m", parent.d.velocidad.toFixed(1) + " m/s", parent.d.enlace + " %", parent.d.sat + " sat."][index]
                        color: parent.rojo ? T.rojo : index === 0 ? T.azul : T.tinta
                        tam: 38
                        fuerte: true
                        wrapMode: Text.NoWrap
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 21
                    }
                    Texto {
                        x: 18
                        y: 75
                        tam: 18
                        color: T.gris
                        text: !parent.d.conectado ? "Datos detenidos" : [parent.d.activo ? (parent.d.siguiente > parent.d.total ? "Recorrido completo" : "Punto " + parent.d.siguiente + " de " + parent.d.total) : "Sin vuelo activo", parent.d.tension.toFixed(1) + " V   /   " + vuelo.tiempo(parent.d.autonomia), "Regreso en " + vuelo.tiempo(parent.d.vuelta), "Límite " + parent.d.techo + " m", "Rumbo " + Math.round(parent.d.rumbo) + "°", "Viento " + parent.d.viento + " km/h", parent.d.gpsOk ? "Posición 3D" : "Sin fijación"][index]
                    }
                }
            }
        }
    }
    Item {
        x: 20
        y: vuelo.alarmas.length > 0 ? 176 : 120
        height: 64
        width: 1880
        visible: vuelo.mostrarControl
        Row {
            spacing: 12
            visible: vuelo.v.activo
            Boton {
                objectName: "pausa"
                width: 210
                text: vuelo.v.modo === "En pausa" ? "Reanudar" : "Pausar misión"
                enabled: vuelo.libre
                onClicked: estacion.ordenar(vuelo.v.modo === "En pausa" ? "Automático" : "En pausa")
            }
            Boton {
                objectName: "auto"
                width: 196
                text: "Automático"
                enabled: vuelo.libre
                principal: vuelo.v.modo === "Automático"
                onClicked: estacion.ordenar("Automático")
            }
            Boton {
                objectName: "manual"
                width: 150
                text: "Manual"
                enabled: vuelo.libre
                principal: vuelo.manual
                onClicked: estacion.ordenar("Manual")
            }
            Boton {
                objectName: "capturar"
                width: 183
                text: "Tomar foto"
                enabled: vuelo.libre
                onClicked: estacion.ordenar("Foto")
            }
            Boton {
                objectName: "retorno"
                width: 208
                text: "Volver al origen"
                enabled: vuelo.libre
                onClicked: estacion.elegir("Retorno")
            }
            Boton {
                objectName: "aterrizar"
                width: 165
                text: "Aterrizar"
                peligro: true
                enabled: vuelo.v.modo !== "Aterrizando"
                onClicked: estacion.elegir("Aterrizando")
            }
            Texto {
                width: 641
                height: 58
                tam: 21
                color: T.gris
                text: vuelo.manual ? "Desplazamiento de 10 m o cambio de altura de 5 m" : estacion.plan.nombre
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
            }
        }
        Row {
            visible: !vuelo.v.activo
            spacing: 20
            Boton {
                text: "Ir a planificación"
                principal: true
                onClicked: vuelo.planificar()
            }
            Boton {
                text: "Ver inspecciones"
                enabled: estacion.misiones.length > 0
                onClicked: vuelo.revisar()
            }
            Texto {
                text: "Inicia un vuelo desde el checklist previo de Planificación."
                height: 58
                color: T.gris
            }
        }
    }
    Mapa {
        id: mapa
        objectName: "mapaVuelo"
        x: 12
        y: vuelo.excepcion ? 242 : 192
        width: 1896
        height: 976 - y
        enVuelo: true
        Panel {
            x: 446
            y: 14
            width: 986
            height: 49
            Texto {
                anchors.centerIn: parent
                tam: 19
                fuerte: true
                text: !vuelo.v.conectado ? "Última posición conocida    /    " + vuelo.v.gps + "    /    Sin telemetría" : vuelo.v.gps + "      /      Origen  " + vuelo.v.distancia + " m      /      " + (vuelo.v.intrusion ? "Zona prohibida" : "Geovalla  " + Math.round(vuelo.v.borde) + " m")
            }
        }
        Panel {
            x: 15
            y: 100
            width: 172
            height: 427
            visible: vuelo.manual && vuelo.v.conectado && (!vuelo.critica || vuelo.alarmas[0].reconocida)
            Column {
                x: 10
                y: 10
                spacing: 10
                Repeater {
                    model: [["N", "Norte"], ["S", "Sur"], ["E", "Este"], ["O", "Oeste"], ["+", "Subir"], ["-", "Bajar"]]
                    Boton {
                        objectName: "paso" + modelData[0]
                        width: 152
                        height: 59
                        text: modelData[1]
                        onClicked: estacion.ordenar(modelData[0])
                    }
                }
            }
        }
    }
    Alarma {
        x: 20
        y: 112
        width: 1880
        height: 124
        visible: vuelo.excepcion
    }
}
