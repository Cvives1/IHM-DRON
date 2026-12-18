import QtQuick
import "Estilo.js" as T

// C-08. Los marcadores y las imágenes comparten el mismo índice.
Item {
    id: revision
    property bool abierta: false
    property int foto: -1
    property bool termica: false
    property bool anotando: false
    property var notas: ({})
    property var marcasPlan: []
    readonly property var horas: ["10:19:12","10:21:30","10:24:50","10:27:32","10:31:12","10:33:08"]
    readonly property var gps: ["39,4790° N   0,3420° O","39,4810° N   0,3420° O","39,4810° N   0,3401° O",
                                "39,4790° N   0,3401° O","39,4790° N   0,3380° O","39,4810° N   0,3380° O"]
    function guardar(tipo, texto) {
        var copia = Object.assign({}, notas)
        copia[foto] = tipo + (texto.length ? "   /   " + texto : "")
        notas = copia
        if (marcasPlan.indexOf(foto) === -1) marcasPlan = marcasPlan.concat([foto])
        anotando = false
    }
    Texto { x: 34; y: 29; text: "Revisión de inspección"; tam: 35; fuerte: true }
    Texto { x: 36; y: 89; text: "Misiones completadas"; tam: 22; color: T.gris }
    Boton {
        objectName: "abrirRevision"
        x: 360; y: 76; width: 524
        enabled: !revision.abierta
        text: revision.abierta ? "Planta Solar Sur   /   6 capturas" : "Abrir Planta Solar Sur   /   14 de mayo"
        principal: !revision.abierta
        onClicked: revision.abierta = true
    }
    Mapa {
        id: mapa
        x: 32; y: 165; width: 855; height: 565
        inspeccion: true; ruta: revision.abierta
        elegido: revision.foto; marcas: revision.marcasPlan
        enabled: !revision.anotando
        onSeleccionar: function(numero) { revision.foto = numero; imagen.amplia = false }
    }
    Panel {
        x: 32; y: 750; width: 855; height: 210
        Texto {
            x: 24; y: 22; tam: 26; fuerte: true
            text: revision.foto < 0 ? "Ubicación de la captura" : "Tramo " + (revision.foto+1) + "     /     " +
                  revision.horas[revision.foto] + "     /     30 m"
        }
        Texto {
            x: 24; y: 75; tam: 22; color: T.gris
            text: revision.foto < 0 ? "Selecciona un punto de la ruta para ver sus datos." : revision.gps[revision.foto]
        }
        Texto {
            x: 24; y: 115; width: 805; tam: 20; fuerte: true; color: T.rojo
            text: revision.notas[revision.foto] ? "Guardada  ·  " + revision.notas[revision.foto] : ""
            maximumLineCount: 3; wrapMode: Text.WrapAnywhere; elide: Text.ElideRight
        }
    }
    Panel {
        x: 916; y: 28; width: 970; height: 932
        Texto { x: 24; y: 33; text: "Visor de capturas"; tam: 28; fuerte: true }
        Row {
            x: 420; y: 20; spacing: 12; enabled: revision.foto >= 0
            Boton { objectName: "rgb"; width: 139; text: "RGB"; principal: !revision.termica; onClicked: revision.termica = false }
            Boton { objectName: "termica"; width: 171; text: "Térmica"; principal: revision.termica; onClicked: revision.termica = true }
            Boton { objectName: "zoomFoto"; width: 184; text: imagen.amplia ? "Restaurar" : "Ampliar"; onClicked: imagen.amplia = !imagen.amplia }
        }
        Texto {
            x: 86; y: 340; width: 798; tam: 28; horizontalAlignment: Text.AlignHCenter; color: T.gris
            visible: revision.foto < 0
            text: revision.abierta ? "Pulsa en un número del mapa para comparar las imágenes del mismo tramo." :
                                     "Abre una misión completada para ver sus capturas."
        }
        Captura {
            id: imagen
            x: 24; y: 106; width: 922; height: revision.anotando ? 390 : 659
            visible: revision.foto >= 0
            tramo: revision.foto; termica: revision.termica
        }
        Texto {
            x: 24; y: 816; color: T.gris; tam: 20; visible: !revision.anotando
            text: "Representación de ejemplo"
        }
        Boton {
            objectName: "anotar"
            x: 478; y: 799; width: 468; height: 80
            enabled: revision.foto >= 0; visible: !revision.anotando
            text: revision.notas[revision.foto] ? "Editar incidencia" : "Registrar incidencia"; principal: true
            onClicked: {
                formulario.iniciar(revision.notas[revision.foto] || "")
                revision.anotando = true
            }
        }
        Incidencia {
            id: formulario
            x: 24; y: 506; width: 922; height: 405
            visible: revision.anotando
            numero: revision.foto + 1
            onCancelar: revision.anotando = false
            onGuardar: function(tipo,nota) { revision.guardar(tipo,nota) }
        }
    }
}
