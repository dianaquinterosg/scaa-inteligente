# Matriz de trazabilidad — requisitos v0.2 e implementación

**Línea base:** SRS v0.2. **Incremento liberado:** v0.3.0. CU01–CU03 cuentan con evidencia automatizada y validación final en Device Hub aprobada por la persona usuaria. Los refinamientos de la Iteración 4 incluyen RF-I4.1–RF-I4.6 y CA-I4.1–CA-I4.8. La demo aplica el perfil `linguistic`, con revisión humana de propuestas. [Cierre y regresión](evidence/iteration-4/README.md)

| Requisito | CU | CA vinculados | Prioridad | Componente implementado o planificado | Verificación prevista o ejecutada | Estado y evidencia vinculada |
|---|---|---|---|---|---|---|
| RF01.1 | CU01 | CA01.1–CA01.3, CA01.8 | P0 | `ProfileGate`, `ProfileEditor`, `ProfileApi`; `ProfileRepository` | API, widgets y HTTP real; recuperación tras reiniciar | [Pruebas aprobadas](evidence/iteration-1/cu01/acceptance.json); aprobación visual y funcional en iPad reportada; API `89647a9`, Flutter `f81d180` |
| RF01.2 | CU01 | CA01.10 | P0 | `ProfileRepository.load`, estado confirmado de `ProfileGate` | Borrador/cancelación sin persistencia; solo contexto confirmado disponible | [Exposición de contexto probada](evidence/iteration-1/cu01/acceptance.json); consumo del contexto persistido probado en CU03 · [I3](evidence/iteration-3/results.md) |
| RF01.3 | CU01 | CA01.4–CA01.7, CA01.9 | P0 | `ProfilePayload`, validadores de `ProfileEditor`, transacción de `ProfileRepository.save` | Entradas, límites, duplicados y rollback real SQLite | [Pruebas aprobadas](evidence/iteration-1/cu01/acceptance.json); API `89647a9`, Flutter `f81d180` |
| RF02.1 | CU02 | CA02.1 | P0 | `PictogramScreen`, `Catalog.list` | Búsqueda textual en UI/API | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.2 | CU02 | CA02.2–CA02.3, CA02.10 | P0 | `Catalog`, `ArasaacClient`, `PictogramScreen` | Local primero; ARASAAC real y mock/error | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.3 | CU02 | CA02.21–CA02.22 | P2 | `LocalImageGenerator`, `PictogramEditor`, migración 004 | Adaptador HTTP y widgets | Pruebas controladas. Generación real y pertinencia visual pendientes |
| RF02.10 | CU02 | CA02.20 | P2 | `DictationButton`, `Dictation` iOS | Widgets y API nativa | Widget verificado. Dispositivo pendiente |
| RF02.4 | CU02 | CA02.5–CA02.6 | P0 | `choosePictogramFile`, `image_format` | Archivo válido, inválido y tamaño máximo | Aprobado automáticamente. Importación de un PNG desde Archivos confirmada por la persona usuaria · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.5 | CU02 | CA02.4, CA02.7 | P0 | `PictogramEditor`, `PictogramApproval` | No guardar sin confirmación; etiqueta editable | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.6 | CU02 | CA02.8–CA02.9 | P0 | `Catalog`, archivos locales | Persistencia y no duplicado ARASAAC | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.6 (eliminación) | CU02 | CA02.11–CA02.12 | P1 | `Catalog.delete`, FK restrictiva | Eliminación protegida por dependencia | CA02.11 aprobado. CA02.12 verificado con una rutina real, I3-HTTP-CA02.12 · [Iteración 3](evidence/iteration-3/results.md) |
| RF02.7 (crear) | CU02 | CA02.13–CA02.14 | P0 | `CategoryScreen`, `Catalog.save_category` | Categoría válida y duplicados | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.7 (editar/borrar) | CU02 | CA02.15, CA02.18 | P1 | `CategoryScreen`, `Catalog` | Renombrar y borrar preservando pictogramas | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.8 | CU02 | CA02.16, CA02.19 | P0 | Tabla `pictogram_category`, `Catalog._assign` | N:M y persistencia asociaciones | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF02.9 | CU02 | CA02.17 | P0 | `PictogramScreen`, `Catalog.list` | Filtro por categoría | Aprobado automáticamente · [Iteración 2](evidence/iteration-2/results.md) |
| RF03.1 | CU03 | CA03.1 | P0 | `RoutinesScreen`, `ProposalInput` | Descripción escrita válida | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.2 | CU03 | CA03.2–CA03.3 | P0 | `OllamaGenerator`, `GeneratedRoutine`, `GeneratedStep` | 3 salidas JSON IA real + esquema válido | Tres respuestas estructuradas reales. Calidad semántica provisional · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.3 | CU03 | CA03.4–CA03.5, CA03.15 | P0 | `associate`, `Catalog`, `ArasaacClient` | Reglas de ranking, preselección provisional | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.4 | CU03 | CA03.7, CA03.14 | P0 | `RoutineEditor`, `ApprovedStep` | Agregar, modificar, ordenar, repetir | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.5 | CU03 | CA03.6, CA03.13 | P0 | `RoutinePictograms`, `PictogramScreen` | Reemplazo y resolución de paso pendiente | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.6 | CU03 | CA03.8–CA03.9, CA03.13, CA03.15 | P0 | `RoutineApproval`, `RoutineRepository.save` | Confirmación, rollback y recuperación | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.7 | CU03 | CA03.10, CA03.12 | P1 | `RoutineRepository`, `RoutinesScreen` | Editar, borrar, conservar imágenes | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF03.8 | CU03 | CA03.11 | P1 | `routine_api.propose`, editor manual de `RoutinesScreen` | IA indisponible → edición manual | Pruebas automáticas aprobadas. Escenarios manuales aprobados según la persona usuaria · [Iteración 3](evidence/iteration-3/results.md) |
| RF04.1–RF04.3 | CU04 | CA04.1–CA04.3 | P2 | `recommendations.recommend`, `RecommendationsScreen`, `PictogramEditor` | API, widgets, ARASAAC real con vocabulario fijo | Regresión y sonda real por CPU con ARASAAC. En simulador se observaron sugerencias, revisión, aprobación e incorporación. Faltan escenarios manuales alternativos y evaluación formal de OE3. [Validación](evidence/iteration-5/mvp-validation.md) |
| RF05.1–RF05.2 | CU05 | CA05.1–CA05.2, CA-I4.2–CA-I4.3 | P2 | `PictogramScreen`, `RoutineViewer`, `SpeakLabel`, `SpeechOutput` | Widgets y API nativa | Catálogo, filtros y visor verificados en iPad simulado en vertical. Voz audible confirmada en el recorrido. Pendientes VoiceOver, orientación horizontal en este incremento e iPad físico. [Registro](evidence/visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado) |

## Refinamientos de la Iteración 4

| Requisito | CU / CA | Código | Prueba |
|---|---|---|---|
| RF-I4.1 | CU01–CU03 / CA-I4.1–CA-I4.3 | `ProfileGate`, `ScaaModeBanner`, `PictogramScreen`, `RoutinesScreen` | I4-01, I4-02 · I4-M01–I4-M07 |
| RF-I4.2 | CU02, CU05 parcial / CA-I4.2 | `PictogramScreen`, `Catalog.list` | I4-02 · I4-M02, I4-M03, I4-M06, I4-M07 |
| RF-I4.3 | CU03, CU05 parcial / CA-I4.3 | `RoutinesScreen`, `RoutineViewer`, `RoutineEditor` | I4-03 · I4-M07–I4-M13 |
| RF-I4.4 | CU02–CU03 / CA-I4.4–CA-I4.5 | `Catalog.delete`, `CatalogApi.delete`, `PictogramEditor`, FK de `routine_step` | I4-04, I4-05 · I4-M14–I4-M16 · `0849ffb` |

Los resultados y commits funcionales se mantienen en las [evidencias de Iteración 4](evidence/iteration-4/README.md).

## Evidencia técnica previa a la implementación funcional

| Referencia | Código real | Evidencia | Límite |
|---|---|---|---|
| Preparación de persistencia | `backend/scaa_backend/database.py:Database`, `backend/tests/test_bootstrap.py` | [Resultados de la base técnica](evidence/iteration-0/test-results.md) | Conexiones, rollback y entornos; no verifica persistencia de perfiles, pictogramas ni rutinas |
| RF02.2 / CA02.3 | `backend/scripts/probe_integrations.py:probe_arasaac` | [Consulta e imagen reales](evidence/iteration-0/integrations/bootstrap-integrations.json) | Viabilidad externa en Iteración 0; integración real registrada en Iteración 2 |
| RF03.2 / CA03.2–CA03.3 | `backend/scripts/probe_integrations.py:probe_ollama` | [Tres propuestas reales](evidence/iteration-0/integrations/bootstrap-integrations.json) | JSON y orden verificados en la sonda inicial. Integración de CU03 y calidad provisional documentadas en Iteración 3 |
| Conectividad del cliente | `frontend/lib/backend_client.dart:BackendClient.check`, `backend/scaa_backend/main.py:create_app` | [Petición real desde Dart](evidence/iteration-0/flutter/bootstrap-dart-backend-http.log) | Endpoint técnico de salud; no es T16 ni el recorrido de los casos de uso |

Las sondas de Iteración 0 no equivalen a completar los RF de CU02/CU03. CU01 tiene [cobertura específica por criterio](evidence/iteration-1/cu01/acceptance.json), [código y pruebas](evidence/iteration-1/README.md); la aprobación manual consta en el [registro de CU01](evidence/iteration-1/manual-check.md). Los commits funcionales se enumeran en el índice de Iteración 1.

## Procedimiento de trazabilidad de cambios

Por cada subrequisito implementado, registrar **ruta y símbolo reales** (`archivo:función/clase`), ID de test, resultado, enlace/captura, commit SHA y versión/tag verificados. Si se modifica un RF, actualizar CU y test asociado antes de aceptar el cambio. Evitar registrar paths inventados como si fuesen reales.

**Ejemplo ilustrativo (NO realizado):** `RF03.3 → CU03 → CA03.4/03.5 → AssociationService → test de empate local / candidato externo → evidencia pytest → SHA → tag`.

## Trazabilidad de indicadores

- **OE1:** tiempo y número de interacciones en incorporación manual vs. CU02; meta ≥50 % de reducción.
- **OE2:** tiempo y número de interacciones en rutina manual vs. CU03; meta ≥50 % de reducción.
- **OE3:** recomendaciones pertinentes ≥70 % cuando se implemente CU04.
- **OE4:** tareas completadas sin asistencia ≥80 % con evaluación de usabilidad.

Estos umbrales son **metas, no resultados**. No afirmar mejora cuantitativa sin protocolo, muestra y evidencia.

Para RF01.1–RF01.3 / CA01.1–CA01.10, la [regresión de CU01 con el diseño SCAA](evidence/iteration-1/visual.md) vincula el tema `6eb2d40` y las pantallas `bca2e58` con los mismos casos de aceptación. La persona usuaria aprobó el aspecto visual en el simulador de iPad. Los escenarios funcionales manuales constan como aprobados en el [registro de CU01](evidence/iteration-1/manual-check.md). La exclusión de un borrador y el uso del contexto confirmado por CU03 se probaron a través del contrato de generación.

## Ensayo lingüístico de CU03

| Requisito | Criterio | Componente | Evidencia |
|---|---|---|---|
| RF-I4.5 | CA-I4.6 | `LinguisticStep`, `LinguisticGeneratedRoutine`, `OllamaGenerator`, `RoutineApproval` | `test_linguistic_generation.py` y regresión de creación y edición de doce pasos |
| RF-I4.6 | CA-I4.7 | `routine_api.propose`, `routine_association.associate`, `ArasaacClient.search` | Prueba HTTP controlada de consulta exacta, candidatos, aprobación y deduplicación |
| RF-I4.5–RF-I4.6 | CA-I4.8 | Sonda de propuesta con Ollama y ARASAAC reales | [Regla de candidatos y latencias](evidence/iteration-4/routine-label-fallback.md). Validación final en Device Hub aprobada según la persona usuaria |

La [regresión del rango 3–5 y revisión de candidatos](evidence/iteration-4/routine-label-fallback.md) amplía CA-I4.6–CA-I4.8. Conserva la verificación de la edición manual de doce pasos y la trazabilidad de las propuestas y sugerencias que requieren revisión.

## Cobertura de la Iteración 5

El [registro de la iteración](evidence/iteration-5/README.md) enlaza commits y resultados por criterio. El [protocolo OE1–OE4](quality-evaluation.md) define medición, referencia y umbrales. El [recorrido manual de iPad simulado](evidence/visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado) aporta evidencia posterior. La [lista por escenario](evidence/iteration-5/manual-check.md) diferencia las condiciones observadas de las comprobaciones abiertas.


La [validación integral del MVP](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales) registra también el estado de RNF01–RNF05, el tipo de evidencia y las condiciones pendientes. Las aprobaciones de incrementos anteriores se mantienen en sus registros.

## Objetivos de calidad y vínculo con la implementación

| Objetivo → caso | RF y CA relacionados | Componente | Casos de prueba y evidencia | Estado |
|---|---|---|---|---|
| OE1 → CU02 | RF02.1–RF02.9; CA02.1–CA02.19 y CA02.21–CA02.22 según origen | Catálogo, adaptador ARASAAC, editor y proveedor de imágenes | T04–T07 e I5-05. [Validación](evidence/iteration-5/mvp-validation.md#estado-de-cobertura) · [Comparación](evidence/iteration-5/quality/README.md) | Catálogo verificado y comparación preliminar de controles. Pendientes tiempos y ensayo real de imágenes. |
| OE2 → CU03 | RF03.1–RF03.8 y CA03.1–CA03.15; RF-I4.5–RF-I4.6 y CA-I4.6–CA-I4.8 | Generador Ollama, asociación, repositorio y editor de rutinas | T08–T16 y sonda de Iteración 4. [Sonda real](evidence/iteration-5/mvp-validation.md#cu01cu03--persistencia-y-recuperación) · [Comparación](evidence/iteration-5/quality/README.md) | Generación y persistencia comprobadas. Faltan tiempos con personas y comparación externa completa. |
| OE3 → CU04 | RF04.1–RF04.3 y CA04.1–CA04.3 | Generador de recomendaciones, repositorio de perfil, catálogo y pantalla de recomendaciones | I5-01 e I5-02. [Sonda y revisión](evidence/iteration-5/mvp-validation.md#cu04--evidencia-real-y-revisión-inicial) | Evidencia real con tres perfiles sintéticos. Pertinencia en contexto de uso pendiente. |
| OE4 → CU01–CU05 | Flujos base, CA02.20, CA04.1–CA04.3, CA05.1–CA05.2 y RNF01 | Flutter, modos, visor y voz nativa | I5-03, I5-04 e I5-06. [Widgets y protocolo](evidence/iteration-5/quality/README.md) | Interacción controlada y código nativo comprobado. Voz audible confirmada en el simulador. Autonomía con participantes pendiente. |

## Cobertura transversal de requisitos no funcionales

| RNF | Componentes y pruebas relacionadas | Evidencia y estado |
|---|---|---|
| RNF01 · Usabilidad y accesibilidad | CU01–CU05. Modos, formularios, visor y voz. I4-01–I4-06, I5-03, I5-04 e I5-06. | [Validación](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales). Pendientes VoiceOver, iPad físico y tareas con participantes. |
| RNF02 · Privacidad | CU01–CU05. Repositorio y adaptadores, contexto mínimo, voz en dispositivo y permisos de archivos. CA02.20, I5-01, I5-04. | [Controles y límites](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales). Verificar permisos existentes y red en cada despliegue. |
| RNF03 · Compatibilidad | CU01–CU05. Flutter, API y módulos iOS. I5-03, I5-04 e I5-06. | [Swift y análisis](evidence/iteration-5/mvp-validation.md#regresión-de-cierre). Recorrido integrado comprobado en iPad simulado vertical. Instalación y conexión física pendientes. |
| RNF04 · Mantenibilidad | CU01–CU05. Capas, repositorios y adaptadores. T01–T14 e I5-06. | [Arquitectura](architecture.md) · [Regresión](evidence/iteration-5/mvp-validation.md#regresión-de-cierre). Diseño y pruebas aislables verificables. |
| RNF05 · Integridad | CU01–CU04. Transacciones y compensación. CA01.9, CA02.12, CA03.15, T03, T12–T15 e I5-02. | [Sonda, 409 y regresión de rollback](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales). Restauración operativa completa pendiente. |

## Seguridad administrativa

| Requisito y criterio | Casos y componentes | Prueba y estado |
|---|---|---|
| RS-01 · CA-S01 | CU01–CU04. `admin_cli`, `Administration.configure`, migración 005. | Configuración inicial, hash/salt y reemplazo verificados con almacenamiento sintético. |
| RS-02 · CA-S02 | CU01–CU04 protegidos y CU05 disponible. Guardas FastAPI, proyección de rutinas y `ProfileGate`. | Peticiones directas sin Bearer, privacidad de perfil, rutas públicas y widgets. En el simulador se observó el acceso autenticado y la consulta de pictogramas y rutinas tras volver a visualización. |
| RS-03 · CA-S03 | CU01–CU05. `Administration`, `AdminSession`, `AdminDialog` y `ProfileGate`. | Expiración, revocación y reemplazo en pruebas. Cierre manual y retorno comprobados en el simulador. Pendiente comprobar el ciclo de segundo plano en iPad físico. |
| RS-04 · CA-S04 | CU01–CU04. Contador y bloqueo almacenados por entorno. | 429, `Retry-After`, reinicio y desbloqueo verificados. |
| RS-05 · CA-S05 | Todos. `Database.require_private`, middleware de transporte y cliente HTTP. | Rechazo de permisos abiertos y HTTP no local comprobado. TLS, confianza y red en iPad físico pendientes. |

[Pruebas y checklist](evidence/administrative-security/README.md)


## Evidencia de aceptación en iPad simulado

| Caso | Criterios con evidencia del recorrido | Resultado y límites |
|---|---|---|
| CU01 | CA01.1 y CA01.8 | Se observó la configuración inicial, el guardado del perfil y su consulta. Las capturas públicas se limitan al formulario vacío. |
| CU02 | CA02.1, CA02.3–CA02.4, CA02.7–CA02.8, CA02.13, CA02.16–CA02.17 y CA02.19 | Búsqueda real, revisión, aprobación y catálogo. Creación de categorías, asignación individual y filtros comprobados. Las pruebas de cardinalidad, duplicados y eliminación se conservan en los registros técnicos previos. |
| CU03 | CA03.1–CA03.4 y CA03.8–CA03.9 | Descripción, generación, revisión, confirmación y reapertura por Flutter. Se conservaron las etiquetas propuestas. |
| CU04 | CA04.1 y CA04.3 | Consulta, revisión y aprobación de una sugerencia. La deduplicación, el descarte y los casos de CA04.2 mantienen la evidencia técnica previa. |
| CU05 | CA05.1–CA05.2 y CA-I4.2–CA-I4.3 | Catálogo filtrable sin edición y visor horizontal en orientación vertical. La voz audible fue confirmada manualmente. Falta verificar el conjunto de etiquetas por control, orientación horizontal y VoiceOver en el incremento. |
| Seguridad | CA-S02–CA-S03, en la interfaz | Entrada en administración y cierre observados. Tras el cierre, la consulta siguió disponible y el alias y las acciones privadas dejaron de mostrarse. |

[Resultados observados y capturas](evidence/visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado)
