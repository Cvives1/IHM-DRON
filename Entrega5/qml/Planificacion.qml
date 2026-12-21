import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

Item {
    id: plan
    property int elegido: estacion.plan.puntos.length >= 3 ? 2 : 0
    property string herramienta: ""
    property bool checklist: false
    readonly property var p: estacion.plan
    readonly property var actual: p.puntos[elegido] || ({
            altura: 0,
            foto: false
        })
    readonly property bool disponible: !estacion.vuelo.activo
    signal despegar
    Component.onCompleted: elegido = p.puntos.length >= 3 ? 2 : 0
    function reiniciar() {
        elegido = 0;
        herramienta = "";
        mapa.zoom = 1;
        mapa.giro = 0;
    }
    Panel {
        x: 20
        y: 18
        width: 604
        height: 952
        visible: !plan.checklist
        Texto {
            x: 26
            y: 17
            text: "Planificación de misión"
            tam: 31
            fuerte: true
        }
        Column {
            x: 26
            y: 80
            spacing: 10
            enabled: plan.disponible
            Boton {
                id: rutas
                text: (checked ? "−  " : "+  ") + "Plantillas recientes"
                width: 552
                height: 50
                checkable: true
                checked: true
            }
            Column {
                visible: rutas.checked
                spacing: 10
                ComboBox {
                    id: lista
                    width: 552
                    height: 54
                    font.pixelSize: 21
                    model: estacion.plantillas
                    textRole: "nombre"
                    onActivated: function (index) {
                        estacion.cargar(index);
                        plan.reiniciar();
                    }
                }
                Row {
                    spacing: 10
                    Boton {
                        objectName: "cargar"
                        width: 174
                        height: 52
                        text: "Cargar"
                        onClicked: {
                            estacion.cargar(lista.currentIndex);
                            plan.reiniciar();
                        }
                    }
                    Boton {
                        objectName: "duplicar"
                        width: 183
                        height: 52
                        text: "Duplicar"
                        onClicked: estacion.duplicar()
                    }
                    Boton {
                        objectName: "nueva"
                        width: 175
                        height: 52
                        text: "Nueva"
                        onClicked: {
                            estacion.nueva();
                            plan.reiniciar();
                            plan.herramienta = "Añadir";
                        }
                    }
                }
            }
            TextField {
                id: nombre
                objectName: "nombre"
                width: 552
                height: 55
                font.pixelSize: 22
                maximumLength: 36
                text: plan.p.nombre
                selectByMouse: true
                color: T.tinta
                placeholderText: "Nombre de la misión"
                onTextEdited: estacion.nombre(text)
            }
            Boton {
                id: edicion
                width: 552
                height: 50
                text: (checked ? "−  " : "+  ") + "Puntos de paso  ·  " + plan.p.puntos.length
                checkable: true
                checked: true
            }
            Column {
                visible: edicion.checked
                spacing: 10
                Row {
                    spacing: 10
                    Boton {
                        objectName: "anadir"
                        text: "Añadir"
                        width: 174
                        height: 52
                        principal: plan.herramienta === text
                        onClicked: plan.herramienta = principal ? "" : text
                    }
                    Boton {
                        objectName: "mover"
                        text: "Mover"
                        width: 183
                        height: 52
                        enabled: plan.p.puntos.length > 0
                        principal: plan.herramienta === text
                        onClicked: plan.herramienta = principal ? "" : text
                    }
                    Boton {
                        objectName: "quitar"
                        text: "Quitar"
                        width: 175
                        height: 52
                        enabled: plan.p.puntos.length > 0
                        onClicked: {
                            estacion.modificar(plan.elegido, "quitar");
                            plan.elegido = Math.max(0, plan.elegido - 1);
                            plan.herramienta = "";
                        }
                    }
                }
                Row {
                    spacing: 10
                    enabled: plan.p.puntos.length > 0
                    Texto {
                        width: 220
                        height: 52
                        fuerte: true
                        text: enabled ? "Punto " + (plan.elegido + 1) + "   ·   " + plan.actual.altura + " m" : "Sin puntos"
                    }
                    Boton {
                        width: 65
                        height: 52
                        text: "−"
                        onClicked: estacion.modificar(plan.elegido, "-")
                    }
                    Boton {
                        objectName: "subir"
                        width: 65
                        height: 52
                        text: "+"
                        onClicked: estacion.modificar(plan.elegido, "+")
                    }
                    Boton {
                        width: 172
                        height: 52
                        text: plan.actual.foto ? "Con foto" : "Sin foto"
                        principal: plan.actual.foto
                        onClicked: estacion.modificar(plan.elegido, "foto")
                    }
                }
            }
            Boton {
                id: valla
                width: 552
                height: 50
                text: (checked ? "−  " : "+  ") + "Geovalla y altura máxima"
                checkable: true
                checked: true
            }
            Column {
                visible: valla.checked
                spacing: 8
                Repeater {
                    model: ["Margen del perímetro", "Altura máxima"]
                    Row {
                        spacing: 12
                        Texto {
                            height: 48
                            width: 388
                            text: modelData + "   ·   " + (index === 0 ? plan.p.borde : plan.p.techo) + " m"
                        }
                        Boton {
                            width: 70
                            height: 48
                            text: "−"
                            onClicked: estacion.limites(plan.p.borde - (index === 0 ? 10 : 0), plan.p.techo - (index === 1 ? 10 : 0))
                        }
                        Boton {
                            width: 70
                            height: 48
                            text: "+"
                            onClicked: estacion.limites(plan.p.borde + (index === 0 ? 10 : 0), plan.p.techo + (index === 1 ? 10 : 0))
                        }
                    }
                }
            }
        }
        Texto {
            x: 26
            y: 794
            height: 62
            width: 555
            tam: 20
            fuerte: true
            color: !estacion.vuelo.rutaOk ? T.rojo : estacion.guardado ? T.verde : T.ocre
            text: !plan.disponible ? "Vuelo en curso. Edición bloqueada." : !estacion.vuelo.rutaOk ? "Revisa la geovalla y las alturas." : estacion.guardado ? "Guardada   ·   " + plan.p.fecha : "Hay cambios sin guardar."
        }
        Boton {
            objectName: "guardar"
            x: 26
            y: 866
            width: 192
            height: 62
            text: "Guardar"
            enabled: plan.disponible && plan.p.puntos.length > 0 && plan.p.nombre.trim().length > 0
            principal: !estacion.guardado
            onClicked: {
                if (estacion.guardar()) {
                    lista.currentIndex = 0;
                    plan.herramienta = "";
                }
            }
        }
        Boton {
            objectName: "checklist"
            x: 232
            y: 866
            width: 346
            height: 62
            text: "Continuar"
            enabled: estacion.guardado && plan.disponible
            principal: true
            onClicked: {
                comprobaciones.reiniciar();
                plan.checklist = true;
            }
        }
    }
    Item {
        x: 644
        y: 18
        width: 1256
        height: 952
        visible: !plan.checklist
        Texto {
            x: 10
            height: 76
            width: 1235
            fuerte: true
            tam: 25
            text: !plan.disponible ? "Misión en curso" : plan.herramienta ? plan.herramienta + "  ·  Pulsa una posición en el plano" : "Selecciona un punto para modificar su altura o su posición"
        }
        Mapa {
            id: mapa
            y: 82
            width: 1256
            height: 770
            editar: plan.disponible && plan.herramienta !== ""
            elegido: plan.elegido
            marcas: estacion.marcas
            onSeleccionar: function (i) {
                plan.elegido = i;
                plan.herramienta = "";
            }
            onColocar: function (px, py) {
                var nuevo = plan.herramienta === "Añadir";
                estacion.situar(nuevo ? -1 : plan.elegido, px, py);
                if (nuevo)
                    plan.elegido = plan.p.puntos.length - 1;
                plan.herramienta = "";
            }
        }
        Texto {
            x: 10
            y: 868
            width: 1215
            height: 72
            color: T.gris
            text: "El símbolo ! indica una incidencia registrada. El margen delimita la zona de vuelo desde los cuatro bordes. El plano funciona sin Internet."
            tam: 21
        }
    }
    Checklist {
        id: comprobaciones
        anchors.fill: parent
        visible: plan.checklist
        onVolver: plan.checklist = false
        onAceptar: {
            plan.checklist = false;
            plan.despegar();
        }
    }
}
