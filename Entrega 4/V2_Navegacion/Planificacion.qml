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
        Mapa {
            id: mapa
            x: 656; y: 98; width: 1240; height: 790
            ruta: plan.cargada
            puntos: plan.puntos
            elegido: plan.punto
            onSeleccionar: function(numero) { plan.punto = numero; puntoPanel.checked = true }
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
        onVolver: { plan.checklist = false; plan.fallo = false }
        onAceptar: { plan.checklist = false; plan.despegar() }
    }
}
