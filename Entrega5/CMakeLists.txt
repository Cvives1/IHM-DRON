cmake_minimum_required(VERSION 3.16)
project(Nadir LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
if(MSVC)
    add_compile_options(/utf-8)
endif()
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Widgets)
set(LOGICA
    src/fuentedron.h src/simuladorlocal.cpp src/simuladorlocal.h
    src/estacion.cpp src/estacion.h src/almacen.cpp src/almacen.h
    src/alarmas.cpp src/alarmas.h)
add_library(nucleo STATIC ${LOGICA})
target_include_directories(nucleo PUBLIC src)
target_link_libraries(nucleo PUBLIC Qt6::Core)
set(VISTAS
    qml/Main.qml qml/Planificacion.qml qml/Checklist.qml qml/Vuelo.qml
    qml/Alarma.qml qml/Mapa.qml qml/Historico.qml qml/Revision.qml
    qml/Captura.qml qml/Boton.qml qml/Texto.qml qml/Panel.qml qml/Estilo.js)
qt_add_executable(Nadir src/main.cpp)
qt_add_resources(Nadir "estacion" PREFIX "/" FILES ${VISTAS})
target_link_libraries(Nadir PRIVATE nucleo Qt6::Quick Qt6::QuickControls2 Qt6::Widgets)
option(PRUEBAS "Compilar también las pruebas locales" OFF)
if(PRUEBAS)
    enable_testing()
    add_executable(pruebas_nadir pruebas/comprobar.cpp)
    target_link_libraries(pruebas_nadir PRIVATE nucleo)
    add_test(NAME estaciones COMMAND pruebas_nadir)
endif()
