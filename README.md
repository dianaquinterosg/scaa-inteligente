# SCAA Inteligente — MVP

**Proyecto:** Sistema inteligente para la personalización asistida de Sistemas de Comunicación Aumentativa y Alternativa mediante inteligencia artificial.

**Estado en main:** MVP con seguridad administrativa. **Versión etiquetada de la demo:** [v0.3.0](docs/releases/v0.3.0.md). **Línea base de requisitos:** v0.2.

La v0.2 es la primera línea base documental publicada en Git, consolidada tras revisiones locales que incluyeron una versión de trabajo v0.1.

## Problema y propuesta

La personalización de recursos de comunicación aumentativa y alternativa puede requerir búsquedas, importación de imágenes, organización manual y construcción de secuencias de varios pasos. Este proyecto plantea un prototipo para que familiares, cuidadores y profesionales administren pictogramas y rutinas mediante una interfaz guiada, búsqueda de recursos estandarizados y generación asistida de propuestas de rutinas, siempre bajo control humano.

## Alcance

**Alcance del primer incremento (tres de los cinco casos de uso):**
- **CU01:** configurar un perfil y su contexto.
- **CU02:** buscar/reutilizar pictogramas, consultar ARASAAC, importar imágenes propias, validar, categorizar y administrar los recursos.
- **CU03:** describir una rutina, generar pasos con IA local, preseleccionar pictogramas y revisar/guardar una rutina visual completa.

**Incremento de Iteración 5:**
- **CU04:** sugerencias de vocabulario a partir del contexto confirmado. La persona administradora revisa, acepta o rechaza cada propuesta.
- **CU05:** catálogo y visor de rutinas aprobadas con reproducción de etiquetas mediante la voz del dispositivo.
- **CU02:** dictado editable para búsqueda, reutilizado en la creación de rutinas. Está disponible cuando iOS puede transcribir en el dispositivo.
- **RF02.3:** adaptador configurado bajo demanda para propuestas de imagen generadas en el equipo anfitrión. La comprobación con un modelo real queda pendiente.

La equivalencia «3 de 5 casos de uso = 60 %» identifica el alcance planificado del incremento. La cobertura real se verifica por requisito y criterio de aceptación con las pruebas registradas.

## Arquitectura

Flutter (cliente) → FastAPI (API REST y reglas de negocio) → SQLite y archivos locales; FastAPI integra ARASAAC (servicio externo) y Ollama para generar propuestas de CU03 y CU04. Los servicios de voz se ejecutan en iOS. «IA local» significa inferencia en el equipo que ejecuta el backend, **no necesariamente en el iPad**; un dispositivo físico necesita acceso de red al backend.

## Documentación

- [Seguridad administrativa y separación de accesos](docs/administration-security.md)
- [Especificación de requisitos (SRS)](docs/SRS.md)
- [Casos de uso](docs/use-cases.md)
- [Catálogo de diagramas editables y SVG](docs/diagrams/README.md)
- [Diagrama UML de casos de uso](docs/diagrams/rendered/use-cases.svg)
- [Secuencia UML de CU03](docs/diagrams/cu03-sequence.puml)
- [Diseño de software y arquitectura implementada](docs/architecture.md)
- [Contexto del sistema](docs/diagrams/system-context.puml)
- [Arquitectura operacional objetivo](docs/operational-target.md)
- [Instrumentos de evaluación OE1–OE4](docs/quality-evaluation.md)
- [Evidencias de Iteración 5](docs/evidence/iteration-5/README.md)
- [Verificación integral](docs/evidence/iteration-5/mvp-validation.md)
- [Validación del simulador e índice visual](docs/evidence/visual-validation/README.md)
- [Modelo de datos](docs/data-model.md)
- [Plan inicial de iteraciones](docs/iteration-plan.md)
- [Decisiones y cambios](docs/decisions.md)
- [Matriz de trazabilidad](docs/traceability.md)
- [Plan de pruebas y evidencias](docs/test-plan.md)
- [Manual de usuario](docs/user-guide.md)
- [Manual de instalación y ejecución](docs/development-setup.md#instalación-reproducible-del-incremento)
- [Manual de monitorización y mantenimiento](docs/monitoring-maintenance.md)
- [Procedimientos operativos](docs/operating-procedures.md)
- [Instalación y ejecución de la demo v0.3.0](docs/development-setup.md#demo-v030-en-el-simulador-de-ipad)
- [Cierre técnico del incremento](docs/technical-closure.md)
- [Registro de implementación](docs/evidence/iteration-0/implementation-log.md)
- [Registro de cambios documentales](CHANGELOG.md)

## Estado de implementación

La validación del MVP registró generación real de recomendaciones y rutinas con Qwen3 4B Instruct por CPU, ARASAAC real y recuperación desde SQLite. El recorrido en iPad simulado comprobó acceso administrativo, perfil, pictogramas, rutinas y recomendaciones. La voz audible fue confirmada durante el recorrido. Quedan dictado real, VoiceOver, iPad físico, generación con un modelo de imágenes y mediciones con participantes. La evaluación de OE1–OE4 es preliminar. [Validación visual](docs/evidence/visual-validation/README.md) [Estado por requisito y evidencias](docs/evidence/iteration-5/mvp-validation.md)


La Iteración 4 incorpora la bienvenida y los modos de visualización y administración, la consulta de pictogramas, el visor horizontal de rutinas, y el detalle de dependencias al intentar eliminar un pictograma. La demo utiliza Qwen3 4B Instruct con el perfil `linguistic`, que propone de tres a cinco pasos con revisión humana.

La regresión de la demo v0.3.0 aprobó **135 pruebas de backend y 36 de Flutter**. `flutter analyze` quedó sin incidencias y la persona usuaria aprobó la validación final en Device Hub. La instalación en iPad físico sigue pendiente. [Evidencias de Iteración 4](docs/evidence/iteration-4/README.md)

## Prioridades de implementación

- **P0 (flujo demostrable):** requisitos y criterios indispensables para ejecutar CU01, incorporación real de pictogramas con CU02 (incluye categorías N:M básicas) y generación/validación de una rutina con IA real y preselección editable en CU03.
- **P1 (complementos comprometidos):** administración avanzada, manejo de dependencias, recuperación y errores adicionales. Forman parte de la especificación; si no se terminan, **el caso de uso se declara parcial**, no completo.
- **P2:** prioridades de la línea base posteriores al primer incremento, entre ellas generación de imágenes por IA, CU04, CU05 integral y voz. Consulta el estado actual por criterio en la matriz.

La matriz de prioridad y aceptación está en [casos de uso](docs/use-cases.md) y el [plan de iteraciones](docs/iteration-plan.md). P0 indica prioridad de implementación. La cobertura se determina con la matriz de trazabilidad y los resultados de las pruebas de P0 y P1.

La [referencia visual SCAA](docs/design/README.md) documenta los mockups y su adaptación a CU01 en tablet.

El [registro de Iteración 2](docs/evidence/iteration-2/README.md) reúne el diseño, las pruebas y el recorrido confirmado de CU02 en el simulador de iPad.

El [registro de Iteración 3](docs/evidence/iteration-3/README.md) documenta CU03 y sus verificaciones.
