import QtQuick
import "Estilo.js" as T

// C-01. Solo se conserva una copia de trabajo en la interfaz.
Item {
    id: plan
    signal despegar()
    property bool checklist: false
    property bool cargada: false
    property bool copia: false
    property bool guardada: false
    property int punto: 2
    property var alturas: [30,30,30,30,30,30]
    property var puntos: [[0.21,0.69],[0.21,0.30],[0.47,0.30],[0.47,0.69],[0.74,0.69],[0.74,0.30]]
    property string accion: ""
    property bool fallo: false
    property bool sinEnlace: false
    property var marcas: []
    // Cada elemento indica a qué punto de la plantilla corresponde.
    property var originales: [0,1,2,3,4,5]
    readonly property var marcasActuales: originales.map(function(id, i) {
        return marcas.indexOf(id) === -1 ? -1 : i
    })
    signal recuperar()
    function probarFallo() {
        accion = ""
        cargada = true
        guardada = true
        fallo = true
        abrirChecklist()
    }
    function situar(x, y) {
        var nuevos = puntos.slice()
        var cotas = alturas.slice()
        if (accion === "Añadir") {
            punto = nuevos.length
            cotas.push(30)
            originales = originales.concat([-1])
        }
        nuevos[punto] = [x,y]
        puntos = nuevos
        alturas = cotas
        guardada = false
        accion = ""
    }
    function quitar() {
        var nuevos = puntos.slice()
        var cotas = alturas.slice()
        var origen = originales.slice()
        origen.splice(punto,1)
        originales = origen
        nuevos.splice(punto,1)
        cotas.splice(punto,1)
        punto = Math.max(0,punto-1)
        alturas = cotas
        puntos = nuevos
        guardada = false
    }
    function abrirChecklist() {
        lista.viento = false
        lista.permisos = false
        checklist = true
    }
    function ajustar(delta) {
        var cotas = alturas.slice()
        cotas[punto] += delta
        alturas = cotas
        guardada = false
    }
    Item {
        visible: !plan.checklist
        anchors.fill: parent
        Panel {
            x: 24; y: 22; width: 608; height: 944
            Texto { x: 28; y: 22; text: "Planificación de misión"; fuerte: true; tam: 32 }
            Column {
                x: 28; y: 88; spacing: 16
                Boton {
                    id: plantillas
                    objectName: "plantillas"
                    width: 552
                    text: (checked ? "−  " : "+  ") + "Plantillas recientes"
                    checkable: true; checked: true
                }
                Column {
                    visible: plantillas.checked; spacing: 12
                    Boton {
                        objectName: "cargar"; width: 552
                        enabled: !plan.cargada
                        text: plan.cargada ? "Planta Solar Sur   /   Cargada" : "Cargar  ·  Planta Solar Sur"
                        principal: !plan.cargada
                        onClicked: {
                            plan.cargada = true
                            puntoPanel.checked = true
                        }
                    }
                    Boton {
                        objectName: "duplicar"; width: 552
                        text: plan.copia ? "Copia  ·  " + Qt.formatDate(new Date(), "dd/MM/yyyy") : "Duplicar como nueva misión"
                        enabled: plan.cargada && !plan.copia
                        onClicked: { plan.copia = true; plan.guardada = false }
                    }
                }
                Boton {
                    id: puntoPanel
                    objectName: "puntos"
                    width: 552
                    text: (checked ? "−  " : "+  ") + "Puntos de paso y geovalla"
                    checkable: true
                    enabled: plan.cargada
                }
                Column {
                    visible: puntoPanel.checked; spacing: 15
                    Row {
                        spacing: 10
                        Texto { width: 208; height: 58; text: "Punto " + (plan.punto+1) + "  /  Altitud"; fuerte: true }
                        Boton { objectName: "bajar"; text: "−"; enabled: plan.alturas[plan.punto] > 5; onClicked: plan.ajustar(-5) }
                        Texto {
                            height: 58; width: 134; tam: 30; fuerte: true
                            horizontalAlignment: Text.AlignHCenter
                            text: plan.alturas[plan.punto] + " m"
                        }
                        Boton { objectName: "subir"; text: "+"; onClicked: plan.ajustar(5) }
                    }
                    Row {
                        spacing: 12
                        Repeater {
                            model: ["Añadir", "Mover", "Eliminar"]
                            Boton {
                                objectName: "editar" + index
                                text: modelData; width: 176; principal: plan.accion === text
                                enabled: index !== 2 || plan.puntos.length > 1
                                onClicked: {
                                    if (index === 2) { plan.accion = ""; plan.quitar() }
                                    else plan.accion = plan.accion === text ? "" : text
                                }
                            }
                        }
                    }
                    Boton {
                        objectName: "geovalla"
                        text: mapa.estrecha ? "Restaurar geovalla" : "Ajustar geovalla"
                        width: 552
                        onClicked: { mapa.estrecha = !mapa.estrecha; plan.guardada = false }
                    }
                    Texto {
                        width: 550; color: T.gris; tam: 21
                        text: plan.accion ? plan.accion + " punto. Pulsa en el mapa o repite el botón para cancelar." :
                              "Selecciona un punto de la ruta para ajustar su altura. Cada paso cambia 5 m."
                    }
                }
            }
            Texto {
                x: 28; y: 706; height: 56; width: 552; fuerte: true; tam: 21
                text: !plan.cargada ? "Selecciona una plantilla para empezar." :
                      plan.guardada ? "Misión guardada en esta sesión." : "Guarda la ruta antes de pasar al checklist."
                color: plan.guardada ? T.verde : T.gris
            }
            Boton {
                objectName: "guardarPlan"; x: 28; y: 775; width: 552; height: 62
                text: "Guardar misión"; enabled: plan.cargada && !plan.accion
                onClicked: plan.guardada = true
            }
            Boton {
                objectName: "abrirLista"; x: 28; y: 852; width: 552; height: 66
                text: "Checklist previo al despegue"; principal: true
                enabled: plan.guardada && !plan.accion; onClicked: plan.abrirChecklist()
            }
        }
        Texto {
            x: 660; y: 30; tam: 32; fuerte: true
            text: !plan.cargada ? "Zona de inspección" : "Planta Solar Sur" + (plan.copia ? "  /  Copia" : "")
        }
        Boton {
            x: 1580; y: 18; width: 316
            objectName: "fondo"; text: mapa.sinFondo ? "Ver plano" : "Vista sin conexión"
            onClicked: mapa.sinFondo = !mapa.sinFondo
        }
        Mapa {
            id: mapa
            x: 656; y: 98; width: 1240; height: 790
            ruta: plan.cargada
            puntos: plan.puntos
            elegido: plan.punto
            onSeleccionar: function(numero) { plan.punto = numero; puntoPanel.checked = true }
            marcas: plan.marcasActuales
            editar: plan.accion !== ""
            onColocar: function(px,py) { plan.situar(px,py) }
        }
        Texto {
            x: 662; y: 908; text: !plan.cargada ? "Plano de ejemplo de la instalación" :
                plan.puntos.length + " puntos     /     Altura máx. de la geovalla  120 m     /     Capturas RGB y térmica"
            color: T.gris
        }
    }
    Checklist {
        id: lista
        anchors.fill: parent
        visible: plan.checklist
        fallo: plan.fallo
        desconectado: plan.sinEnlace
        onReconectar: plan.recuperar()
        onVolver: { plan.checklist = false; plan.fallo = false }
        onAceptar: { plan.checklist = false; plan.despegar() }
    }
}
