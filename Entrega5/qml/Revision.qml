import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

// C-08 y C-09. El piloto y el inspector ven las mismas capturas y notas.
Item {
    id: revision
    property int numeroVuelos: estacion.misiones.length
    onNumeroVuelosChanged: {
        if (formulario)
            m += 1;
        else {
            m = 0;
            elegir(0);
        }
    }
    property int posicion: 0
    property int m: 0
    readonly property var inspeccion: estacion.misiones[m] || ({
            fotos: [],
            traza: [],
            plan: {
                borde: 90
            }
        })
    readonly property var tomas: inspeccion.fotos
    readonly property var foto: tomas[posicion] || ({
            tramo: 0,
            gps: "",
            hora: "",
            altura: 0,
            notas: []
        })
    property bool termica: false
    property bool zoom: false
    property bool formulario: false
    function elegir(i) {
        posicion = i;
        formulario = false;
        nota.clear();
        zoom = false;
    }
    Texto {
        x: 30
        y: 22
        text: "Revisión de la inspección"
        tam: 33
        fuerte: true
    }
    Texto {
        x: 31
        y: 73
        text: "Imágenes simuladas   /   " + revision.tomas.length + " capturas"
        color: T.gris
        tam: 20
    }
    ComboBox {
        id: selector
        x: 590
        y: 28
        width: 800
        height: 62
        font.pixelSize: 22
        visible: estacion.misiones.length > 0
        model: estacion.misiones
        textRole: "nombre"
        currentIndex: revision.m
        enabled: !revision.formulario
        onActivated: function (index) {
            revision.m = index;
            revision.elegir(0);
        }
    }
    Row {
        x: 1420
        y: 28
        spacing: 12
        enabled: revision.tomas.length > 0 && !revision.formulario
        Boton {
            objectName: "anterior"
            width: 210
            text: "Anterior"
            enabled: revision.posicion > 0
            onClicked: revision.elegir(revision.posicion - 1)
        }
        Boton {
            objectName: "siguiente"
            width: 218
            text: "Siguiente"
            enabled: revision.posicion < revision.tomas.length - 1
            onClicked: revision.elegir(revision.posicion + 1)
        }
    }
    Texto {
        anchors.centerIn: parent
        visible: estacion.misiones.length === 0
        text: "Las inspecciones aparecerán aquí al terminar el primer vuelo."
        color: T.gris
        tam: 26
    }
    Item {
        anchors.fill: parent
        visible: estacion.misiones.length > 0
        Mapa {
            x: 24
            y: 124
            width: 897
            height: 586
            inspeccion: true
            enabled: !revision.formulario
            puntos: revision.tomas
            camino: revision.inspeccion.traza
            borde: revision.inspeccion.plan.borde
            elegido: revision.posicion
            marcas: revision.tomas.map(function (f, i) {
                return f.notas.length > 0 ? i : -1;
            })
            onSeleccionar: function (i) {
                revision.elegir(i);
            }
        }
        Panel {
            x: 24
            y: 726
            width: 897
            height: 234
            Texto {
                x: 24
                y: 14
                tam: 23
                fuerte: true
                text: "Incidencias de esta captura   ·   " + revision.foto.notas.length
            }
            Texto {
                x: 24
                y: 77
                color: T.gris
                text: "Sin incidencias registradas."
                visible: !revision.foto.notas.length
            }
            ListView {
                x: 24
                y: 57
                width: 855
                height: 160
                clip: true
                spacing: 20
                model: revision.foto.notas
                ScrollBar.vertical: ScrollBar {}
                delegate: Column {
                    spacing: 6
                    Texto {
                        color: T.rojo
                        tam: 19
                        fuerte: true
                        text: modelData.tipo + "   /   " + modelData.hora
                    }
                    Texto {
                        width: 814
                        wrapMode: Text.Wrap
                        text: modelData.texto
                    }
                }
            }
        }
        Texto {
            x: 990
            y: 358
            visible: !revision.tomas.length
            text: "La misión terminó sin capturas."
            tam: 26
        }
        Panel {
            x: 938
            y: 124
            width: 958
            height: 836
            visible: revision.tomas.length > 0
            Row {
                x: 22
                y: 20
                spacing: 12
                Boton {
                    text: "RGB"
                    width: 135
                    principal: !revision.termica
                    onClicked: revision.termica = false
                }
                Boton {
                    objectName: "termica"
                    text: "Térmica"
                    width: 172
                    principal: revision.termica
                    onClicked: revision.termica = true
                }
                Boton {
                    objectName: "ampliar"
                    text: revision.zoom ? "Reducir" : "Ampliar"
                    width: 170
                    onClicked: revision.zoom = !revision.zoom
                }
                Boton {
                    objectName: "incidencia"
                    text: "Registrar incidencia"
                    width: 393
                    principal: true
                    enabled: !revision.formulario
                    onClicked: {
                        revision.formulario = true;
                        nota.forceActiveFocus();
                    }
                }
            }
            Captura {
                x: 22
                y: 98
                width: 914
                height: revision.formulario ? 298 : 578
                tramo: revision.foto.tramo - 1
                termica: revision.termica
                amplia: revision.zoom
            }
            Column {
                x: 25
                y: revision.formulario ? 418 : 702
                spacing: 12
                Texto {
                    fuerte: true
                    tam: 23
                    text: "Captura " + (revision.posicion + 1) + "   /   Tramo " + revision.foto.tramo + "   /   " + revision.foto.hora
                }
                Texto {
                    text: revision.foto.gps + "      /      Altitud  " + Math.round(revision.foto.altura) + " m"
                    color: T.gris
                }
            }
            Column {
                x: 22
                y: 514
                spacing: 14
                visible: revision.formulario
                ComboBox {
                    id: tipo
                    width: 914
                    height: 52
                    font.pixelSize: 22
                    model: ["Anomalía térmica", "Repetir tramo", "Otra incidencia"]
                }
                TextField {
                    id: nota
                    objectName: "nota"
                    width: 914
                    height: 85
                    font.pixelSize: 22
                    maximumLength: 160
                    color: T.tinta
                    placeholderText: "Describe el hallazgo (máx. 160 caracteres)"
                }
                Row {
                    spacing: 16
                    Boton {
                        objectName: "guardarNota"
                        text: "Guardar incidencia"
                        width: 472
                        enabled: nota.text.trim().length > 0
                        principal: true
                        onClicked: if (estacion.anotar(revision.m, revision.posicion, tipo.currentText, nota.text)) {
                            revision.formulario = false;
                            nota.clear();
                        }
                    }
                    Boton {
                        text: "Cancelar"
                        width: 425
                        onClicked: {
                            revision.formulario = false;
                            nota.clear();
                        }
                    }
                }
            }
        }
    }
}
