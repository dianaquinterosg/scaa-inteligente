# Cierre técnico del incremento MVP

La consolidación documenta la implementación de Iteración 5 (`d7e2b5a`), la validación integral (`8caa72e`) y la evaluación preliminar (`5a5ca8a`). El recorrido de iPad simulado se realizó sobre la versión con seguridad administrativa (`8854009`) y su ajuste visual de Recomendaciones. El SRS v0.2 conserva los requisitos y metas de referencia. La versión v0.3.0 identifica la demo publicada anterior al incremento. [SRS](SRS.md) · [Plan de iteraciones](iteration-plan.md)

## Alcance y estado por caso de uso

| Caso | Funcionalidad implementada | Evidencia y condición abierta |
|---|---|---|
| CU01 · Perfil y contexto | Alias, contexto editable y recuperable. CU03 y CU04 usan el contexto confirmado. | Regresión y persistencia por API. Configuración inicial y guardado observados en el simulador. |
| CU02 · Pictogramas | Catálogo local, ARASAAC, importación, categorías y protección de referencias. Dictado editable y adaptador de imágenes sujeto a configuración. | Búsqueda, aprobación, clasificación y filtros comprobados en el simulador. Faltan dictado y permisos reales y generación con un modelo de imagen real. |
| CU03 · Rutinas | Generación estructurada con Qwen3 4B Instruct y perfil lingüístico, asociación revisable, editor manual y confirmación explícita de pasos y recursos. | Inferencia y recuperación por API. Se observó generación asistida, aprobación y reapertura en Flutter. |
| CU04 · Recomendaciones | Propuestas de vocabulario sobre contexto guardado, búsqueda de pictogramas, revisión individual, rechazo y aprobación. | Se conserva la sonda real de tres perfiles. Se observó en el simulador la consulta, revisión e incorporación de una sugerencia. Queda la evaluación con participantes. |
| CU05 · Interfaz comunicativa | Consulta de pictogramas aprobados por categoría, visor ordenado de rutinas y etiquetas reproducibles con voz nativa. | Catálogo, filtros y visor ordenado comprobados en el simulador en vertical. Voz audible confirmada manualmente. Pendientes VoiceOver, orientación horizontal en el incremento e instalación física. |

[Estado por RF y CA](traceability.md) · [Validación integral](evidence/iteration-5/mvp-validation.md) · [Validación del simulador](evidence/visual-validation/README.md)

## Arquitectura y datos

Flutter presenta los recorridos de administración y comunicación y consume la API REST de FastAPI. Las rutas validan contratos y coordinan reglas de negocio. Los repositorios encapsulan SQLite y los adaptadores conectan Ollama, ARASAAC y el proveedor optativo de imágenes. El dictado y la síntesis se ejecutan en iOS. Ollama se ejecuta en el Mac anfitrión. La revisión humana protege las escrituras de las propuestas. El producto conserva alternativas manuales y utiliza archivos locales para almacenar imágenes.

SQLite organiza perfil, contexto, pictogramas, categorías, su tabla de relación y rutinas con pasos. Las claves, restricciones de unicidad y acciones referenciales protegen relaciones; la aplicación valida entradas, continuidad de posiciones, confirmación, procedencia y consistencia entre archivos y filas. La eliminación de un recurso en uso se bloquea y devuelve las rutinas dependientes. Las transacciones y la compensación coordinan recursos y rutinas. [Diseño de software](architecture.md) · [Diseño de datos](data-model.md) · [Despliegue implementado y objetivo](diagrams/README.md)

## Resultados de validación disponibles

| Evidencia | Resultado registrado |
|---|---|
| Regresión integral | 147 pruebas backend, 43 Flutter y análisis estático sin incidencias. Comprobación Swift y permisos en el plist aprobados. |
| Ollama y ARASAAC | Qwen3 4B Instruct Q4_K_M se ejecutó con Ollama 0.40.17 por CPU en el entorno de prueba. La propuesta de manos registró 8,287 s de inferencia y 9,082 s hasta la respuesta con asociación. |
| SQLite e imágenes | Recuperación de perfil y rutina, `integrity_check=ok`, comprobación de claves foráneas sin infracciones y HTTP 409 al intentar eliminar un pictograma usado. Los datos de la demo conservaron sus sumas. |
| Ajuste visual de Recomendaciones | 14 pruebas focalizadas de widgets aprobadas y análisis estático focalizado sin incidencias. |
| Recorrido de iPad simulado | Inicio en visualización, acceso y cierre administrativos, perfil, búsqueda, catálogo, categorías, rutina asistida y recomendaciones comprobados en los escenarios documentados. Voz audible confirmada en el recorrido. 28 PNG publicados en el [índice de evidencias](evidence/visual-validation/captures-index.md). |
| Evaluación preliminar | OE1, mediana de 33,3 % de reducción de controles frente al procedimiento de TD Snap y 50,0 % frente a la descarga e importación manual desde el catálogo, con 45,5 % en el punto inicial alternativo. OE2, mediana de 37,9 % en cuatro propuestas válidas frente al editor manual. OE3, 11 de 14 sugerencias utilizables en revisión técnica. OE4, 18 widgets focalizados; autonomía con participantes sin medir. |

[Regresión y sonda](evidence/iteration-5/mvp-validation.md) · [Evaluación preliminar](evidence/iteration-5/quality/executive-summary.md) · [Evidencias por iteración](evidence/iteration-5/README.md)

## Condiciones para el cierre de validación

1. Verificar instalación y conexión en iPad físico, dictado y permisos, VoiceOver, orientación horizontal y correspondencia audible de los controles del catálogo y el visor. La [lista de Device Hub](evidence/iteration-5/manual-check.md) conserva los escenarios observados y abiertos.
2. Habilitar un proveedor real de imágenes configurado con un modelo apropiado y comprobar pertinencia, errores, cancelación y confirmación. Registrar memoria y latencia del anfitrión, también con Ollama cargado.
3. Comprobar la [copia y restauración](operating-procedures.md#copia-y-restauración) completa en un conjunto aislado y conservar la evidencia de recuperación.
4. Evaluar OE1–OE4 con los [instrumentos vigentes](quality-evaluation.md), tiempos, dispositivos y participantes requeridos. La evaluación preliminar alimenta una evaluación comparativa posterior.

## Riesgos y evolución

La calidad semántica y la pertinencia de las imágenes aún requieren revisión explícita. Las dependencias externas pueden degradar búsquedas y el proveedor de imágenes comparte recursos del Mac con Ollama. El anfitrión y SQLite constituyen puntos únicos del despliegue actual. El [incremento de seguridad administrativa](administration-security.md) añade autenticación a la API, preservando los resultados de validación funcional anteriores. Para atender múltiples usuarios, la [arquitectura objetivo](operational-target.md) propone identidad, espacios de datos, almacenamiento y ejecución de inferencia separados, con límites y recuperación comprobables. Las [oportunidades de optimización](quality-evaluation.md#oportunidades-de-optimización) conservan los resultados desfavorables como insumo de comparación.
