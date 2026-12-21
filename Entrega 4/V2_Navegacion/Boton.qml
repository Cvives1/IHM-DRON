import QtQuick
import QtQuick.Controls.Basic
import "Estilo.js" as T

Button {
    id: b
    property bool principal: false
    property bool peligro: false
    property int tam: 21
    property color acento: peligro ? T.rojo : T.azul
    implicitWidth: Math.max(64, rotulo.implicitWidth + 40)
    implicitHeight: 58
    horizontalPadding: 12
    verticalPadding: 4
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    contentItem: Texto {
        id: rotulo
        text: b.text
        tam: b.tam
        fuerte: true
        color: !b.enabled ? "#53616c" : b.principal || b.down ? "white" : b.acento
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.NoWrap
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 15
    }
    background: Rectangle {
        radius: T.radio
        color: !b.enabled ? "#e4e9ec" : b.down ? T.tinta : b.principal ? b.acento :
               b.hovered ? (b.peligro ? T.rosa : T.suave) : "white"
        border.width: b.hovered ? 3 : 2
        border.color: b.enabled ? b.acento : T.linea
        Rectangle {
            visible: b.visualFocus
            anchors.fill: parent
            anchors.margins: -4
            radius: T.radio + 2
            color: "transparent"
            border.width: 3
            border.color: T.tinta
        }
    }
}
