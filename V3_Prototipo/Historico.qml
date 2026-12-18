import QtQuick
import "Estilo.js" as T

// C-06 y C-07. Catálogo fijo para probar la búsqueda, independiente del vuelo.
Item {
    id: historial
    property int prioridad: 0
    property int tipo: 0
    property int fila: -1
    readonly property var niveles: ["Todas", "Crítica", "Advertencia", "Informativa"]
    readonly property var tipos: ["Todos", "Alarma", "Cambio de modo", "Respaldo"]
    readonly property var registros: [
        {hora:"10:39:32", p:3, t:2, titulo:"Fin del vuelo", causa:"Llegada a la base.", accion:"Aterrizaje completado.", estado:"Finalizado"},
        {hora:"10:35:10", p:1, t:3, titulo:"Enlace perdido", causa:"Interrupción de la señal de radio durante el regreso.", accion:"Protocolo de respaldo activo. Reconexión manual al recuperar la señal.", estado:"Resuelta"},
        {hora:"10:34:12", p:1, t:1, titulo:"Autonomía justa", causa:"Viento fuerte en contra. Quedaban 5 min 20 s de autonomía para 5 min de regreso.", accion:"Retorno al origen confirmado por la piloto a las 10:34:18.", estado:"Resuelta"},
        {hora:"10:34:08", p:2, t:1, titulo:"Viento en contra", causa:"Racha sostenida de 38 km/h.", accion:"Se muestra la advertencia y el margen de vuelta.", estado:"Resuelta"},
        {hora:"10:30:46", p:3, t:2, titulo:"Modo automático", causa:"Se retoma la ruta guardada.", accion:"Continuar al siguiente punto.", estado:"Finalizado"},
        {hora:"10:29:30", p:3, t:2, titulo:"Modo manual", causa:"Revisión de un panel desde otra posición.", accion:"Control manual seleccionado.", estado:"Finalizado"}
    ]
    readonly property var actual: fila < 0 ? null : registros[fila]
    function colorNivel(p) { return [T.tinta,T.rojo,T.ocre,T.azul][p] }
    function coincide(r) { return (!prioridad || r.p === prioridad) && (!tipo || r.t === tipo) }
    Texto { x: 34; y: 29; text: "Histórico de alarmas y eventos"; tam: 35; fuerte: true }
    Texto { x: 1160; y: 41; text: "Planta Solar Sur    /    14 de mayo    /    Datos de ejemplo"; color: T.gris }
    Row {
        x: 34; y: 110; spacing: 14
        Texto { text: "Prioridad"; width: 135; height: 58; fuerte: true }
        Repeater {
            model: historial.niveles
            Boton {
                objectName: "prioridad" + index
                text: modelData; width: 187; principal: historial.prioridad === index
                onClicked: { historial.prioridad = index; historial.fila = -1 }
            }
        }
    }
    Row {
        x: 1000; y: 110; spacing: 12
        Texto { text: "Tipo"; width: 61; height: 58; fuerte: true }
        Repeater {
            model: historial.tipos
            Boton {
                objectName: "tipo" + index
                text: modelData; width: index === 2 ? 243 : 168
                principal: historial.tipo === index
                onClicked: { historial.tipo = index; historial.fila = -1 }
            }
        }
    }
    Panel {
        x: 32; y: 208; width: 1160; height: 754
        Row {
            x: 28; y: 24
            Repeater {
                model: ["Hora", "Suceso", "Prioridad", "Estado"]
                Texto { text: modelData; width: [183,428,278,210][index]; tam: 21; color: T.gris; fuerte: true }
            }
        }
        Column {
            id: filas
            x: 14; y: 74; spacing: 10
            Repeater {
                model: historial.registros
                Panel {
                    width: 1132; height: 98
                    visible: historial.coincide(modelData)
                    color: historial.fila === index ? T.suave : "white"
                    border.color: historial.fila === index || activeFocus ? T.azul : T.linea
                    border.width: activeFocus ? 4 : 2
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.titulo
                    objectName: "evento" + index
                    Keys.onReturnPressed: historial.fila = index
                    Keys.onSpacePressed: historial.fila = index
                    Texto { x: 14; height: 98; text: modelData.hora; tam: 23 }
                    Texto { x: 197; height: 98; text: modelData.titulo; tam: 24; fuerte: true }
                    Texto { x: 625; height: 98; text: historial.niveles[modelData.p]; color: historial.colorNivel(modelData.p); fuerte: true }
                    Texto { x: 903; height: 98; text: modelData.estado; tam: 21 }
                    Texto { x: 1090; height: 98; text: "›"; tam: 34; color: T.azul }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: historial.fila = index
                    }
                }
            }
        }
        Texto { x: 28; y: 150; text: "Sin coincidencias. Cambia la prioridad o el tipo."; visible: filas.height === 0 }
    }
    Panel {
        x: 1216; y: 208; width: 672; height: 754
        Texto { x: 32; y: 30; text: "Detalle del evento"; tam: 30; fuerte: true }
        Texto { x: 476; y: 36; text: "Solo lectura"; color: T.gris; tam: 20 }
        Texto { x: 34; y: 130; width: 590; visible: !historial.actual; text: "Selecciona un evento de la lista para consultar la causa y la acción tomada."; color: T.gris }
        Column {
            property var r: historial.actual || historial.registros[0]
            id: ficha
            x: 32; y: 112; spacing: 21; visible: historial.actual !== null
            Texto { text: historial.niveles[ficha.r.p] + "    /    " + historial.tipos[ficha.r.t] + "    /    " + ficha.r.hora; fuerte: true; color: historial.colorNivel(ficha.r.p) }
            Texto { text: ficha.r.titulo; tam: 34; fuerte: true }
            Texto { text: "Causa"; color: T.gris; fuerte: true }
            Texto { text: ficha.r.causa; width: 594; tam: 24 }
            Texto { text: "Acción"; color: T.gris; fuerte: true }
            Texto { text: ficha.r.accion; width: 594; tam: 24 }
            Texto { text: "Estado final"; color: T.gris; fuerte: true }
            Texto { text: (ficha.r.p === 1 ? "Reconocida   /   " : "") + ficha.r.estado; fuerte: true }
        }
    }
}
