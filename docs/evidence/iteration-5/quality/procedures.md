# Recorridos comparables de OE1 y OE2

## Unidad y condiciones iniciales

Contar cada toque, enfoque de campo, selección, confirmación, cambio deliberado de vista o gesto. Una escritura continua cuenta uno; si es necesario pulsar primero el campo, cuenta dos. Reenviar, corregir y reordenar se cuentan. Las operaciones automáticas cuentan cero. La revisión visual sin gestos pertenece al tiempo total. Los conteos de la matriz son mínimos lógicos de las rutas descritas. Registrar aparte los gestos para alcanzar controles o resultados fuera de pantalla y las variaciones de los selectores del sistema. OE2 tiene listas largas y estos mínimos no representan todos los gestos físicos de un iPad.

Partir con el perfil y el grupo preparados, sin el recurso ni la rutina de la tarea. Usar una página destino de TD Snap Core First abierta en edición y el módulo equivalente de SCAA abierto en administración, acceso táctil, permisos concedidos y los recursos de cada biblioteca accesibles. El comparativo de la rutina usa SCAA con catálogo vacío y ARASAAC disponible. Desde la bienvenida de SCAA, acceso de administración, confirmación y entrada al módulo suman tres toques. En TD Snap, entrar a edición desde la página destino suma uno; si se parte de otra página, registrar la navegación real.

El resultado equivalente en OE1 es una imagen con etiqueta recuperable en el grupo elegido. TD Snap agrupa el botón por página y SCAA asocia el pictograma a una categoría. El contraste no evalúa portabilidad entre páginas, procedencia ni asociación a varios grupos. Para imágenes personalizadas partir del mismo PNG visible en el selector. En OE2, el resultado es un apoyo visual guardado y recuperable con los cuatro pasos prefijados, en orden y con imágenes pertinentes. Admite rótulos equivalentes, como «lavar los dientes» y «cepillar los dientes». [Guiones, precondiciones y etiquetas](tasks.json)

## Fuentes

- **TD Snap Users Manual v1.42 en-US**, 133 páginas. Versión en la p. 2. §5.4 pp. 20–21 (localizar vocabulario existente), §7.4.2 pp. 28–29 (apoyos y Mini-Schedule), §9.2 p. 36 (crear botón), §9.6.1 p. 43 (etiqueta), §9.6.5 pp. 46–48 (símbolos, búsqueda web y fototeca), §9.7 pp. 51–53 (añadir acción), §9.13 p. 72 (edición y previsualización de apoyos). Se inspeccionó visualmente la p. 47. SHA-256 de la copia: 0b7999dd2b926e6b521263b0e379a31a17c965b0b78429ce39051d6b0e11ffe8. [Manual oficial](https://download.mytobiidynavox.com/Snap/documents/TD_Snap_UsersManual_en-US.pdf)
- **TD Snap Core First Training Cards en-US**, tarjeta 9, pp. 19–20 del PDF. Documenta el cierre de edición y muestra un Mini-Schedule con cuatro filas, título y previsualización. Se inspeccionó la p. 20. [Tarjetas oficiales](https://downloads.tobiidynavox.com/Software/TD_Snap/TobiiDynavox_SnapCoreFirst_TrainingCards_en-US.pdf#page=19) · [Edición de apoyos](https://us.tobiidynavox.com/blogs/support-articles/how-do-i-edit-a-behavior-support-in-snap)
- **ARASAAC**, búsqueda desde el cuadro de texto y descarga directa desde resultados. [Tutorial 3](https://aulaabierta.arasaac.org/busqueda-de-pictogramas-cuadro-de-busqueda-arasaac) · [Tutorial 5](https://aulaabierta.arasaac.org/en/download-of-pictograms-and-pictograms-favorites-arasaac)
- **SCAA Inteligente**, versión funcional 8caa72e. [Catálogo](../../../../frontend/lib/pictograms/pictogram_screen.dart) · [Edición](../../../../frontend/lib/pictograms/pictogram_editor.dart) · [Inicio de rutina](../../../../frontend/lib/routines/routines_screen.dart) · [Editor](../../../../frontend/lib/routines/routine_editor.dart) · [Selector](../../../../frontend/lib/routines/routine_pictograms.dart)

## OE1 · Recorridos

| Condición | Interacciones enumeradas |
|---|---|
| TD Snap, símbolo P1–P4 | 1 crear botón en celda vacía, 1 abrir buscador nativo de símbolos, 1 enfocar consulta, 1 escribir, 1 elegir y 1 confirmar símbolo, 1 enfocar etiqueta y 1 escribir, 1 finalizar edición. **9**. Revisar la imagen antes de confirmar. Si la consulta ya está prellenada y muestra el resultado, esta variante puede omitir el foco y la edición de consulta (**7**). Registrar si hay que pulsar la lupa, desplazarse o enfocar solo cuando haga falta. La pestaña web es otra variante nativa. La búsqueda de vocabulario existente sirve para un objetivo distinto. |
| TD Snap, imagen P5 | 1 crear botón, 1 abrir origen de imagen, 1 escoger fototeca, 1 seleccionar el archivo visible, 1 enfocar etiqueta, 1 escribir, 1 finalizar edición. **7**. Contabilizar navegación o confirmación extra del selector si aparece. |
| SCAA, P1–P4 | 1 enfocar descripción y 1 escribir, 1 buscar, 1 revisar resultado de ARASAAC, 1 elegir categoría y 1 aprobar. **6**. En P2, «cepillo» identifica un cepillo de dientes visualmente, pero el rótulo debe cambiar al texto exigido. Foco y edición añaden **2**. |
| SCAA, imagen P5 | 1 importar, 1 elegir PNG, 1 enfocar etiqueta y 1 escribir, 1 elegir categoría, 1 aprobar. **6**. Medir navegación o confirmación adicional de Archivos al ejecutar en iPad. |
| Manual interno, ARASAAC web → SCAA, P1–P4 | Desde el catálogo: 1 cambiar al navegador preparado, 1 enfocar, 1 escribir, 1 enviar/seleccionar consulta, 1 descargar el recurso, 1 volver al catálogo y 6 de importación. **12**. Si se parte del navegador abierto en primer plano, **11**. La comparación se refiere a preparación visual, con la diferencia de que la importación queda registrada como propia y debe preservarse la atribución en el uso de imágenes descargadas. P5 usa idéntica importación y se informa aparte. |

Selecciones visuales comprobadas en ARASAAC: manzana **2462**, cepillo de dientes **2694**, mochila **2475**, pijama **2522**. La sonda también importó un PNG sintético propio (P5). Las cinco incorporaciones quedaron en la categoría indicada y fueron recuperables por API. [Consultas reales](real-proposals.json) · [Confirmaciones](api-confirmations.json)

## OE2 · Rutinas

### TD Snap

Crear botón en la página, escribir etiqueta, añadir acción Mini-Schedule, completar título, entrar por el lápiz de cada fila, definir texto e imagen, previsualizar y finalizar edición. En el recorrido especificado se identifican **al menos 17 acciones**: 1 celda, 2 de etiqueta, 1 abrir acciones, 1 elegir la acción, 2 de título, 4 lápices, como mínimo 4 para definir contenido, 1 previsualización, 1 finalizar. El ejemplo oficial muestra edición de un apoyo existente con cuatro filas. Falta comprobar en la versión instalada la configuración inicial de filas de un apoyo nuevo, las acciones dentro de cada selector, el cierre de la previsualización y los gestos. El total definitivo queda abierto. La variante que edita una plantilla ya disponible evita crear la celda y añadir la acción, a cambio de seleccionar el botón y esa acción. Su contenido previo cambia el estado inicial, por lo que queda fuera del contraste principal.

### SCAA manual

Abrir **Crear rutina** y **Crear manualmente** (2), enfocar y escribir nombre (2), agregar tres pasos al inicial (3), enfocar y escribir cuatro etiquetas (8), elegir pictograma, buscar con la etiqueta prellenada y seleccionar uno por paso (12), guardar y confirmar (2). **29** por rutina. La selección del pictograma aprueba ese paso. Las 20 asignaciones de la [selección técnica](confirmed-selections.json) estaban disponibles en la búsqueda de las etiquetas de la [confirmación](api-confirmations.json). La variante con pictogramas locales y visibles evita cuatro envíos de búsqueda (**25**), con preparación del catálogo registrada por separado. Si una consulta requiere corrección, sumar focos, ediciones, reenvíos y desplazamientos efectivamente requeridos.

### SCAA asistida

Crear rutina, enfocar descripción, escribir y generar (4). Aprobar cada preselección que se conserva (1 por paso). Guardar y confirmar (2). **10** si llegan los cuatro pasos con imágenes pertinentes. Un paso agregado cuesta seis con el término prellenado (agregar, enfocar, escribir, abrir selector, buscar, elegir), resolver una imagen ausente cuesta tres y sustituir una preselección cuesta tres en lugar de aprobarla directamente. Cada flecha del editor desplaza una posición y cuesta uno. Eliminar un paso cuesta uno. Si la propuesta falla, pasar a creación manual en la misma pantalla añade tres controles a la ruta manual directa. Las correcciones observadas se reconstruyeron en controles de Flutter y el resultado corregido se confirmó por API. [Registro de correcciones](corrections.tsv)

## Cálculo y tiempos

Usar 100 × (referencia − asistida) / referencia por caso y, con pares válidos, mediana y rango. El tiempo empírico va desde la instrucción con el estado inicial visible hasta recuperar el resultado. Incluir esperas y correcciones. Las latencias de Ollama y de la API son mediciones técnicas y quedan fuera de los cocientes de tiempo humano. Para completar pares, repetir en el mismo iPad, fijar versión y selector, alternar el orden y registrar los eventos en la [ficha de resultados](../oe-results.tsv).
