import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

// C-09. El formulario queda junto al mapa y debajo de la captura.
Item {
    id: formulario
    property int numero: 1
    property bool repetir: false
    signal cancelar()
    signal guardar(string tipo, string nota)

    function iniciar(anterior) {
        repetir = anterior.indexOf("Repetir tramo") === 0
        nota.text = anterior.split("   /   ").slice(1).join("   /   ")
    }
    Texto { y: 11; text: "Incidencia en el tramo " + formulario.numero; tam: 28; fuerte: true }
    Row {
        y: 67; spacing: 22
        Boton { objectName: "anomalia"; width: 450; text: "Anomalía térmica"; principal: !formulario.repetir; onClicked: formulario.repetir = false }
        Boton { objectName: "repetir"; width: 450; text: "Repetir tramo"; principal: formulario.repetir; onClicked: formulario.repetir = true }
    }
    Texto { y: 148; text: "Nota para el piloto"; tam: 21; fuerte: true }
    TextField {
        id: nota
        objectName: "nota"; x: 1; y: 188; width: 918; height: 67
        maximumLength: 85; font.pixelSize: 22
        placeholderText: "Describe el hallazgo en una frase"
        placeholderTextColor: T.gris; color: T.tinta; selectByMouse: true
        leftPadding: 16
        background: Panel { border.color: nota.activeFocus ? T.azul : T.linea; border.width: nota.activeFocus ? 4 : 2 }
    }
    Texto { y: 269; text: "La marca queda vinculada a esta captura durante la sesión."; tam: 19; color: T.gris }
    Boton { objectName: "cancelarNota"; y: 324; width: 304; height: 68; text: "Cancelar"; onClicked: formulario.cancelar() }
    Boton {
        objectName: "guardarNota"; x: 473; y: 324; width: 449; height: 68
        text: "Guardar incidencia"; principal: true
        onClicked: formulario.guardar(formulario.repetir ? "Repetir tramo" : "Anomalía térmica",nota.text.trim())
    }
}
