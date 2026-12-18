import QtQuick
import "Estilo.js" as T

// Cuatro ejemplos preventivos. Se muestra uno por vez.
Panel {
    id: avisos
    signal cerrar()
    property int pagina: 0
    onVisibleChanged: pagina = 0
    width: 1300; height: 102
    color: T.crema; border.color: T.ocre
    Texto { x: 20; y: 12; color: T.ocre; text: "!   ADVERTENCIA     " + (avisos.pagina+1) + " / 4"; tam: 18; fuerte: true }
    Texto {
        x: 20; y: 48; width: 862; color: T.ocre; fuerte: true
        text: ["Margen de batería bajo para volver. Valora terminar el tramo.",
               "Señal de radio débil. No alejes más el dron.",
               "Dron cerca de la geovalla. Reduce la velocidad.",
               "Viento fuerte en contra. El consumo ha subido."][avisos.pagina]
    }
    Boton { objectName: "siguiente"; x: 884; y: 22; text: "Siguiente"; width: 206; onClicked: avisos.pagina = (avisos.pagina+1)%4 }
    Boton { objectName: "cerrarAvisos"; x: 1106; y: 22; text: "Cerrar"; width: 172; onClicked: avisos.cerrar() }
}
