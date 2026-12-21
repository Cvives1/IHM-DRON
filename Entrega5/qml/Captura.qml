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
    Rectangle {
        anchors.fill: parent
        color: imagen.termica ? "#190c38" : "#bdb79f"
        scale: imagen.amplia ? 1.94 : 1
        Item {
            anchors.centerIn: parent
            width: parent.width * 1.22
            height: parent.height * 1.5
            rotation: -7
            Repeater {
                model: 15
                Rectangle {
                    width: parent.width / 5 - 9
                    height: parent.height / 3 - 14
                    x: (index % 5) * (width + 9)
                    y: Math.floor(index / 5) * (height + 14)
                    border.width: 4
                    border.color: imagen.termica ? "#b73470" : "#e2e8eb"
                    color: imagen.termica ? (index % 2 ? "#71205f" : "#551758") : (index % 2 ? "#24436b" : "#173957")
                    Repeater {
                        model: 7
                        Rectangle {
                            x: (index + 1) * parent.width / 8
                            width: 1
                            height: parent.height
                            color: imagen.termica ? "#aa306d" : "#7896ae"
                        }
                    }
                    Repeater {
                        model: 4
                        Rectangle {
                            y: (index + 1) * parent.height / 5
                            height: 2
                            width: parent.width
                            color: imagen.termica ? "#aa306d" : "#7896ae"
                        }
                    }
                    Rectangle {
                        visible: index === 7 && imagen.tramo === 2 && imagen.termica
                        x: parent.width * .50
                        y: parent.height * .21
                        width: parent.width * .25
                        height: parent.height * .38
                        radius: 5
                        color: "#ff9f21"
                        border.color: "#ff4c11"
                        border.width: 5
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width * .52
                            height: parent.height * .68
                            radius: 4
                            color: "#fff899"
                        }
                    }
                }
            }
        }
    }
    Panel {
        x: 16
        y: 16
        width: 340
        height: 48
        Texto {
            anchors.centerIn: parent
            text: (imagen.termica ? "TÉRMICA" : "RGB") + "    /    TRAMO " + (imagen.tramo < 9 ? "0" : "") + (imagen.tramo + 1)
            tam: 19
            fuerte: true
        }
    }
}
