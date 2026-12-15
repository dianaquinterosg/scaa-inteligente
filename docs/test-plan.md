# Plan de pruebas y evidencias — MVP 60 % (v0.2)

**Estado de v0.3.0:** 135 pruebas de backend y 36 de Flutter aprobadas, análisis estático sin incidencias y validación final en Device Hub aprobada según la persona usuaria. El arranque de la configuración demo se comprobó con FastAPI y SQLite. La instalación en iPad físico queda para la siguiente iteración. [Cierre y evidencias](evidence/iteration-4/README.md)

## 1. Niveles y herramientas tentativas

| Nivel | Qué verificar | Implementación propuesta | Estado |
|---|---|---|---|
| Unitarias | Normalizaciones, validaciones, clasificación, integridad de pasos | `pytest` + `pytest-asyncio` si aplica | CU01–CU03 probados |
| Integración API/BD | FastAPI, SQLite, transacciones, persistencia y FKs | `TestClient`/cliente ASGI, BD de test aislada | CU01–CU03 y migraciones probados |
| Integración servicios externos controlada | Timeout/respuesta/error ARASAAC y adaptador IA | Fakes y transporte HTTP controlado | Error ARASAAC, timeout y salida inválida de Ollama probados |
| Smoke test REAL | ARASAAC conectado e IA ejecutándose localmente | Script/endpoint manual con evidencias y datos sintéticos | ARASAAC real probado en CU02 y CU03. Inferencia Ollama real probada en CU03 con calidad semántica provisional |
| Sistema E2E | Flutter→FastAPI→persistencia→consulta | Recorrido manual reproducible y capturas | HTTP CU01–CU03 probado. CU01 tiene aprobación visual y CU02 recorrido en simulador confirmado. Los escenarios manuales de CU03 fueron aprobados según la persona usuaria. La ruta API/SQLite de T16 se verificó durante la validación integral. [Recorrido de interfaz en simulador documentado](evidence/visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado). |
| Instalación release/demo | Arranque del backend y recorrido en simulador de iPad | [Procedimiento v0.3.0](development-setup.md#demo-v030-en-el-simulador-de-ipad) | API y SQLite demo comprobados. Validación final en Device Hub aprobada |

## 2. Casos mínimos concretos

| ID de prueba | CU / CA | Escenario y resultado esperado | Estado | Evidencia |
|---|---|---|---|---|
| T01 | CU01 / CA01.1, CA01.8 | Guardar perfil y recuperar alias/tags | Aprobado automáticamente; prueba funcional manual aprobada según la persona usuaria | [Criterios y pruebas CU01](evidence/iteration-1/cu01/acceptance.json) |
| T02 | CU01 / CA01.4–CA01.7 | Rechazar alias vacío, tags inválidos y duplicados normalizados | Aprobado automáticamente; prueba funcional manual aprobada según la persona usuaria | [Criterios y pruebas CU01](evidence/iteration-1/cu01/acceptance.json) |
| T03 | CU01 / CA01.9 | Error simulado de BD no reemplaza perfil existente | Aprobado automáticamente; prueba funcional manual aprobada según la persona usuaria | [Criterios y pruebas CU01](evidence/iteration-1/cu01/acceptance.json) |
| T04 | CU02 / CA02.2–CA02.3 | Coincidencia local sin llamada externa; ausencia local consulta ARASAAC | Aprobado automáticamente | [CU02](evidence/iteration-2/results.md) |
| T05 | CU02 / CA02.5–CA02.7 | Archivo propio válido se incorpora solo tras aprobar; inválido se rechaza | Aprobado automáticamente | [CU02](evidence/iteration-2/results.md) |
| T06 | CU02 / CA02.8–CA02.9 | Pictograma ARASAAC persistido; intento duplicado no crea nueva fila | Aprobado automáticamente | [CU02](evidence/iteration-2/results.md) |
| T07 | CU02 / CA02.13–CA02.19 | Categorías N:M y filtrado; nombre duplicado no aceptado | Aprobado automáticamente | [CU02](evidence/iteration-2/results.md) |
| T08 | CU03 / CA03.2 | IA local REAL entrega 3 rutinas estructuradas válidas (registrar modelo, equipo y resultado) | Tres respuestas estructuradas reales. Calidad provisional | [CU03](evidence/iteration-3/results.md) |
| T09 | CU03 / CA03.4–CA03.5 | Exacta local > prefijo > contiene; empate local sin selección arbitraria | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T10 | CU03 / CA03.4, CA03.15 | ARASAAC sugiere candidato temporal; cancelar propuesta no crea filas | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T11 | CU03 / CA03.7, CA03.13–CA03.14 | Reordenar/repetir recurso, bloquear guardado de paso sin pictograma | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T12 | CU03 / CA03.8–CA03.9 | Confirmación guarda rutina/pasos/imágenes aprobadas y permite recuperarlos | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T13 | CU03 / CA03.15 | Falla simulada de persistencia deja BD consistente y limpia temporales | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T14 | CU03 / CA03.11 (P1) | IA caída → posibilidad de creación manual; si no se implementa, documentar brecha | Aprobado automáticamente | [CU03](evidence/iteration-3/results.md) |
| T15 | CU02/CU03 / P1 | Editar/borrar con integridad: imagen usada no se elimina; borrar rutina conserva imagen | Aprobado con una rutina real y comprobación de conservación de imágenes | [CU03](evidence/iteration-3/results.md) |
| T16 | E2E | Primera configuración → incorporar pictograma → rutina IA → revisar → guardar → recuperar | Flujo API/SQLite ejecutado con servicios reales. Configuración, incorporación, propuesta, aprobación y consulta se observaron desde Flutter en simulador | [Validación integral](evidence/iteration-5/mvp-validation.md) |

### Regresión de Iteración 4

| Prueba | Criterio | Escenario |
|---|---|---|
| I4-01 | CA-I4.1 | Entrar, cancelar, volver a visualización y reiniciar con controles restringidos. Verificar salida con una consulta administrativa en curso. |
| I4-02 | CA-I4.2 | Filtrar por categoría en ambos modos y comprobar que perfil y editores se abren desde administración. |
| I4-03 | CA-I4.3 | Comprobar 1 y 12 pasos, coordenadas de izquierda a derecha, acceso al último paso y editor administrativo. Usar tamaños tablet en vertical y horizontal. |
| I4-04 | CA-I4.4–CA-I4.5 | Asegurar 409 con una y varias rutinas, deduplicación, conservación de imágenes y bloqueo SQLite. Flutter muestra nombres e identificadores. |
| I4-05 | CA-I4.5 | Ejecutar suite backend, suite Flutter y análisis estático. |
| I4-06 | CA-I4.6–CA-I4.8 | Verificar generación de tres a cinco pasos, edición manual de doce, consulta exacta y evaluación de candidatos. Conservar las evidencias de IA y ARASAAC. |

[Resultados y validación manual de la Iteración 4](evidence/iteration-4/README.md).

## 3. Validación de calidad de la asociación (sin cifras inventadas)

Preparar una lista identificada por iteración y prueba, con descripciones y pasos esperados. En cada ejecución registrar: `search_term`, candidato local/ARASAAC, decisión humana (`adecuado`, `corregir`, `sin resultado`) y número de correcciones. El orden de resultados de ARASAAC no implica que el primer pictograma sea correcto. La regla de desempate no usa IA ni umbrales inventados.

## 4. Entornos y línea base

- **Dev:** configuración local, BD y archivos de desarrollo.
- **Test:** BD de test aislada, pruebas con fakes y servicios reales **solo** en smoke tests identificados.
- **Release/demo:** ejecutables/servicios y BD separada de prueba; publicar únicamente cuando se haya verificado procedimiento de instalación y haya resultados de tests documentados.

El registro de gestión de configuración debe incluir SHA de commit, tag (por ejemplo `v0.6.0-mvp` **solo cuando exista**), contenido de release notes, versión de Python/Flutter/modelo, comandos de instalación *probados*, variables de entorno necesarias sin secretos, resultados de suite y capturas identificadas por iteración, funcionalidad, requisito, prueba y commit. No afirmar «producción desplegada» si solo existe demo local.

## 5. Registro de ejecución por alcance

| Iteración / funcionalidad | Commit asociado | Pruebas y resultado | Evidencia | Pendiente |
|---|---|---|---|---|
| 0 — preparación técnica | `db312e3592648a3b620d66b2ea22af018396112e` | 6 backend, 2 Flutter y sondas reales aprobadas; iPad confirmado por la persona usuaria | [Cierre](evidence/iteration-0/README.md) | Limitaciones del modelo provisional |
| 1 — CU01 | Implementación funcional `854180f` y adaptación visual `bca2e58` | 45 backend, 17 Flutter y 7 escenarios HTTP reales aprobados. Análisis sin incidencias | [Regresión visual](evidence/iteration-1/visual.md) | Aspecto y escenarios funcionales aprobados en simulador según reporte |
| 2 — CU02 | `c311854`, `7a0acd5`, `3e256e8` | 68 backend, 21 Flutter, 4 escenarios HTTP y recorrido de iPad confirmado | [Iteración 2](evidence/iteration-2/README.md) | CA02.12 resuelto en Iteración 3 |
| 3 — CU03 | `51c191b`, `0212ce4`, `c3ad225` | 95 backend, 25 Flutter, 11 verificaciones HTTP CU03 y regresiones HTTP CU01/CU02 | [Iteración 3](evidence/iteration-3/results.md) | Calidad semántica provisional. Escenarios en simulador aprobados según reporte. T16 pendiente |
| 4 — Usabilidad y estabilización | `v0.3.0` | 135 backend, 36 Flutter, análisis estático sin incidencias y validación final en Device Hub aprobada | [Iteración 4](evidence/iteration-4/README.md) | Instalación en iPad físico |

Los registros documentales excluyen metadatos temporales. Los resultados se asocian al alcance y al código real, sin atribuir un commit inexistente.

## 6. Verificación de objetivos de calidad y usabilidad

OE1/OE2 requieren comparar tareas equivalentes del proceso de referencia y del prototipo en condiciones definidas y registrar **tiempo e interacciones**. OE4 requiere participantes y tareas de usabilidad con asistencia observada. No usar porcentajes como «resultados» mientras no hayan sido medidos.


## 7. Verificación de Iteración 5

| Prueba | CA | Escenario |
|---|---|---|
| I5-01 | CA04.1–CA04.2 | Validar contexto confirmado, ausencia de alias, duplicados, consulta externa, resultado parcial, timeout y formato inválido. Ejecutar sonda con ARASAAC real y después con Ollama real. |
| I5-02 | CA04.3 | Rechazar y cancelar revisión sin persistencia. Confirmar una sugerencia con ARASAAC real en SQLite temporal y recuperar el archivo. |
| I5-03 | CA05.1–CA05.2 | Verificar textos enviados al canal de voz en catálogo y visor, orden en ambas orientaciones y ocultación de acciones de edición. Escuchar desde Device Hub. |
| I5-04 | CA02.20 | Introducir dictado simulado por canal, editar el texto, cancelar sin sobrescribir y denegar permisos. Confirmar micrófono y voz local en el dispositivo. |
| I5-05 | CA02.21–CA02.22 | Usar transporte de prueba para confirmar cancelación, timeout, datos inválidos, revisión compartida, origen y persistencia explícita. Ejecutar con un modelo real antes de aprobar RF02.3. |
| I5-06 | CU01–CU05 | Ejecutar regresión de backend, widgets, análisis y comprobación Swift. Recorrer [checklist Device Hub](evidence/iteration-5/manual-check.md). |

[Resultados y pendientes](evidence/iteration-5/README.md) · [Instrumentos reproducibles OE1–OE4](quality-evaluation.md).

## 8. Resultados de validación integral

La [sonda real del MVP](evidence/iteration-5/mvp-validation.md) cubre la generación de CU03 y CU04, confirmación explícita, persistencia, recuperación y conflicto referencial con SQLite temporal. Complementa las pruebas controladas de fallos y los resultados previos. I5-03 e I5-04 requieren ejecución nativa en el dispositivo, e I5-05 requiere un proveedor real. Registrar la condición de cada escenario con el [checklist](evidence/iteration-5/manual-check.md). OE1–OE4 se miden con el [protocolo de evaluación](quality-evaluation.md).

## 9. Cobertura por tipo de prueba

| Tipo | Casos y criterios | Evidencia y alcance |
|---|---|---|
| Unitarias e integración controlada | T01–T07, T09–T14, regresión de I4, I5-01–I5-05 | Validaciones, transacciones y fallos con SQLite temporal, fixtures, mocks o transporte controlado según el caso. I5-05 verifica contrato del adaptador de imágenes, cancelación, timeout y origen. [Iteración 5](evidence/iteration-5/README.md) |
| Widgets y análisis | I5-03, I5-04 e I5-06; RNF01 y RNF03 | Orientación, navegación, texto ampliado y canal nativo controlado. [Regresión integral](evidence/iteration-5/mvp-validation.md#regresión-de-cierre) |
| Integración real | T08, T15, T16 por API, I5-01 e I5-02 | Ollama y ARASAAC reales, recuperación de SQLite y 409 con dependencias. [Sonda integral](evidence/iteration-5/mvp-validation.md) |
| Aceptación funcional manual | CU01–CU03 e Iteración 4; I5-03 a I5-06 para el incremento | Aprobaciones previas conservadas. Para Iteración 5 quedan la validación integrada en iPad, voz, accesibilidad y generación de imágenes real. [Checklist](evidence/iteration-5/manual-check.md) |
| Usabilidad y participantes | RNF01 y OE1–OE4 | Widgets y evaluación técnica preliminar disponibles. Faltan recorridos con participantes y observación de tiempos y autonomía. [Instrumentos](quality-evaluation.md) |
| Integridad, errores y recuperación | T03, T12–T15, I5-01–I5-05 y RNF05 | Rollback y compensación controlados. La sonda real confirma integridad, recuperación y bloqueo referencial. [RNF](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales) |

La [matriz](traceability.md) conserva los vínculos por requisito y criterio. Las 147 pruebas backend y 43 Flutter corresponden a la regresión integral registrada. Las 18 pruebas de widgets de OE4 constituyen una ejecución focalizada y se registran por separado.

## 10. Comprobaciones de seguridad administrativa

Usar un entorno sintético y comprobar el flujo de configuración inicial y reemplazo, el acceso directo a cada operación administrativa sin credencial, la privacidad de perfil y contexto, la proyección comunicativa, intentos fallidos, expiración, cierre de sesión y transporte seguro. Completar por separado el recorrido en iPad y confirmar que la consulta, la navegación y la síntesis continúen sin autenticación. [Criterios](SRS.md#requisitos-complementarios-de-seguridad-administrativa) · [Pruebas y checklist de despliegue](evidence/administrative-security/README.md)
