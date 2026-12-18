# Nadir · V3. Prototipo completo de la entrega 4

Prototipo independiente para la entrega 4 de Interfaz Humano-Máquina. Estación de tierra, tema B.

## Cómo abrirlo en un ordenador del laboratorio

1. Abre Qt Creator, elige Archivo → Abrir archivo o proyecto y selecciona el CMakeLists.txt de esta misma carpeta.
2. Elige un kit Desktop Qt 6 con Qt Quick, Qt Quick Controls, compilador C++17 y CMake 3.16 o superior. Usa una carpeta de compilación vacía propia de esta versión.
3. Pulsa Configurar proyecto y después Ctrl+R. F11 alterna la pantalla completa. El diseño de referencia es de 1920 × 1080.

Si se indica que falta Qt6Config.cmake, revisa que hayas seleccionado un kit de Qt 6 y no uno con el compilador solo. Si cambias de versión y CMake recuerda otra ruta, selecciona una carpeta de compilación nueva.

## Alternativa por terminal

Desde el terminal del kit de Qt 6, sitúate en esta carpeta. El kit debe estar en el PATH y CMake debe conocer el prefijo de instalación de Qt.

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
```

En Linux con el generador Makefiles o Ninja, ejecuta `./build/EstacionIHM`. En Windows con MinGW o Ninja, abre `build\EstacionIHM.exe` desde el terminal del kit. Con el generador de Visual Studio, el ejecutable está normalmente en `build\Release\EstacionIHM.exe`. Si usas Qt Creator, basta con Ctrl+R.

## Recorrido

Carga Planta Solar Sur, duplica la plantilla, selecciona un punto y modifica su altura. Guarda la misión, comprueba el viento y los permisos en el checklist y confirma el despegue. Inicia el vuelo y alterna Manual y Automático. Usa Escenarios para acceder a las ocho escenas y variantes del checklist, la telemetría y los fallos. El histórico incluye filtros por prioridad y tipo.

La sección Revisión selecciona el perfil Inspector. Abre la instalación y elige el punto 3 para localizar el hallazgo en la vista térmica. Las otras secciones vuelven al perfil Piloto. En Histórico filtra por Crítica y abre Autonomía justa.

## Atajos

- Ctrl+1 abre Planificación. Ctrl+2 abre Vuelo. Ctrl+3 abre Histórico. Ctrl+4 abre Revisión.
- Tab y Mayús+Tab recorren los controles. Espacio activa el botón enfocado. Esc cancela la confirmación de una maniobra.
- Ctrl+E abre Escenarios. Ctrl+M cambia el modo en un vuelo normal ya iniciado.\n
## Organización

| Componente | Responsabilidad |
| --- | --- |
| main.cpp y CMakeLists.txt | Arranque y empaquetado de recursos. |
| Main.qml | Navegación entre perfiles y secciones, C-00. |
| Planificacion.qml y Checklist.qml | Preparación de misión y seis comprobaciones, C-01 y C-02. |
| Mapa.qml y Vuelo.qml | Plano, ruta y estados de telemetría, C-03. |
| Alarma.qml y Avisos.qml | Alarma y confirmación de maniobra, C-04 y C-05. |
| Historico.qml | Lista y ficha de eventos de solo lectura, C-06 y C-07. |
| Revision.qml, Captura.qml e Incidencia.qml | Visor e incidencias, C-08 y C-09. |
| Estilo.js, Boton.qml, Panel.qml y Texto.qml | Colores y controles reutilizables. |

El prototipo utiliza solo estados visuales y datos de muestra. No controla aeronaves, no calcula el margen de batería, no emite avisos sonoros ni escribe datos permanentes. Los componentes, estilos, configuración de compilación y arranque se generaron con ayuda de ChatGPT (OpenAI, Codex). Los elementos gráficos se dibujan en Qt Quick.
