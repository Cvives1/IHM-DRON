cmake_minimum_required(VERSION 3.16)
project(EstacionIHM LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2)

qt_add_executable(EstacionIHM main.cpp)
qt_add_resources(EstacionIHM "prototipo"
    PREFIX "/"
    FILES
        Alarma.qml
        Avisos.qml
        Boton.qml
        Captura.qml
        Checklist.qml
        Estilo.js
        Historico.qml
        Incidencia.qml
        Main.qml
        Mapa.qml
        Panel.qml
        Planificacion.qml
        Revision.qml
        Texto.qml
        Vuelo.qml
)
target_link_libraries(EstacionIHM PRIVATE Qt6::Quick Qt6::QuickControls2)
