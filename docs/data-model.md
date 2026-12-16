# Diseño de datos del MVP

El esquema implementado es SQLite 005. El [diagrama entidad-relación](diagrams/data-er.puml) muestra los registros persistentes. La [arquitectura](architecture.md) explica cómo se coordinan con Flutter y los adaptadores. La versión v0.2 conserva la línea base de requisitos.

## Modelo conceptual y lógico

- Un perfil único contiene cero o más intereses, actividades y rutinas frecuentes declaradas. Estas últimas aportan contexto a la IA. Una rutina visual es otra entidad y contiene de uno a doce pasos al confirmarse.
- Un pictograma aprobado puede pertenecer a cero o más categorías y aparecer en distintos pasos o repetirse en la misma rutina. Una categoría puede agrupar muchos pictogramas. Cada paso referencia exactamente un pictograma.
- Las propuestas de rutina, recomendaciones y vistas previas de imágenes se manejan como datos transitorios. Su aprobación crea filas definitivas mediante el flujo apropiado. CU04 reutiliza catálogo y CU05 consulta recursos aprobados.

| Tabla | Columnas físicas | Claves, relaciones y restricciones |
|---|---|---|
| `profile` | `id INTEGER`, `alias TEXT`, `created_at TEXT`, `updated_at TEXT` | PK `id` con valor 1. Alias de 1–50 caracteres. Las marcas se inicializan en SQLite y el repositorio actualiza `updated_at`. |
| `context_item` | `id INTEGER`, `profile_id INTEGER`, `type TEXT`, `value TEXT`, `value_key TEXT` | PK `id` · FK a perfil con cascada · tipo `INTEREST`, `ACTIVITY` o `ROUTINE` · valor de 1–50 · unicidad de `(profile_id,type,value_key)`. |
| `category` | `id INTEGER`, `name TEXT`, `name_key TEXT` | PK `id` · nombre de 1–50 y clave normalizada única. |
| `pictogram` | `id INTEGER`, `label TEXT`, `label_key TEXT`, `source TEXT`, `external_id INTEGER?`, `image_path TEXT`, `media_type TEXT`, `attribution TEXT?`, `generation_provider TEXT?` | PK autoincremental · etiqueta de 1–100 · ruta única · par `(source,external_id)` único cuando la referencia existe. ARASAAC requiere ID positivo y atribución. Las imágenes propias o generadas se guardan con `source=CUSTOM` y referencia externa nula. |
| `pictogram_category` | `pictogram_id INTEGER`, `category_id INTEGER` | PK compuesta y ambas FKs con cascada. Índice por categoría. Borrar una categoría disocia los recursos. |
| `routine` | `id INTEGER`, `profile_id INTEGER`, `name TEXT`, `description TEXT`, `created_at TEXT`, `updated_at TEXT` | PK autoincremental · FK de perfil restringida · nombre de 1–100 y descripción de hasta 500, que admite cadena vacía. |
| `administrator` | `id INTEGER`, `password_hash BLOB`, `salt BLOB`, `failures INTEGER`, `attempt_deadline REAL`, `token_digest BLOB?`, `session_expires_at REAL?` | PK fija en 1, contador entre 0 y 5, huella y expiración presentes o ausentes en conjunto. Sin FK a perfil. |
| `routine_step` | `id INTEGER`, `routine_id INTEGER`, `pictogram_id INTEGER`, `position INTEGER`, `label TEXT` | PK `id` · FK de rutina con cascada y FK de pictograma restringida · índice por pictograma · posición de 1–12 única por rutina y etiqueta obligatoria de 1–100. |

Por ejemplo, «Agua» puede asociarse con «Alimentación» e «Higiene» mediante dos filas de la tabla de unión y aparecer varias veces mediante referencias de pasos distintos. Borrar una categoría elimina solo sus asociaciones.

El signo `?` indica columnas que admiten `NULL`. El [DDL versionado](../backend/scaa_backend/migrations/) define la representación física.

## CRUD y responsabilidades

| Caso / componente | Operaciones de aplicación | Garantías de SQLite |
|---|---|---|
| CU01 · `ProfileRepository` | GET consulta y PUT crea o reemplaza alias y contexto. Pydantic valida y la aplicación calcula la clave normalizada. El menú permite editar o quitar elementos de contexto al guardar el conjunto. | Claves, tipo, longitudes, unicidad y commit atómico del perfil y sus elementos. |
| CU02 · `Catalog` y `catalog_api` | Buscar, consultar imágenes y categorías, crear tras aprobación, cambiar etiqueta/asociaciones y eliminar. La aplicación verifica formato/tamaño, atribución y prueba de procedencia. | Unicidad de referencia ARASAAC, ruta y categoría normalizada, FKs del N:M y restricciones de origen. |
| CU03 · `RoutineRepository` y `RoutineApproval` | Crear, consultar, reemplazar y borrar. La API exige confirmación de rutina, orden consecutivo, al menos un paso y aprobación de la imagen de cada paso. | Existencia de recursos, rango y unicidad de posición. Cascada de pasos al eliminar rutina y restricción al eliminar un recurso en uso. |
| CU04 · `recommendations` y editor de CU02 | Consultar contexto confirmado, depurar propuestas y usar la operación de alta del catálogo al aceptar. Rechazar descarta la sugerencia. | Persistencia e integridad del recurso al aprobar. |
| CU05 · `CatalogStore` y `RoutineStore` | Consultar recursos y rutinas guardados. La voz se reproduce desde el dispositivo. | Integridad de las relaciones recuperadas. La lectura del archivo corresponde al catálogo. |

`Catalog.delete` busca las rutinas dependientes dentro de `BEGIN IMMEDIATE` y comunica el 409 estructurado con IDs y nombres. La FK refuerza la restricción. La aplicación calcula las claves de comparación y aplica las reglas de aprobación. SQLite conserva claves y relaciones incluso si una operación interna intenta saltarse esas reglas. Véase la [evidencia de integridad](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales).

## Migraciones, archivos y recuperación

| Versión | Cambio |
|---|---|
| 001 | Perfil y contexto. |
| 002 | Catálogo, categorías y asociación N:M. |
| 003 | Rutinas, pasos, FKs e índice de dependencias. |
| 004 | Proveedor de generación opcional sin reconstruir tablas. |
| 005 | Credencial, limitación de intentos y sesión administrativa por entorno. |

`migrate` aplica scripts en orden y registra la versión con `PRAGMA user_version` dentro de la transacción. Una base más reciente se rechaza. Cada conexión activa `PRAGMA foreign_keys = ON`. Los entornos tienen registros y archivos separados. El fichero SQLite es `<SCAA_DATA_ROOT>/<SCAA_ENV>/scaa.sqlite3` y las imágenes residen en `pictograms/` dentro del mismo entorno. Los nuevos directorios de entorno e imágenes se crean con modo máximo 0700 y sus archivos con 0600 en macOS. Revisar permisos de rutas existentes al desplegar.

El backend valida bytes, administra nombres UUID y admite PNG, JPEG o WebP estáticos de hasta 5 MiB y 16 megapíxeles. El archivo y la transacción SQL comparten una unidad de trabajo coordinada por `Catalog.write_transaction`. La descarga externa se hace antes de abrirla. Se crea el archivo en exclusión y se sincroniza antes del commit. Si falla la operación, el código revierte filas y compensa archivos nuevos. En un borrado, el archivo se renombra a `.deleted` antes del commit y se restaura ante rollback. Después de confirmar se limpia. Al arrancar, `recover_files` restaura archivos pendientes de borrado que conservan referencia y retira residuos gestionados sin referencia. Los archivos ausentes sin copia no se regeneran en ese proceso. Respaldar y restaurar la base y el directorio como un conjunto coherente con las escrituras detenidas.

Para imágenes generadas, SQLite mantiene `source=CUSTOM` con `generation_provider=stable-diffusion.cpp` y la API proyecta `source=AI`. La prueba de origen vincula los bytes al proceso de FastAPI que emitió la propuesta y se valida al confirmar. [ADR-027](decisions.md#adr-027--habilitar-generación-de-imágenes-mediante-adaptador-optativo) · [Evidencias de persistencia](evidence/iteration-5/README.md)
