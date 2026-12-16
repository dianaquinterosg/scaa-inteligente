# Instrumentos de evaluación OE1–OE4

Las metas se conservan según el [SRS v0.2](SRS.md). Los resultados se registran con el [formato de captura](evidence/iteration-5/oe-results.tsv) y se vinculan al commit, entorno y configuración evaluados. Las mediciones con participantes están pendientes.

## Protocolo común

1. Usar iPad con el mismo tamaño de pantalla, versión del producto, conectividad y configuración Ollama para todas las sesiones comparables. Registrar dispositivo, orientación, versión, modelo, perfil y latencia de servicios. Registrar si el modelo comienza cargado o frío y conservar esa condición dentro de cada par.
2. Preparar un perfil sintético, un SQLite por ejecución y un conjunto de imágenes con licencia. Definir las imágenes y acciones esenciales antes de capturar resultados. Mantener equivalencia de dificultad con tareas A/B equivalentes y alternar el orden de condición y tareas entre participantes. Hacer una práctica neutral fuera de las tareas medidas.
3. Leer las instrucciones de cada tarea sin sugerir rutas. Medir desde la señal de inicio con la tarea visible hasta la comprobación del resultado. Contar un toque, gesto, envío o confirmación como una interacción deliberada. Contar la escritura continua en un campo como una interacción de edición, incluyendo cada reanudación después de abandonar el campo. Incluir correcciones y repeticiones. Registrar por separado asistencia, fallos técnicos e interrupciones.
4. Usar identificadores seudónimos y registrar versión de los instrumentos, consentimiento y tamaño de muestra fuera de los datos funcionales. Conservar intentos fallidos, invalidar solo interrupciones técnicas conforme al protocolo y reportar exclusiones y repeticiones. No convertir ausencia de evidencia en aprobación.

## OE1 · Incorporación de pictogramas

- **Tareas:** incorporar una imagen de una acción concreta con etiqueta y categoría. Usar dos conceptos equivalentes, por ejemplo «lavar las manos» y «secar las manos». Comprobar imagen, etiqueta, categoría y posibilidad de recuperación.
- **Referencia:** buscar en ARASAAC desde el navegador, descargar o compartir el archivo e importarlo y aprobarlo en el catálogo. **SCAA:** usar búsqueda integrada y aprobar el pictograma en el catálogo. Partir con los conceptos ausentes en la base y usar el mismo origen de imágenes en ambas condiciones.
- Registrar tiempo transcurrido, número de interacciones, éxito y causa de fallo por intento. Para cada dimensión calcular por par válido `100 × (referencia − asistido) / referencia`. Si la medición de referencia es cero o el par es incompleto, registrarlo y excluirlo de la reducción. Reportar mediana de reducciones por dimensión, rango, tamaño efectivo y fallos por condición. **Meta:** mediana ≥50 % en tiempo y también en interacciones, con resultados verificados.

## OE2 · Creación de rutinas

- **Tareas:** crear y guardar una rutina de higiene representable con varios pasos. Los conjuntos A/B deben tener número similar de acciones esenciales y pictogramas disponibles equivalentes. La lista de acciones admite variaciones de orden que preserven las dependencias.
- **Referencia:** usar el editor manual de CU03. **SCAA:** generar una propuesta, corregirla, completar selecciones y confirmar. Mantener el catálogo inicial equivalente y contar el tiempo de espera del modelo, las revisiones y los cambios. Comprobar acciones esenciales, orden lógico, pictogramas pertinentes y guardado. Registrar también correcciones semánticas y visuales.
- Usar la fórmula pareada, exclusiones y resumen de OE1. **Meta:** mediana ≥50 % en tiempo y también en interacciones, con rutinas verificadas.

## OE3 · Pertinencia de recomendaciones

- **Tareas:** registrar perfiles sintéticos con intereses, actividades y rutinas diferentes, confirmar el catálogo inicial y solicitar recomendaciones con la misma configuración. Revisar cada sugerencia mostrada en relación con el contexto autorizado. Aislar un perfil sin contexto como escenario funcional.
- Dos revisores pueden evaluar cada propuesta con la misma ficha antes de consignar el resultado consensuado. Clasificar como pertinente cuando la etiqueta corresponda a una acción u objeto utilizable en el contexto, el pictograma la represente y el recurso aporte vocabulario nuevo. Registrar desacuerdos, motivos, propuestas rechazadas, perfiles sin resultados y fallas de servicios. La aprobación en la interfaz se registra aparte.
- Calcular `100 × sugerencias pertinentes / sugerencias mostradas`, incluyendo las dudosas en el denominador. Si el denominador es cero, reportar indicador indeterminado y detallar la disponibilidad. **Meta:** ≥70 % de pertinencia de sugerencias evaluadas.

## OE4 · Uso sin asistencia

- **Tareas:** elegir categoría, localizar y reproducir pictograma, abrir rutina y reproducir un paso. Para quien administra, utilizar un recorrido equivalente con acceso deliberado, revisión individual y regreso a visualización. Definir por tarea el estado inicial, el resultado observable y los límites de intervención antes de medir. Permitir las ayudas de accesibilidad habituales registradas en la sesión.
- Una tarea cuenta como resultado positivo si se completa conforme al esperado sin sugerencias del facilitador. Cuando la persona pida ayuda o requiera intervención, registrar la asistencia y su tipo, aunque pueda terminar. Distinguir fallo de interacción, abandono e interrupción técnica. Excluir interrupciones técnicas invalidadas e informar su número.
- Calcular `100 × tareas completadas sin asistencia / tareas válidamente intentadas` y desglosar por perfil, tarea y orientación. **Meta:** ≥80 % de tareas completadas sin asistencia.

Registrar duración como métrica de tarea, junto con todas las observaciones que expliquen diferencias. Las pruebas automatizadas del producto verifican comportamiento y estructura. Esta evaluación mide resultados con personas y tareas comparables.

## Evaluación preliminar del incremento funcional

La [evaluación cuantitativa](evidence/iteration-5/quality/README.md) conserva los objetivos y añade un contraste externo mediante rutas nativas de TD Snap v1.42. Los recorridos internos del instrumento se informan por separado. La [matriz por escenario](evidence/iteration-5/quality/comparison.tsv) distingue análisis lógico, evidencia real de API, tiempos técnicos y casos excluidos. El [resumen ejecutivo](evidence/iteration-5/quality/executive-summary.md) recoge los resultados y condiciones de interpretación.

Para completar la medición, usar el [protocolo de recorridos](evidence/iteration-5/quality/procedures.md), la ficha general y las [tareas OE4](evidence/iteration-5/quality/oe4-tasks.md). Mantener la mediana y el rango de reducciones pareadas por dimensión. La validez de interfaz, la clasificación técnica de recomendaciones y las latencias del backend complementan la evaluación con personas.

## Oportunidades de optimización

| Objetivo | Oportunidad | Comparación propuesta |
|---|---|---|
| OE1 | Simplificar el paso entre búsqueda, vista previa y confirmación al incorporar y clasificar pictogramas. | Interacciones y tiempo desde el mismo punto inicial, incluidas correcciones y recuperación. |
| OE2 | Mejorar la semántica, la selección inicial de pictogramas y el retorno al editor manual ante fallos. | Acciones esenciales, orden, sustituciones, pasos editados y recorrido completo de la alternativa manual. |
| OE3 | Mejorar la pertinencia de sugerencias ambiguas para el contexto confirmado. | Acuerdo por sugerencia en una evaluación con participantes, conservando descartes y perfiles sin resultados. |
| OE4 | Localizar controles que requieran ayuda, incluidas alternativas ante fallos y navegación asistida. | Finalización autónoma, ayuda solicitada y errores por tarea según el protocolo. |

Los ensayos futuros conservan las metas y los instrumentos del SRS. [Resumen preliminar](evidence/iteration-5/quality/executive-summary.md) · [Datos comparativos](evidence/iteration-5/quality/comparison.tsv)
