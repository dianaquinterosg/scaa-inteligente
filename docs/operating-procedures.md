# Procedimientos operativos del MVP

La persona cuidadora o profesional administra el contenido desde Flutter. La persona operadora del Mac mantiene los servicios y los datos. Para introducir datos de ejemplo, usar un entorno `test` separado. El [manual de usuario](user-guide.md) describe los controles de la interfaz.

## Operación funcional

| Objetivo y responsable | Precondiciones y entradas | Pasos y resultado esperado | Controles, evidencia y recuperación |
|---|---|---|---|
| Configurar perfil y contexto · Administración | Backend disponible, alias y contexto de uso | Iniciar sesión con la contraseña administrativa. Editar perfil, revisar campos y guardar. Volver a abrirlo para comprobar su recuperación. | Usar datos mínimos. Si falla el guardado, conservar el perfil anterior y revisar el error. [CU01](evidence/iteration-1/manual-check.md) |
| Incorporar y clasificar pictogramas · Administración | Término, recurso local o imagen propia. Internet si se consulta ARASAAC | Buscar en catálogo y luego en ARASAAC, cuando proceda. Abrir la vista previa, ajustar etiqueta, asignar categorías y confirmar. Verificar recuperación en el filtro elegido. | Revisar duplicados y procedencia. Si falla ARASAAC, usar catálogo o importación. [CU02](evidence/iteration-2/results.md) |
| Revisar una imagen propuesta · Administración | Vista previa disponible. Para IA, proveedor habilitado | Verificar correspondencia de imagen y etiqueta, revisar categorías, aprobar o cancelar. Solo la aprobación incorpora la imagen con su procedencia. | Rechazar imágenes incorrectas. Si el proveedor rechaza o expira una tarea, usar un recurso existente o propio. [Cobertura y comprobaciones reales pendientes](evidence/iteration-5/mvp-validation.md#estado-de-cobertura) |
| Crear y mantener rutinas · Administración | Descripción o lista de acciones y catálogo accesible | Generar o crear manualmente, revisar orden, editar y aprobar los pictogramas. Confirmar el guardado. Reabrir la rutina y verificar la secuencia. | Ante fallo de inferencia, usar el editor manual. Para eliminar un pictograma referenciado, sustituir sus usos y guardar primero las rutinas afectadas. [CU03](evidence/iteration-3/results.md) · [Sonda real](evidence/iteration-5/mvp-validation.md#cu01cu03--persistencia-y-recuperación) |
| Administrar recomendaciones · Administración | Contexto confirmado y servicios disponibles | Solicitar sugerencias, revisar imagen y etiqueta, aceptar mediante el editor o rechazar cada una. Verificar que solo el recurso aprobado se agregue al catálogo. | Si no hay contexto, completarlo. Si no hay candidatos pertinentes, usar el catálogo y las alternativas de CU02. [CU04](evidence/iteration-5/mvp-validation.md#cu04--evidencia-real-y-revisión-inicial) |
| Utilizar la interfaz comunicativa · Persona usuaria o cuidadora | Modo visualización y recursos aprobados | Filtrar pictogramas, abrir una rutina, recorrer sus pasos y tocar las imágenes para escuchar las etiquetas. | Verificar volumen, orden y legibilidad en ambas orientaciones. La voz real y VoiceOver deben comprobarse en el dispositivo. [Checklist](evidence/iteration-5/manual-check.md) |

## Inicio, disponibilidad y detención

**Responsable:** operación del Mac. **Entrada:** checkout, entorno de datos, puerto y modelo aprobados. Comprobar que el directorio corresponde al entorno previsto. Arrancar Ollama, el proveedor de imagen si aplica y FastAPI según la [guía de instalación](development-setup.md#validar-la-iteración-5-en-el-simulador). Consultar salud antes de abrir Flutter y verificar que el cliente use el mismo host y puerto. Al finalizar, salir de Flutter con `q` si se lanzó con `flutter run` y detener Uvicorn y los proveedores dedicados con `Ctrl+C` en sus terminales, cuando no atiendan a otros clientes. Confirmar que el puerto de FastAPI queda libre. Si falla el inicio, anotar la etapa y seguir el [diagnóstico por componente](monitoring-maintenance.md#diagnóstico-y-recuperación). La [sonda del MVP](evidence/iteration-5/mvp-validation.md) registra el arranque y la recuperación de datos.

## Fallos de inferencia, servicios externos y datos

**Responsable:** operación del Mac, en coordinación con administración. **Entrada:** operación afectada y estado del servicio. Comprobar el servicio concreto y su timeout en [monitorización](monitoring-maintenance.md). Ante un fallo de Ollama, mantener disponible el editor manual. Ante un fallo de ARASAAC o del proveedor de imágenes, usar el catálogo o importar una imagen propia. Al recuperar el servicio, validar con datos sintéticos antes de reintentar. Si se interrumpió una aprobación, consultar el catálogo o la rutina antes de repetirla.

Si aparecen registros sin imagen, archivos inesperados o errores de SQLite, detener las escrituras, conservar una copia del conjunto y ejecutar los [controles de integridad](monitoring-maintenance.md#integridad-de-sqlite-e-imágenes). Revisar los registros de arranque y reproducir en una copia aislada antes de intervenir. Una violación de claves foráneas o una imagen referenciada ausente requiere restauración o reparación verificada del conjunto. El [modelo de datos](data-model.md) describe la compensación y los límites del mecanismo; la [sonda y la regresión](evidence/iteration-5/mvp-validation.md#regresión-de-cierre) registran comprobaciones de integridad y recuperación.

## Copia y restauración

**Responsable:** operación del Mac. **Precondiciones:** directorio absoluto confirmado, Uvicorn detenido para congelar escrituras, espacio suficiente y destino privado en almacenamiento protegido. **Entrada:** directorio completo del entorno, incluido SQLite, archivos auxiliares que existan e imágenes. Registrar por separado SHA, entorno y configuración necesaria sin incluir secretos.

Desde la raíz del repositorio, ajustar `source_env` para que apunte al directorio del entorno correcto. Este ejemplo selecciona `demo`. La copia se realiza en un directorio nuevo.

```sh
source_env="$PWD/.localdata/demo"
test -f "$source_env/scaa.sqlite3" && test -d "$source_env/pictograms" && (
  umask 077
  backup_root=$(mktemp -d "$HOME/scaa-backup.XXXXXX") || exit 1
  ditto "$source_env" "$backup_root/demo" || exit 1
  diff -qr "$source_env" "$backup_root/demo" || exit 1
  printf 'Copia verificada: %s\n' "$backup_root/demo"
)
```

Para restaurar, usar una ruta de copia de confianza y crear una raíz aparte. El backend de verificación debe conservar el nombre del entorno que aparece en la copia.

```sh
backup_env='/ruta/privada/a/scaa-backup/demo'
test -f "$backup_env/scaa.sqlite3" && test -d "$backup_env/pictograms" && (
  umask 077
  restored_root=$(mktemp -d "$HOME/scaa-restore.XXXXXX") || exit 1
  ditto "$backup_env" "$restored_root/demo" || exit 1
  diff -qr "$backup_env" "$restored_root/demo" || exit 1
  printf 'SCAA_DATA_ROOT para verificar: %s\n' "$restored_root"
)
```

Verificar la copia restaurada con los [controles de integridad](monitoring-maintenance.md#integridad-de-sqlite-e-imágenes). Luego arrancar con el código compatible, `SCAA_ENV=demo` y `SCAA_DATA_ROOT` apuntando a esa raíz, en loopback y puerto separado. Comprueba salud, perfil, categorías, imágenes y rutinas previamente aprobadas antes de cambiar la configuración de uso. Si falla una comprobación, conservar ambos conjuntos y revisar la versión y el contenido de la copia. La recuperación registrada corresponde a reabrir SQLite con sus archivos. La ejecución del procedimiento completo de copia y restauración queda por comprobar.

## Actualización y reversión

**Responsable:** operación del Mac. **Entrada:** SHA nuevo, SHA actual, archivos de dependencias y copia comprobada del entorno. Detener el backend, preparar la versión nueva en otro checkout e instalar sus dependencias fijadas según el [manual de instalación](development-setup.md). Arrancar primero sobre una copia del entorno. El arranque puede aplicar migraciones. Comprobar salud, versión de esquema, integridad, disponibilidad de imágenes y recorridos esenciales antes de cambiar de checkout y configuración.

Para volver a una versión anterior, detener la nueva, recuperar el checkout previo y usar una copia previa compatible con su esquema. Conservar por separado cualquier dato creado tras la actualización y evaluar su recuperación. Verificar antes de volver a abrir el acceso al cliente. [Migraciones y compensación](data-model.md) · [Estado de comprobaciones](technical-closure.md#condiciones-para-el-cierre-de-validación)

## Procedimientos de producción propuestos

La [arquitectura objetivo](operational-target.md#disponibilidad-seguridad-y-recuperación) contempla runbooks de reconfiguración del balanceador, conmutación de la base, drenaje de trabajadores y restauración coordinada de objetos y datos. Su ejecución depende de que existan los servicios, permisos de operación, monitorización y copias compatibles del despliegue objetivo.


## Credencial y sesión administrativa

**Responsable:** persona operadora del Mac. **Entrada:** entorno elegido, propietario de archivos y contraseña exclusiva. Detener el backend antes de preparar o restaurar una base existente. Verificar permisos y usar el [comando de configuración](development-setup.md#configurar-la-credencial-administrativa). Comprobar que la consulta sigue disponible sin credencial y que el acceso directo a perfil devuelve 401. En caso de pérdida o cambio de responsable, usar el reemplazo explícito desde el Mac. Al restaurar una copia, reemplazar la contraseña en la raíz restaurada antes de abrir el acceso para invalidar cualquier sesión incluida en la copia. [Verificaciones](evidence/administrative-security/README.md)
