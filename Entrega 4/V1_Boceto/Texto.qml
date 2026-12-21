import QtQuick
import "Estilo.js" as T

Text {
    property int tam: 22
    property bool fuerte: false
    color: T.tinta
    font.pixelSize: tam
    font.bold: fuerte
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    wrapMode: Text.WordWrap
}
