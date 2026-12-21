# Nadir · V3. Prototipo completo de la entrega 4

Prototipo independiente para la entrega 4 de Interfaz Humano-Máquina. Estación de tierra, tema B.

## Compilación y ejecución

1. Abrir Qt Creator.
2. Seleccionar Archivo > Abrir archivo o proyecto.
3. Abrir el fichero CMakeLists.txt.
4. Seleccionar un kit de Qt 6.
5. Pulsar Configurar proyecto.
6. Pulsar Ejecutar (Ctrl+R).

## Recorrido

Carga Planta Solar Sur, duplica la plantilla, selecciona un punto y modifica su altura. Guarda la misión, comprueba el viento y los permisos en el checklist y confirma el despegue. Inicia el vuelo y alterna Manual y Automático. Usa Escenarios para acceder a las ocho escenas y variantes del checklist, la telemetría y los fallos. El histórico incluye filtros por prioridad y tipo.

La sección Revisión selecciona el perfil Inspector. Abre la instalación y elige el punto 3 para localizar el hallazgo en la vista térmica. Las otras secciones vuelven al perfil Piloto. En Histórico filtra por Crítica y abre Autonomía justa.

## Atajos

- Ctrl+1 abre Planificación. Ctrl+2 abre Vuelo. Ctrl+3 abre Histórico. Ctrl+4 abre Revisión.
- Tab y Mayús+Tab recorren los controles. Espacio activa el botón enfocado. Esc cancela la confirmación de una maniobra.
- Ctrl+E abre Escenarios. Ctrl+M cambia el modo en un vuelo normal ya iniciado.\n
## Organización



| main.cpp y CMakeLists.txt | Arranque y empaquetado de recursos. |
| Main.qml | Navegación entre perfiles y secciones, C-00. |
| Planificacion.qml y Checklist.qml | Preparación de misión y seis comprobaciones, C-01 y C-02. |
| Mapa.qml y Vuelo.qml | Plano, ruta y estados de telemetría, C-03. |
| Alarma.qml y Avisos.qml | Alarma y confirmación de maniobra, C-04 y C-05. |
| Historico.qml | Lista y ficha de eventos de solo lectura, C-06 y C-07. |
| Revision.qml, Captura.qml e Incidencia.qml | Visor e incidencias, C-08 y C-09. |
| Estilo.js, Boton.qml, Panel.qml y Texto.qml | Colores y controles reutilizables. |

El prototipo utiliza solo estados visuales y datos de muestra. No controla aeronaves, no calcula el margen de batería, no emite avisos sonoros ni escribe datos permanentes. Los componentes, estilos, configuración de compilación y arranque se generaron con ayuda de ChatGPT (OpenAI, Codex). Los elementos gráficos se dibujan en Qt Quick.
