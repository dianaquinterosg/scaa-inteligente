# Diseño y arquitectura del MVP

> El SRS v0.2 fija la línea base funcional. La versión v0.3.0 cerró CU01–CU03 y anticipó la consulta básica de CU05. La Iteración 5 incorpora recomendaciones, uso comunicativo, dictado y un adaptador optativo de imágenes. Ver [evidencias por iteración](evidence/README.md).

La referencia funcional parte de la Iteración 5 (`d7e2b5a`) y su [validación integral](evidence/iteration-5/mvp-validation.md) (`8caa72e`). La [evaluación cuantitativa preliminar](evidence/iteration-5/quality/README.md) (`5a5ca8a`) conserva las métricas y el alcance de la evidencia. En esa referencia, Ollama y ARASAAC cuentan con ejecución real. La síntesis audible, el dictado en iPad y la generación de imágenes con un modelo real conservan verificaciones pendientes.

## Solución, componentes y alcance

SCAA Inteligente permite que una persona administradora prepare vocabulario y rutinas visuales para una persona usuaria de comunicación aumentativa y alternativa. Flutter presenta los flujos de administración y consulta. FastAPI verifica y coordina las operaciones. SQLite y los archivos del Mac conservan el contenido aprobado. Un sistema de IA local propone contenido sujeto a decisión humana.

| Caso | Componentes y contribución |
|---|---|
| CU01 · Gestionar perfil y contexto | `ProfileGate`, `ProfileEditor` y `ProfileApi` capturan alias y contexto. `ProfilePayload` verifica el contrato y `ProfileRepository` conserva el conjunto confirmado. |
| CU02 · Gestionar pictogramas | `PictogramScreen`, `PictogramEditor` y `CatalogApi` guían búsqueda, importación o propuesta IA, vista previa, edición, categoría y aprobación. Las rutas de catálogo, `Catalog`, `ArasaacClient` y `LocalImageGenerator` coordinan búsqueda, origen y almacenamiento. |
| CU03 · Gestionar rutinas inteligentes | `RoutinesScreen`, `RoutineEditor` y `RoutineApi` permiten generar o crear manualmente, corregir la secuencia y confirmar cada pictograma. `routine_api`, `OllamaGenerator`, `associate` y `RoutineRepository` coordinan propuesta, asociación y escritura. |
| CU04 · Gestionar recomendaciones contextuales | `RecommendationsScreen` y `RecommendationApi` solicitan vocabulario. `recommendations` usa contexto confirmado, Ollama y ARASAAC. La aceptación reutiliza el editor y la incorporación de CU02. |
| CU05 · Usar contenido aprobado | `PictogramScreen` y `RoutineViewer` consultan contenido guardado y `SpeakLabel` invoca síntesis nativa. Se conserva navegación por categorías y secuencia horizontal. |

[Diagrama de contexto](diagrams/system-context.puml) · [Componentes](diagrams/components.puml) · [Clases y contratos](diagrams/classes.puml) · [Casos de uso](use-cases.md)

## Patrones verificables

- **Capas.** El cliente concentra presentación y estado de edición. `BackendClient` centraliza HTTP y JSON. Las rutas validan y coordinan. La persistencia y proveedores implementan sus operaciones en módulos propios.
- **Repository.** `ProfileRepository` y `RoutineRepository` encapsulan SQLite y exponen operaciones del dominio. `Catalog` centraliza persistencia de pictogramas y categorías junto con su almacenamiento de imágenes.
- **Adapter.** `OllamaGenerator`, `ArasaacClient` y `LocalImageGenerator` traducen contratos externos a operaciones usadas por FastAPI. Los canales de Flutter adaptan dictado y síntesis a Speech y AVFoundation.
- **Composición y dependencias sustituibles.** `create_app` configura servicios compartidos en `app.state`. Flutter recibe interfaces como `CatalogStore`, `ProfileStore` y `RoutineStore`. Las pruebas sustituyen dependencias controladas sin requerir la red ni los datos de demo.
- **Unidad de trabajo.** `Catalog.write_transaction` agrupa escrituras de catálogo y rutinas en una conexión SQLite y registra imágenes nuevas para compensar fallos. Consulte [transacciones y recuperación](data-model.md#migraciones-archivos-y-recuperación).

### Separación de modos y visor

`ProfileGate` inicia en visualización y controla la transición local mediante un diálogo de confirmación. La consulta reutiliza `CatalogStore` y `RoutineStore`. `RoutineViewer` presenta los pasos en el orden devuelto por FastAPI y ajusta el ancho de tarjetas para tablet. El editor vertical y las operaciones de catálogo continúan disponibles desde administración. La distinción de modos protege de acciones accidentales en la interfaz. Las rutas REST mantienen sus contratos de acceso y la iteración excluye PIN, autenticación y autorización de backend.

[Flujo de modos y consulta](diagrams/iteration-4-modes.puml).

## Política de asociación de pictogramas (CU03 / RF03.3)

La asociación usa reglas deterministas. La configuración de demostración aplica el [perfil lingüístico](#perfil-lingüístico-de-cu03). El flujo base opera así.

1. **Normalización solo para comparación:** aplicar `trim`, espacios repetidos → uno, conversión a minúsculas y, para matching, comparación sin tildes; conservar etiquetas originales para la UI. Validar que el `search_term` de IA sea texto no vacío y de longitud acotada antes de consultar servicios.
2. **Local primero:** comparar `search_term` normalizado con etiquetas de pictogramas **ya aprobados**; rango de prioridad `exacta > prefijo > contiene`. Si el máximo nivel incluye **un único resultado**, preseleccionarlo. Si incluye más de uno, **no desempatar por ID**: mostrar alternativas y dejar asociación pendiente de decisión del administrador.
3. **ARASAAC:** si no hay coincidencias locales útiles, consultar la API. El primer resultado devuelto puede mostrarse como **candidato preseleccionado, explícitamente «Sin validar / revisar»**, acompañado de alternativas. No afirmar que es semánticamente correcto ni calcular una confianza ficticia. Si no hay resultados, el paso queda pendiente.
4. **Corrección:** el administrador puede cambiar el candidato por otro guardado, uno obtenido de ARASAAC o una carga propia, y modificar el paso. Una respuesta externa ambigua **nunca se aprueba sola**.
5. **Persistencia:** el candidato externo y la propuesta completa permanecen temporales hasta la confirmación de la rutina. En una única operación lógica registrar recursos nuevos aprobados **desde el formulario de rutina** y sus pasos, compensando archivos temporales si falla la BD. **Excepción intencional:** un pictograma confirmado y guardado por separado en CU02 ya es recurso definitivo aunque luego se cancele el borrador CU03.

**Pruebas imprescindibles:** exacta local gana a API; prefijo gana a inclusión; empate local no se resuelve arbitrariamente; ausencia local consulta ARASAAC; candidato externo sin confirmar no se guarda; error de red deja paso pendiente y habilita resolución manual. La calidad de relevancia real debe medirse con ejemplos, no asumirse por el orden de resultados.

## Contratos REST implementados de CU01 y CU02

| Método | Ruta | Comportamiento |
|---|---|---|
| GET | `/api/v1/health` | Salud, SQLite y entorno |
| GET | `/api/v1/profile` | Consultar perfil confirmado. Devuelve 404 si aún no existe |
| PUT | `/api/v1/profile` | Reemplazar alias y contexto del perfil único |
| GET | `/api/v1/pictograms` | Listar recursos aprobados, con filtro opcional `category_id` |
| GET | `/api/v1/pictograms/search` | Buscar con `q`, `category_id` y `alternatives`. Devuelve `local`, `alternatives` y `remote_status` |
| GET | `/api/v1/pictograms/arasaac/{id}/image` | Obtener vista previa externa sin incorporar el candidato |
| POST | `/api/v1/pictograms` | Incorporar mediante JSON con `confirmed: true`, etiqueta, categorías opcionales y una referencia `external_id` o un archivo `image_base64` |
| PUT | `/api/v1/pictograms/{id}` | Reemplazar etiqueta y asociaciones de categorías |
| GET | `/api/v1/pictograms/{id}/image` | Servir el archivo administrado por el catálogo |
| DELETE | `/api/v1/pictograms/{id}` | Eliminar recurso y archivo. Devuelve 409 si existen referencias activas. Para dependencias de rutinas devuelve `detail.code = pictogram_in_use`, `detail.message` y `detail.routines = [{id, name}]`. |
| GET / POST | `/api/v1/categories` | Listar o crear categorías |
| PUT / DELETE | `/api/v1/categories/{id}` | Renombrar o eliminar una categoría. El borrado conserva los pictogramas |

Consultas y actualizaciones correctas devuelven 200, creaciones de catálogo devuelven 201 y borrados devuelven 204. Los detalles de validación, origen y almacenamiento se describen en los [contratos de CU01](evidence/iteration-1/design.md) y [CU02](evidence/iteration-2/design.md).

## Contratos REST implementados de CU03

| Método | Ruta | Comportamiento |
|---|---|---|
| POST | `/api/v1/routines/proposals` | Generar y asociar en memoria desde `description`. Devuelve 200 con candidatos para revisión |
| GET / POST | `/api/v1/routines` | Listar rutinas o crear una desde pasos con aprobación individual y confirmación explícita. Creación devuelve 201 |
| GET / PUT / DELETE | `/api/v1/routines/{id}` | Consultar, reemplazar o eliminar una rutina guardada. Borrado devuelve 204 y preserva pictogramas |

La entrada y salida, límites y errores se detallan en los [contratos de CU03](evidence/iteration-3/design.md). Las propuestas usan contexto confirmado pertinente, sin alias. El servidor devuelve 502, 503 o 504 ante salida inválida, indisponibilidad o timeout de IA.

## Salida estructurada del modelo de IA

Ejemplo **ilustrativo**, validado siempre por Pydantic en el backend:

```json
{
  "name": "Prepararse para el colegio",
  "steps": [
    {"order": 1, "label": "Levantarse", "search_term": "levantarse"},
    {"order": 2, "label": "Desayunar", "search_term": "desayunar"}
  ]
}
```

El modelo propone palabras/pasos, **no selecciona definitivamente imágenes ni almacena datos**.

## Consistencia de guardado

- Las propuestas viven en memoria/estado del cliente, no como contenido aprobado.
- Una rutina se confirma solo si nombre/pasos/pictogramas cumplen las reglas.
- Las llamadas a Ollama y ARASAAC concluyen antes de abrir la unidad de escritura.
- La confirmación comparte conexión SQLite para rutina, pasos y pictogramas nuevos.
- La unidad de escritura de `Catalog` registra los archivos que crea y los elimina si falla la transacción. La reconciliación de arranque trata residuos gestionados de interrupciones.
- `Catalog.delete` consulta las rutinas dependientes mediante el índice existente de pasos y deduplica por rutina dentro de la misma transacción `BEGIN IMMEDIATE`. Se conserva la FK `ON DELETE RESTRICT` como garantía de integridad. El conflicto deja intactos el registro y su archivo. El borrado de rutina elimina pasos en cascada y conserva pictogramas. El borrado de categoría disocia sin borrar recursos.

## Calidad y despliegue

- **Dev:** configuración local y BD de desarrollo.
- **Test:** BD aislada, mocks/fakes para ARASAAC e IA en pruebas automatizadas; **smoke test real** aparte para Ollama y para ARASAAC cuando haya conectividad.
- **Demo/release:** build Flutter y backend versionados, configuración definida, instrucciones reproducibles, respaldo y evidencias. No afirmar que existe «producción» real hasta que el procedimiento se haya probado.
- Pruebas: unitarias por reglas, integración API/SQLite, integraciones externas controladas, prueba end-to-end manual y demostración de IA real.

## Riesgos abiertos

1. Rendimiento/calidad del modelo local en hardware disponible.
2. Calidad de la coincidencia textual ARASAAC y ambigüedades de términos.
3. Condiciones de uso, atribución y redistribución de los pictogramas ARASAAC (verificar en la integración).
4. El rollback y la reconciliación de archivos se probaron con fallos controlados. El comportamiento ante fallos del dispositivo de almacenamiento sigue siendo una limitación operativa.
5. Compatibilidad real con iPad físico y conectividad al backend.

## Diagramas, instalación y evidencias

El [catálogo de diagramas](diagrams/README.md) enlaza fuentes editables y SVG. La [guía de desarrollo](development-setup.md) documenta arranque, configuración y entorno de pruebas. El [plan de pruebas](test-plan.md), la [validación integral](evidence/iteration-5/mvp-validation.md) y la [evaluación preliminar](evidence/iteration-5/quality/README.md) registran resultados observados y pendientes.

## Perfil lingüístico de CU03

El perfil `linguistic` envía un esquema compacto a Ollama con nombre, orden y etiqueta. Valida de tres a cinco posiciones consecutivas y deriva `search_term` de `label`. La respuesta al cliente conserva ambos campos. El límite de edición y confirmación de rutinas es doce.

Este perfil conserva el catálogo aprobado como primera fuente y envía la etiqueta exacta a ARASAAC si falta coincidencia local. Las consultas idénticas se reutilizan y se conserva el límite concurrente de tres. Se valida primero la etiqueta literal del primer candidato. Si difiere, se revisan las etiquetas y palabras clave de los siguientes resultados en el orden del proveedor. Para esa comparación se conservan los verbos y las preposiciones y se ignoran las diferencias de artículos. Una búsqueda sin coincidencias deja el paso para selección manual. La política se aplica únicamente al perfil `linguistic`, incluso cuando la configuración local de otro ensayo solicita filtro contextual. [Evidencias del ensayo lingüístico](evidence/iteration-4/linguistic-routines.md)


## Iteración 5 · Componentes y contratos

El [diagrama de contexto](diagrams/system-context.puml) representa el sistema instalado con FastAPI, SQLite, archivos y Ollama en el Mac anfitrión. Flutter se ejecuta en el iPad o simulador. El reconocimiento y reproducción de voz corresponden al dispositivo iOS. La [arquitectura operacional objetivo](operational-target.md) describe la evolución para múltiples usuarios y recursos aislados.

| Método | Ruta | Resultado |
|---|---|---|
| POST | `/api/v1/recommendations` | Obtiene contexto confirmado y solicita a Ollama hasta seis expresiones. Excluye etiquetas ya guardadas, consulta ARASAAC para las restantes y presenta coincidencias con etiquetas o palabras clave. Devuelve `suggestions` y estado `ok`, `no_context` o `partial_unavailable`. Ollama inválido, ausente o con timeout devuelve 502, 503 o 504. |
| GET | `/api/v1/pictograms/search` | Conserva búsqueda local primero. Cuando ARASAAC responde y el proveedor de imágenes está configurado, incluye `generation_available`. |
| POST | `/api/v1/pictograms/generate` | Acepta `label` y devuelve una imagen temporal como `image_base64` y `generation_proof`. El adaptador consulta el trabajo local y solicita cancelación si el cliente se desconecta o se consume el timeout. |
| POST | `/api/v1/pictograms` | Recibe confirmación humana y una referencia ARASAAC o bytes de imagen. Una prueba de origen válida identifica una imagen generada. Las imágenes propias y ARASAAC conservan sus contratos. |

**CU04.** El alias no se envía a Ollama. La consulta toma hasta ocho elementos por tipo de contexto para limitar el volumen. La API evita repetir etiquetas normalizadas e IDs ARASAAC del catálogo y de la misma solicitud. Hasta tres búsquedas externas simultáneas preservan el orden de presentación. Rechazar o salir descarta la sugerencia de la pantalla. El [editor compartido](diagrams/iteration-5-recommendations.puml) convierte una sugerencia aceptada en un recurso del catálogo mediante confirmación.

**CU05 y dictado.** Flutter usa canales de plataforma con Speech y AVFoundation para dictar en español de España y reproducir etiquetas. La modalidad de dictado conserva el campo textual y los controles habituales de envío. La reproducción está disponible en modo visualización sin mutaciones de API. La administración continúa siendo una separación de interfaz.

**RF02.3.** El generador de imágenes es independiente de Ollama. El [ADR-027](decisions.md#adr-027--habilitar-generación-de-imágenes-mediante-adaptador-optativo) y el [procedimiento](development-setup.md#proveedor-optativo-de-imágenes-ia) describen activación y requisitos de verificación. Los artefactos generados requieren revisión de imagen, etiqueta, categorías y origen antes de incorporarse.


## Validación operacional del MVP

Qwen3 4B Instruct ejecutó CU04 y CU03 con el motor Ollama en un proceso de prueba por CPU. Una sonda Swift independiente confirmó que la sesión de ejecución no obtuvo un dispositivo Metal. La configuración de proceso de la sonda se documenta por separado de los parámetros funcionales del modelo. El backend crea los nuevos directorios y archivos de datos con acceso restringido al propietario. El acceso desde un iPad físico requiere definir el alcance de red del despliegue, según RNF02 y RNF03. [Evidencia y límites operacionales](evidence/iteration-5/mvp-validation.md)


## Despliegue implementado

| Elemento | Configuración y restricción |
|---|---|
| Cliente | Flutter para iPadOS, con permiso de red local. El simulador de iPad se ejecuta en el Mac. `API_BASE_URL` define la URL usada por Flutter. Speech se exige en dispositivo. Un idioma o dispositivo sin reconocimiento local conserva entrada escrita. AVFoundation sintetiza etiquetas desde iOS. |
| Anfitrión | Entorno comprobado Apple Silicon M1 ARM64, 16 GB. Python 3.13.7, Flutter 3.47.1, Dart 3.13.1, Xcode 27.2 y Ollama 0.40.17 constituyen el inventario comprobado. |
| API y datos | Uvicorn/FastAPI en loopback en la demo. Por defecto, cliente en puerto 8000. El recorrido de demo usa 8015. SQLite y archivos en el directorio del entorno en el Mac. |
| Inferencia y red | Ollama en loopback, normalmente 11434. Qwen3 4B Instruct con perfil `linguistic` es la configuración de la demo y de las pruebas reales por CPU. `sd-server` en loopback es opcional. ARASAAC usa HTTPS por Internet desde FastAPI. |
| Operación y fallos | Si falla Ollama, CU03 ofrece crear manualmente y CU04 informa el error. Si ARASAAC falla, se conservan catálogo e importación y puede haber recomendaciones parciales. Un fallo de imagen generada conserva la posibilidad de volver a buscar o importar. La consulta y síntesis del contenido aprobado conservan su flujo cuando cae la inferencia. |
| iPad físico | Necesita backend accesible en la red local y URL del Mac, además de permisos y firma. La instalación física queda pendiente. Los modos de cliente evitan cambios accidentales. La exposición fuera de loopback requiere protección de red del entorno. |

[Despliegue actual](diagrams/deployment-current.puml) · [Instalación reproducible](development-setup.md) · [Arquitectura objetivo](operational-target.md)
