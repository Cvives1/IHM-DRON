import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

Item {
    id: historico
    property var filas: []
    property var ficha: ({})
    function actualizar() {
        filas = estacion.filtrar(prioridad.currentIndex > 0 ? prioridad.currentText : "", tipo.currentIndex > 0 ? tipo.currentText : "");
        ficha = filas[0] || ({});
        listado.positionViewAtBeginning();
    }
    function colorDe(p) {
        return p === "Crítica" ? T.rojo : p === "Advertencia" ? T.ocre : T.azul;
    }
    Component.onCompleted: actualizar()
    Connections {
        target: estacion
        function onRegistro() {
            historico.actualizar();
        }
    }
    Texto {
        x: 35
        y: 27
        text: "Histórico de alarmas y eventos"
        tam: 34
        fuerte: true
    }
    Texto {
        x: 36
        y: 89
        tam: 20
        color: T.gris
        text: "Más recientes primero   /   " + historico.filas.length + " registros   /   Solo lectura"
    }
    Row {
        x: 684
        y: 38
        spacing: 18
        ComboBox {
            id: prioridad
            objectName: "prioridad"
            width: 337
            height: 60
            font.pixelSize: 21
            model: ["Todas las prioridades", "Crítica", "Advertencia", "Informativa"]
            onActivated: historico.actualizar()
        }
        ComboBox {
            id: tipo
            objectName: "tipo"
            width: 322
            height: 60
            font.pixelSize: 21
            model: ["Todos los tipos", "Alarma", "Respaldo", "Cambio de modo", "Misión", "Maniobra", "Captura"]
            onActivated: historico.actualizar()
        }
        Boton {
            text: "Quitar filtros"
            onClicked: {
                prioridad.currentIndex = 0;
                tipo.currentIndex = 0;
                historico.actualizar();
            }
        }
    }
    Panel {
        x: 32
        y: 144
        width: 1110
        height: 742
        ListView {
            id: listado
            anchors.fill: parent
            anchors.margins: 12
            clip: true
            spacing: 8
            model: historico.filas
            ScrollBar.vertical: ScrollBar {}
            delegate: Button {
                id: fila
                width: 1060
                height: 92
                objectName: "evento" + index
                background: Panel {
                    color: fila.hovered || fila.visualFocus || historico.ficha === modelData ? T.suave : "white"
                }
                contentItem: Item {
                    Texto {
                        x: 14
                        y: 5
                        text: modelData.hora + "      /      " + modelData.tipo + "      /      " + modelData.estado
                        tam: 19
                        color: T.gris
                    }
                    Texto {
                        x: 14
                        y: 38
                        text: modelData.prioridad
                        fuerte: true
                        color: historico.colorDe(text)
                    }
                    Texto {
                        x: 222
                        y: 38
                        width: 794
                        text: modelData.causa
                        fuerte: true
                        elide: Text.ElideRight
                        wrapMode: Text.NoWrap
                    }
                }
                onClicked: historico.ficha = historico.filas[index]
            }
        }
        Texto {
            anchors.centerIn: parent
            visible: historico.filas.length === 0
            text: "No hay registros con estos filtros."
            color: T.gris
        }
    }
    Panel {
        x: 1164
        y: 144
        width: 721
        height: 742
        Texto {
            x: 30
            y: 25
            text: "Detalle del evento"
            tam: 30
            fuerte: true
        }
        Column {
            x: 32
            y: 94
            spacing: 23
            visible: historico.filas.length > 0
            Repeater {
                model: [["Misión", "mision"], ["Fecha y hora", "hora"], ["Prioridad", "prioridad"], ["Causa", "causa"], ["Acción", "accion"], ["Estado", "estado"]]
                Column {
                    spacing: 5
                    Texto {
                        text: modelData[0]
                        color: T.gris
                        tam: 19
                    }
                    Texto {
                        width: 647
                        tam: 23
                        fuerte: true
                        color: index === 2 ? historico.colorDe(text) : T.tinta
                        text: historico.ficha[modelData[1]] || ""
                    }
                }
            }
        }
    }
    Texto {
        x: 36
        y: 914
        width: 1830
        color: T.gris
        tam: 19
        text: "Archivos locales    /    " + estacion.carpeta
    }
}
