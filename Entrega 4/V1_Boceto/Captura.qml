import QtQuick
import "Estilo.js" as T

// Dibujo original de un conjunto de módulos fotovoltaicos.
// El punto caliente de ejemplo está en el tramo 3.
Rectangle {
    id: imagen
    property bool termica: false
    property int tramo: 0
    property bool amplia: false
    clip: true
    color: T.fondo
    Texto {
        anchors.centerIn: parent
        text: (imagen.termica ? "Imagen térmica" : "Imagen RGB") + "   /   " + (imagen.tramo+1) +
              (imagen.termica && imagen.tramo === 2 ? "\nPunto caliente en el panel central" : "")
        horizontalAlignment: Text.AlignHCenter; tam: 28
    }
}
