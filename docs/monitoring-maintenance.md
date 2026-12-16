# Manual de monitorización y mantenimiento

Aplicable al despliegue local en macOS. Ejecuta los controles desde el Mac anfitrión. Selecciona el puerto y entorno en uso. Las sondas de disponibilidad son de lectura. Para medir inferencia, usar entradas sintéticas y el entorno aislado documentado. [Topología y límites](architecture.md#despliegue-implementado)

## Disponibilidad de servicios

```sh
api_url=http://127.0.0.1:8015
ollama_url=http://127.0.0.1:11434

curl -fsS --max-time 5 "$api_url/api/v1/health"
curl -fsS --max-time 5 "$ollama_url/api/version"
curl -fsS --max-time 5 "$ollama_url/api/ps"
curl -fsS --max-time 10 -o /dev/null -w 'ARASAAC HTTP %{http_code} · %{time_total}s\n' \
  https://api.arasaac.org/api/pictograms/es/search/agua
```

Para la ejecución por CPU, ajustar `ollama_url` al puerto configurado. Si el proveedor de imágenes está habilitado, comprobar el endpoint configurado y confirmar que devuelve un modelo. Esta consulta verifica disponibilidad del proveedor. La generación real se verifica con el [escenario I5-M05](evidence/iteration-5/manual-check.md).

```sh
image_url=http://127.0.0.1:1234
curl -fsS --max-time 5 "$image_url/sdcpp/v1/models/status"
```

La salud de FastAPI indica que responde. Ollama `/api/ps` reporta modelos cargados, con `size` y `size_vram` si están presentes. Una lista vacía puede ser normal cuando aún no se ha solicitado inferencia. Comparar el modelo activo con el configurado sin volcar otras variables del proceso.

## Latencia, recursos y registros

- Para medir el tiempo de respuesta de una sonda HTTP, usar `curl -w '%{http_code} %{time_total}\n'`. Para inferencia usar la [sonda real aislada](development-setup.md#validación-integral-del-mvp), que registra el tiempo del modelo y el del endpoint. Identificar si el modelo estaba cargado, dispositivo y cuantización. Distinguir inferencia, asociación y red antes de atribuir un retraso. [Mediciones conservadas](evidence/iteration-5/mvp-validation.md#ollama-y-alcance-de-la-evidencia)
- Usar `top -l 1 -o cpu`, `vm_stat` y `memory_pressure -Q` para contrastar CPU, memoria y presión del host. Para GPU, consultar **Historial de GPU** en Monitor de Actividad y contrastar el modo de ejecución con los registros de Ollama. La memoria informada por Ollama corresponde a la carga del modelo y es distinta de la presión total de macOS.
- Desde la raíz, usar `df -h .` y `du -sh .localdata/demo` para comprobar disco disponible y uso del entorno seleccionado. Verificar también el volumen de modelos y el destino de copias si son distintos.
- Consultar la salida de Uvicorn, la terminal de Flutter y la salida del proceso que sirve Ollama o las imágenes. Registrar componente, escenario, ruta de API, código y síntoma. Mantener fuera de los registros compartidos el perfil, las transcripciones, secretos e imágenes privadas. Los archivos y ejemplos sintetizados deben permanecer fuera de Git si contienen información de uso local.

## Integridad de SQLite e imágenes

**Precondición:** detener las escrituras para comparar una instantánea coherente del índice y sus archivos. Ejecutar desde la raíz, con `SCAA_CHECK_DIR` apuntando a la carpeta del entorno que se desea inspeccionar. El ejemplo solo lee y distingue imágenes faltantes, archivos gestionados sin registro y residuos de supresión. Ignora archivos de otros tipos, que requieren revisión aparte.

```sh
SCAA_CHECK_DIR="$PWD/.localdata/demo" .venv/bin/python - <<'PY'
import os
import re
import sqlite3
from contextlib import closing
from pathlib import Path

root = Path(os.environ["SCAA_CHECK_DIR"]).resolve()
images = root / "pictograms"
if not images.is_dir():
    raise SystemExit(f"No existe el directorio de imágenes: {images}")
database = root / "scaa.sqlite3"
with closing(sqlite3.connect(database.as_uri() + "?mode=ro", uri=True)) as db:
    integrity = [row[0] for row in db.execute("PRAGMA integrity_check")]
    foreign_keys = list(db.execute("PRAGMA foreign_key_check"))
    registered = {row[0] for row in db.execute("SELECT image_path FROM pictogram")}

managed = re.compile(r"[0-9a-f]{32}\.(?:png|jpg|webp)(?:\.deleted)?")
files = {item.name for item in images.iterdir()
         if item.is_file() and managed.fullmatch(item.name)}
tombstones = {name for name in files if name.endswith(".deleted")}
available = files - tombstones
print("Integridad:", integrity)
print("Violaciones de claves foráneas:", foreign_keys)
print("Imágenes faltantes:", sorted(registered - available))
print("Archivos gestionados sin registro:", sorted(available - registered))
print("Supresiones pendientes:", sorted(tombstones))
if integrity != ["ok"] or foreign_keys or registered != available or tombstones:
    raise SystemExit(1)
PY
```

El estado esperado es `ok` y listas vacías. Si aparecen diferencias, conservar las bases y archivos, revisar su procedencia y seguir el [procedimiento de recuperación](operating-procedures.md#fallos-de-inferencia-servicios-externos-y-datos). [Convenciones y compensación](data-model.md#migraciones-archivos-y-recuperación)

## Diagnóstico y recuperación

| Hallazgo | Diagnóstico y respuesta | Control posterior |
|---|---|---|
| FastAPI no responde | Revisar `lsof -nP -iTCP:8015 -sTCP:LISTEN`, host/puerto del cliente y logs de arranque. Confirmar qué proceso tiene el puerto antes de actuar. | Salud en el Mac y acceso desde el simulador. |
| Ollama no responde o no carga | Consultar versión, modelos instalados y logs. Si Metal falla, repetir el arranque desde Terminal de macOS o usar una instancia CPU separada. Mantener creación manual disponible. | Salud del servicio y generación sintética en entorno aislado. |
| ARASAAC falla o devuelve vacío | Distinguir indisponibilidad HTTP de ausencia de resultados. Verificar conectividad y un término sintético. Usar recursos locales mientras se recupera. | Búsqueda reproducible con un término conocido. |
| El proveedor de imágenes falla | Revisar modelo cargado, URL, puerto, memoria, estado de trabajo y timeout. Tras cancelar o expirar, volver al catálogo o a la importación. | Estado del modelo y comprobación en entorno aislado antes de habilitarlo. |
| SQLite o imágenes inconsistentes | Detener escrituras y conservar el conjunto. Comprobar integridad y restaurar en otra raíz si hace falta. | Reabrir una copia compatible y comprobar las referencias y los flujos esenciales. |

[Copia, restauración y reversión](operating-procedures.md#copia-y-restauración) · [Evidencia de fallos, permisos e integridad](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales)

## Mantenimiento de dependencias

Usar `.venv/bin/python -m pip check` y `flutter doctor -v` para identificar incompatibilidades. Comparar el entorno con [la instalación comprobada](development-setup.md#instalación-reproducible-del-incremento) y los archivos bloqueados del checkout. Preparar cambios de dependencias en un entorno separado, verificar sus pruebas e integraciones y conservar el procedimiento de reversión. Revisar antes de una actualización de modelos o del proveedor las licencias, espacio disponible y memoria.

## Monitorización objetivo

El MVP dispone de sondas y diagnósticos locales. En producción se propone añadir métricas de saturación y latencia p50/p95, errores por dependencia, presión de cola, trazas con identificadores sin datos personales, alertas, auditoría y verificación de copias. Los umbrales se derivarán de mediciones bajo carga y objetivos de recuperación aprobados. [Arquitectura operacional objetivo](operational-target.md)

## Diagnóstico de acceso administrativo

- Un 401 al consultar perfil o modificar recursos indica que falta un Bearer vigente. Vuelve a iniciar sesión en Flutter. Un 429 al iniciar sesión señala el bloqueo temporal. El catálogo aprobado sigue disponible.
- Si el inicio de sesión devuelve 503, verificar credencial configurada y permisos del entorno con `ls -lde`. Si devuelve 403 desde otro dispositivo, verificar HTTPS y el certificado. No registrar contraseñas, Bearer ni cuerpos de autenticación en Uvicorn, el proxy o las trazas.
- Si el cliente perdió conectividad al cerrar la sesión, revisa la red. La sesión anterior expira automáticamente o se revoca al iniciar otra. [Contrato y almacenamiento](administration-security.md#contrato-y-almacenamiento)
