# Arquitectura del MVP — diseño revisado v0.2

> El SRS v0.2 fija la línea base funcional. La versión v0.3.0 cerró CU01–CU03 y anticipó la consulta básica de CU05. La Iteración 5 incorpora recomendaciones, uso comunicativo, dictado y un adaptador optativo de imágenes. Ver [evidencias por iteración](evidence/README.md).

## Componentes

```mermaid
flowchart TD
    F[Flutter — cliente] -->|HTTP JSON| API[FastAPI]
    API --> P[ProfileRepository · CU01]
    API --> G[Catalog · CU02]
    API --> R[routine_api · CU03]
    R --> A[associate]
    R --> I[OllamaGenerator]
    I --> O[Adaptador Ollama — IA local]
    G --> EXT[Adaptador ARASAAC — Internet]
    A --> G
    P --> DB[(SQLite)]
    G --> DB
    R --> RP[RoutineRepository]
    RP --> DB
    RP --> G
    G --> FS[Archivos locales — imágenes]
    A --> EXT
```

**Límite offline:** Ollama puede ejecutarse sin Internet en el equipo del backend; ARASAAC necesita Internet. Flutter en iPad físico necesita conectarse por red al backend. Los recursos aprobados almacenados localmente pueden reutilizarse cuando ARASAAC no esté disponible.

## Responsabilidades

En Iteración 1, `ProfileGate`/`ProfileEditor` y `ProfileApi` implementan el cliente de CU01; FastAPI expone GET/PUT `/api/v1/profile`. `ProfilePayload` concentra la validación del contrato y `ProfileRepository` el guardado atómico en SQLite. Es la realización inicial de las responsabilidades de perfil del diseño; no se añadieron servicios vacíos para representar componentes futuros. Ver [secuencia CU01](diagrams/cu01-sequence.puml).

- **Flutter:** presentación, edición guiada, validaciones de experiencia de usuario, vista previa/confirmación, navegación mínima.
- **FastAPI:** contratos, validación independiente de frontend, coordinación de operaciones y errores.
- **ProfileRepository y ProfilePayload:** CU01, perfil y contexto.
- **Catalog, rutas de catálogo y ArasaacClient:** CU02, búsqueda local, integración ARASAAC, archivos, categorías y aprobación.
- **routine_api, RoutineApproval y RoutineRepository:** CU03, propuestas, confirmación validada, consultas y persistencia final.
- **associate:** aplicar comparación textual normalizada de acuerdo con la política siguiente; preseleccionar para revisión, **nunca aprobar autónomamente**. No requiere otro modelo de IA.
- **OllamaGenerator:** generación en el servicio local con esquema JSON y validación Pydantic. Solo las pruebas controladas sustituyen el proveedor.
- **SQLite/archivos:** metadatos y relaciones / imágenes; migraciones versionadas.

### Separación de modos y visor

`ProfileGate` inicia en visualización y controla la transición local mediante un diálogo de confirmación. La consulta reutiliza `CatalogStore` y `RoutineStore`. `RoutineViewer` presenta los pasos en el orden devuelto por FastAPI y ajusta el ancho de tarjetas para tablet. El editor vertical y las operaciones de catálogo continúan disponibles desde administración. La distinción de modos protege de acciones accidentales en la interfaz. Las rutas REST mantienen sus contratos de acceso y la iteración excluye PIN, autenticación y autorización de backend.

[Flujo de modos y consulta](diagrams/iteration-4-modes.puml).

## Política inicial verificable de asociación de pictogramas (CU03 / RF03.3)

Se requiere un algoritmo **simple y reproducible** para la entrega del 60 %, sin atribuirle precisión semántica que todavía no se ha evaluado:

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

## UML e instalación de la entrega

- [Diagrama de casos de uso](diagrams/use-cases.puml) y [secuencia de CU03](diagrams/cu03-sequence.puml): archivos fuente PlantUML para incorporar a la presentación; no representan ejecución verificada.
- [Plan de pruebas](test-plan.md): escenarios unitarios, de integración y evidencia de inferencia real.
- La guía exacta de instalación **se redactará a partir del procedimiento probado**. El entorno «demo/release» debe distinguirse de desarrollo y de test, con variables de configuración y base de datos propias. No confundir build de demostración con una producción pública desplegada.

La [implementación de CU02](evidence/iteration-2/design.md) incorpora el catálogo, el adaptador ARASAAC y el almacenamiento de imágenes junto a la base de cada entorno.

## Variante lingüística experimental de CU03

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
