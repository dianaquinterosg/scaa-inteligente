# Preparación y ejecución de desarrollo

## Demo v0.3.0 en el simulador de iPad

El recorrido utiliza FastAPI y SQLite en el Mac, Ollama con Qwen3 4B Instruct y el cliente Flutter en Device Hub. El entorno de la regresión usó Python 3.13.7, Flutter 3.47.1, Dart 3.13.1, Xcode 27.2 y Ollama 0.40.17, con el runtime de iPad instalado. ARASAAC requiere conexión a Internet.

### Preparar el código y las dependencias

```sh
git clone --branch v0.3.0 --single-branch https://github.com/dianaquinterosg/scaa-inteligente.git
cd scaa-inteligente
python3.13 -m venv .venv
.venv/bin/python -m pip install -r backend/requirements-lock.txt
(cd frontend && flutter pub get)
```

### Terminal 1 · Ollama y FastAPI

Inicia Ollama en el Mac. Si el modelo aún no está instalado, ejecuta `ollama pull qwen3:4b-instruct`. Desde la raíz del proyecto, precarga el modelo y arranca el backend con el perfil validado.

```sh
curl -fsS http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3:4b-instruct","keep_alive":"10m"}'

SCAA_ENV=demo SCAA_DATA_ROOT=.localdata \
  OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=linguistic OLLAMA_TIMEOUT=60 \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

La base queda en `.localdata/demo/scaa.sqlite3`. En otra terminal, `curl -fsS http://127.0.0.1:8015/api/v1/health` debe devolver `status=ok`, `database=ok` y `environment=demo`.

### Terminal 2 · Flutter y Device Hub

En Xcode, abre Device Hub, selecciona **iPad (A16)** y pulsa **Start** si está apagado. Desde la raíz del proyecto, entra a `frontend`, identifica el simulador con `flutter devices` y usa su identificador.

```sh
cd frontend
flutter devices
flutter run -d "<ID del simulador iPad>" \
  --dart-define=API_BASE_URL=http://localhost:8015
```

La app abre en visualización. Para crear el perfil de demo y probar una rutina, confirma el acceso a administración, guarda un alias y entra en **Rutinas → Crear rutina → Generar propuesta**. Revisa la secuencia, selecciona los pictogramas pendientes y confirma antes de guardar. El [registro de Iteración 4](evidence/iteration-4/README.md) reúne el recorrido y su aprobación final en Device Hub. La instalación en iPad físico queda pendiente.

## Estructura

```text
backend/
  scaa_backend/   # configuración, API, persistencia e integraciones
  tests/         # pruebas de la base técnica
  scripts/       # sondas reales de ARASAAC y Ollama
frontend/        # cliente Flutter con destino iOS
docs/evidence/   # comandos, resultados y limitaciones observadas
```

## Entorno Python

Solo en un checkout nuevo que todavía no tenga `.venv`, desde la raíz del repositorio y con Python 3.13 (verificado con 3.13.7 ARM64):

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r backend/requirements-lock.txt
cp backend/.env.example backend/.env
```

El entorno `.venv` ya existe en este Mac. No volver a crearlo para ejecutar los comandos siguientes. El archivo de versiones fijadas incluye dependencias de desarrollo y pruebas. Para instalar por separado, las dependencias directas están en `requirements.txt` y `requirements-dev.txt`. La reconstrucción desde cero con el archivo de versiones todavía no se ejecutó en una segunda máquina.

## Backend

Desde la raíz:

```sh
.venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend --env-file backend/.env --host 127.0.0.1 --port 8000
```

Durante la comprobación inicial se utilizó `backend/.env.example` directamente con `--env-file`; no se necesita información secreta. Se comprobó HTTP 200 en `http://127.0.0.1:8000/api/v1/health`, con estado y SQLite disponibles. La API expone GET y PUT `/api/v1/profile` para CU01; Para CU02, las rutas de pictogramas y categorías se describen en el [contrato](evidence/iteration-2/design.md).

`SCAA_ENV` admite `dev`, `test` o `demo`. Bajo `SCAA_DATA_ROOT` se crea un directorio por entorno y una base `scaa.sqlite3` distinta. Por defecto se utiliza `.localdata/` en la raíz. Al iniciar se aplican las migraciones 001 de perfil, 002 de catálogo, 003 de rutinas 004 de procedencia de imágenes y 005 de administración, según la versión de la base. Las conexiones activan claves foráneas y cierran la transacción con commit o rollback.

La demo usa `SCAA_ENV=demo` y las pruebas utilizan directorios temporales aislados.

```sh
cd backend
../.venv/bin/python -m pytest -q
```

## Flutter

```sh
cd frontend
flutter pub get
flutter analyze
flutter test --reporter expanded
```

Estos tres comandos pasaron en este entorno. Se conserva `pubspec.lock`. El cliente usa `dart:io` para HTTP y tiene destino iOS; no se preparó una versión web.

Con el backend abierto en otra Terminal, desde `frontend`:

```sh
dart run tool/check_backend.dart
```

Esta sonda usa el transporte HTTP compartido y pasó contra el backend real. El recorrido de salud se comprobó en iPad en Iteración 0; CU01 tiene además una sonda HTTP real aislada, descrita más abajo.

Para compilar y ejecutar en el simulador existente desde Terminal normal:

```sh
flutter build ios --simulator --debug --no-codesign
flutter run -d A8EF03DC-81E7-4B9A-AD7E-F9E4235468FC --dart-define=API_BASE_URL=http://localhost:8000
```

La compilación iOS encontró bloqueos de cachés y CoreSimulatorService dentro de la sesión restringida. La persona usuaria ejecutó después `flutter run` desde Terminal normal y confirmó mediante su salida el build y el arranque, junto con HTTP 200 en el backend. Consultar los [resultados](evidence/iteration-0/test-results.md). La persona usuaria confirmó «Servidor disponible» en la pantalla de salud de Iteración 0. La aplicación inicia en visualización. Para configurar el perfil por primera vez, configura la [credencial administrativa](#configurar-la-credencial-administrativa) e inicia sesión desde «Acceso de administración». Consulta el [recorrido de Iteración 4](evidence/iteration-4/manual-check.md) para validar el incremento.

El identificador `com.example.scaaInteligente` es el valor provisional del generador Flutter; debe definirse el identificador definitivo antes de distribución. Los iconos son los del esqueleto generado, no una identidad gráfica final.

## Conectividad local

Por defecto, el cliente consulta `http://localhost:8000`. En el simulador iOS corresponde al Mac anfitrión. Para otro servidor se utiliza `--dart-define=API_BASE_URL=...`.

En un iPad físico, localhost corresponde al propio iPad. Ese escenario requiere un backend accesible en la red local, una URL HTTPS del Mac con certificado válido, firma y permisos del dispositivo; no se ha verificado todavía. No utilizar una IP inventada ni exponer el servidor a Internet para resolver esta conexión.

El cliente declara acceso a red local y `NSAllowsLocalNetworking`; no se habilitó una excepción general para todas las conexiones HTTP. El arranque comprobado del backend se limita a `127.0.0.1`.

## Sondas reales de servicios

Con Ollama abierto y el modelo descargado:

```sh
.venv/bin/python backend/scripts/probe_integrations.py --output docs/evidence/otra-ejecucion-integraciones.json
```

Ejecutar desde la raíz; el ejemplo permite elegir un archivo nuevo. La sonda rechaza sobrescribir evidencia existente. `--service arasaac` o `--service ollama` permite comprobar un solo servicio. Carga `backend/.env` si existe, respetando las variables de entorno explícitas.

La ejecución real inicial está en [bootstrap-integrations.json](evidence/iteration-0/integrations/bootstrap-integrations.json): búsqueda ARASAAC y descarga de imagen, más tres generaciones Ollama con validación Pydantic y posiciones consecutivas. Ningún resultado se incorpora al catálogo ni se guarda como rutina aprobada. El modelo es provisional; la evaluación de calidad continúa pendiente.

## Gestión de configuración

`.env`, bases SQLite, cachés, builds, `.venv` y trabajo temporal están excluidos de Git. Los archivos de ejemplo y versiones quedan disponibles para revisión. La preparación no modifica el alcance del SRS ni crea tags o releases.

## Cierre de Iteración 0

La persona usuaria cerró funcionalmente la preparación técnica tras confirmar «Servidor disponible» en el iPad. Las [evidencias de Iteración 0](evidence/iteration-0/README.md) organizan versiones, comandos, pruebas y limitaciones por alcance y commit asociado.

## Comprobar CU01 sin modificar el perfil real

Desde la raíz:

```sh
.venv/bin/python backend/scripts/run_profile_probe.py --output docs/evidence/iteration-1/cu01/otra-sonda-http.json
```

El ejecutor crea un backend de prueba y datos temporales aislados, usa el cliente Dart real y detiene su propio proceso al terminar. No modifica el perfil dev/demo ni el backend que la persona usuaria tenga abierto. Rechaza sobrescribir resultados anteriores.

Para probar manualmente CU01, reiniciar el backend anterior y realizar hot restart (`R`) en la Terminal de Flutter. Seguir la [lista de aceptación manual](evidence/iteration-1/manual-check.md). Las versiones de dependencias no cambiaron respecto a Iteración 0.

Para el selector nativo de archivos y el recorrido de CU02, consultar la [lista de iPad](evidence/iteration-2/manual-check.md). Es necesario volver a ejecutar Flutter con el plugin instalado.

## Ejecutar CU03

Configurar `OLLAMA_BASE_URL` con una dirección local de loopback. `OLLAMA_MODEL` selecciona el modelo y `OLLAMA_TIMEOUT` admite entre 1 y 120 segundos para la respuesta de inferencia. Usar el modelo provisional disponible `qwen2.5:1.5b` o uno configurado y verificado por el equipo. Arrancar Ollama en Terminal del sistema si no está en ejecución. La migración 003 se aplica al reiniciar FastAPI. La opción manual funciona también cuando el servicio de IA está caído.

Desde la raíz, la sonda usa un proceso HTTP y una base aislados:

```sh
.venv/bin/python backend/scripts/run_profile_probe.py --flow routine --output work/cu03/http-reproduccion.json
```

La revisión de la UI se realiza con el [protocolo del simulador](evidence/iteration-3/manual-check.md).

## Perfiles de ensayo anteriores

Con Ollama en ejecución y `qwen3:4b-instruct` instalado, inicia otro backend en un entorno aislado. Este comando selecciona una sola inferencia con el prompt alternativo del laboratorio.

```sh
SCAA_ENV=demo SCAA_DATA_ROOT="$(mktemp -d)" \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=alternate \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

Para probarlo en el simulador, inicia Flutter con `--dart-define=API_BASE_URL=http://localhost:8015` y configura un perfil de prueba. Para volver a la línea base, inicia el backend con `OLLAMA_MODEL=qwen2.5:1.5b` y `OLLAMA_PROMPT_PROFILE=baseline`. Ambas son las opciones predeterminadas. Consulta el [diagnóstico de generación](evidence/iteration-4/generation-quality.md) para conocer los resultados y límites del ensayo.

### Ensayo opcional con hasta cuatro pasos y filtro de ARASAAC

Para repetir la validación con propuestas breves en el puerto `8015`, detén el backend de prueba y arráncalo desde la raíz:

```sh
SCAA_ENV=demo SCAA_DATA_ROOT="$(mktemp -d)" \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=concise \
  SCAA_ROUTINE_EXTERNAL_MATCH=contextual \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

Reutiliza la ejecución de Flutter apuntada a `http://localhost:8015` y configura un alias de prueba si usas un directorio temporal nuevo. Para comparar solo la longitud, usa `SCAA_ROUTINE_EXTERNAL_MATCH=provider`. Para volver a la configuración del ensayo anterior, usa `OLLAMA_PROMPT_PROFILE=alternate` y `SCAA_ROUTINE_EXTERNAL_MATCH=provider`. Los [resultados de propuestas breves](evidence/iteration-4/concise-routines.md) detallan las omisiones y los pasos que quedaron pendientes de imagen.

### Perfil lingüístico con datos temporales

Para ejecutar el perfil experimental en el backend de prueba del puerto `8015`:

```sh
SCAA_ENV=demo SCAA_DATA_ROOT="$(mktemp -d)" \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=linguistic \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

Puedes precargar el modelo desde otra terminal antes de probar. El perfil mantiene el modelo residente durante diez minutos después de cada solicitud. [Documentación de Ollama sobre precarga y residencia](https://docs.ollama.com/faq#how-can-i-preload-a-model-into-ollama-to-get-faster-response-times)

```sh
curl -fsS http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3:4b-instruct","keep_alive":"10m"}'
```

Conserva Flutter apuntando al mismo puerto. El perfil genera de tres a cinco pasos. Comprueba si el primer pictograma coincide o si se seleccionó una alternativa. Para regresar al ensayo breve anterior, usa `OLLAMA_PROMPT_PROFILE=concise` y `SCAA_ROUTINE_EXTERNAL_MATCH=contextual`. Para regresar a los valores predeterminados usa `OLLAMA_MODEL=qwen2.5:1.5b`, `OLLAMA_PROMPT_PROFILE=baseline` y `SCAA_ROUTINE_EXTERNAL_MATCH=provider`.

## Validar la Iteración 5 en el simulador

Desde la raíz del repositorio, ejecutar con un directorio de datos separado. Ollama debe estar disponible en el puerto indicado y tener instalado `qwen3:4b-instruct`.

```sh
SCAA_I5_DATA=$(mktemp -d)
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_I5_DATA" PYTHONPATH=backend \
  .venv/bin/python -m scaa_backend.admin_cli
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_I5_DATA" \
  OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=linguistic \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

En la terminal de Flutter, desde `frontend`, arrancar con el simulador iniciado. Si existe un `flutter run` anterior, terminarlo antes de ejecutar, para que iOS compile los canales nativos nuevos.

```sh
flutter devices
flutter run -d A8EF03DC-81E7-4B9A-AD7E-F9E4235468FC \
  --dart-define=API_BASE_URL=http://localhost:8015
```

Abrir el [checklist de validación manual](evidence/iteration-5/manual-check.md). El dictado depende de permisos, micrófono, idioma y disponibilidad del reconocimiento local. Cualquier texto dictado queda editable antes de buscar o generar.

### Proveedor optativo de imágenes IA

El proveedor debe implementar la [API nativa de stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp/blob/master/examples/server/api.md), con un modelo de imagen local configurado y probado, y escucha exclusiva en loopback. Revisar la licencia del modelo y la pertinencia visual de las imágenes antes de habilitarlo para uso habitual. El ejemplo establece las variables que se agregan al comando de FastAPI después de comprobar el proveedor.

```sh
export SCAA_IMAGE_PROVIDER_URL=http://127.0.0.1:1234
export SCAA_IMAGE_TIMEOUT=90
curl -fsS "$SCAA_IMAGE_PROVIDER_URL/sdcpp/v1/models/status"
```

Al arrancar se aplican las migraciones pendientes, incluida 005 para administración. Antes de usar un directorio existente, conservar copia de la base y sus imágenes si se necesita volver a un backend anterior. Desde Pictogramas, abrir resultados de ARASAAC después de revisar el catálogo local y seleccionar **Ningún resultado me sirve · Generar con IA**. La opción aparece cuando se configuró el proveedor y la búsqueda externa respondió. Revisar la imagen, etiqueta y categorías y confirmar la incorporación al catálogo.

## Validación integral del MVP

Ejecutar desde Terminal del sistema en la raíz del proyecto. Abrir Ollama y comprobar el endpoint habitual antes de la sonda con SQLite temporal.

```sh
cd /Users/diana/Documents/Codex/scaa-inteligente
open -a Ollama
curl -fsS http://127.0.0.1:11434/api/version
mkdir -p work/mvp-closure
PYTHONPATH=backend .venv/bin/python backend/scripts/probe_mvp.py \
  > work/mvp-closure/probe-mvp.json
```

Si falla la carga de Metal, comprobar el resultado desde Terminal del sistema y revisar [el registro del servidor de Ollama](https://docs.ollama.com/troubleshooting). En un puerto separado puede repetirse la configuración probada por CPU, conservando el modelo y los parámetros del producto. En una terminal dedicada:

```sh
OLLAMA_HOST=127.0.0.1:11445 OLLAMA_MODELS="$HOME/.ollama/models" \
  OLLAMA_NOPRUNE=true OLLAMA_NO_CLOUD=1 OLLAMA_LLM_LIBRARY=cpu \
  LLAMA_ARG_DEVICE=none LLAMA_ARG_KV_OFFLOAD=0 \
  /Applications/Ollama.app/Contents/Resources/ollama serve
```

En una segunda terminal, desde la raíz:

```sh
PYTHONPATH=backend .venv/bin/python backend/scripts/probe_mvp.py \
  --ollama-url http://127.0.0.1:11445 > work/mvp-closure/probe-mvp-cpu.json
```

Para verificar la interfaz, seguir la [puesta en marcha con datos temporales](#validar-la-iteración-5-en-el-simulador) y el [checklist](evidence/iteration-5/manual-check.md). Si el backend de prueba usa la instancia CPU, sustituir su `OLLAMA_BASE_URL` por `http://127.0.0.1:11445`. Para comprobar los permisos de un entorno existente, revisar quién puede acceder a sus directorios de datos, SQLite e imágenes antes de exponer el backend a otro dispositivo. El desarrollo local utiliza loopback.

### Ensayo con Stable Diffusion 1.5

Candidato de validación local para Apple Silicon. Revisar la [licencia del checkpoint](https://huggingface.co/Comfy-Org/stable-diffusion-1.5) y autorizar la descarga de aproximadamente 2,18 GB antes de ejecutar. Guardar servidor, checkpoint e imágenes de prueba en `work/`.

```sh
scaa_sd="$PWD/work/mvp-closure/stable-diffusion"
mkdir -p "$scaa_sd/bin" "$scaa_sd/models/checkpoints"
curl -fL --retry 2 -o "$scaa_sd/server.zip" \
  'https://github.com/leejet/stable-diffusion.cpp/releases/download/master-1248-c48ce01/sd-master-c48ce01-bin-Darwin-macOS-26.7.3-arm64.zip'
curl -fL --retry 2 -o "$scaa_sd/models/checkpoints/v1-5-fp16.safetensors" \
  'https://huggingface.co/Comfy-Org/stable-diffusion-1.5/resolve/main/v1-5-pruned-emaonly-fp16.safetensors'
(
  cd "$scaa_sd"
  printf '%s\n' \
    '433e0b33288585e8db454cf8800b99713cc50ce34ced434c72a74e81e8070e55  server.zip' \
    'e9476a13728cd75d8279f6ec8bad753a66a1957ca375a1464dc63b37db6e3916  models/checkpoints/v1-5-fp16.safetensors' \
    | shasum -a 256 -c - &&
  ditto -x -k server.zip bin
)
"$scaa_sd/bin/sd-server" --version
```

En una terminal dedicada, arrancar el proveedor con el modelo local. Comenzar por Metal desde la sesión normal de macOS. Si el backend de Metal no está disponible, probar `--backend cpu` y medir el tiempo efectivo. Mantener el endpoint en loopback.

```sh
"$scaa_sd/bin/sd-server" \
  --listen-ip 127.0.0.1 --listen-port 1234 \
  --model-dir "$scaa_sd/models" --output-dir "$scaa_sd/output" \
  --model "$scaa_sd/models/checkpoints/v1-5-fp16.safetensors" \
  --backend metal
```

Confirmar que `curl -fsS http://127.0.0.1:1234/sdcpp/v1/models/status` devuelve un modelo configurado. Añadir `SCAA_IMAGE_PROVIDER_URL=http://127.0.0.1:1234` y `SCAA_IMAGE_TIMEOUT=120` a las variables del backend temporal de pruebas. Ejecutar I5-M05 con conceptos sintéticos, por ejemplo «taza azul con asa amarilla». Medir primero con Ollama sin un modelo residente y luego con Qwen3 residente. Registrar modelo, dispositivo, carga, latencia, pertinencia, defectos visuales y resultado de cancelar o aprobar. Usar una prueba independiente con `SCAA_IMAGE_TIMEOUT=1` para comprobar expiración y recuperación.

[Distribución estable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp/releases/tag/master-1248-c48ce01) · [Guía del servidor](https://github.com/leejet/stable-diffusion.cpp/blob/master/examples/server/README.md)


## Referencia operacional del incremento

Consultar la [topología implementada](architecture.md#despliegue-implementado) para ubicar procesos, cliente iPad y datos. Para reproducir la Iteración 5, usar el [arranque aislado del incremento](#validar-la-iteración-5-en-el-simulador) con un checkout de la implementación actual. El arranque de la sección inicial corresponde a la etiqueta histórica v0.3.0. Instalar primero las dependencias de backend y Flutter desde los archivos fijados en el checkout elegido.

`SCAA_ENV` y `SCAA_DATA_ROOT` identifican los datos de ejecución. `API_BASE_URL` configura el cliente Flutter. `OLLAMA_BASE_URL`, `OLLAMA_MODEL`, `OLLAMA_PROMPT_PROFILE` y `OLLAMA_TIMEOUT` configuran la inferencia de texto. `SCAA_IMAGE_PROVIDER_URL` y `SCAA_IMAGE_TIMEOUT` habilitan y limitan la integración optativa de imágenes. El adaptador ARASAAC usa sus endpoints HTTPS declarados en `ArasaacClient`.

## Instalación reproducible del incremento

La aplicación vigente incluye Iteración 5. El tag v0.3.0 identifica la demo histórica. El entorno observado para la validación integral fue macOS ARM64 sobre Apple M1 con 16 GB, Python 3.13.7, Flutter 3.47.1, Dart 3.13.1, Xcode 27.2 y Ollama 0.40.17. Son versiones comprobadas en el entorno registrado. Los mínimos de capacidad para otros equipos quedan por determinar. Se requiere espacio para Xcode y el runtime de iPad, los modelos y los datos. [Entorno y limitaciones comprobadas](evidence/iteration-5/mvp-validation.md)

### Preparar repositorio y servicios

Desde un directorio de trabajo, clonar el repositorio si aún no existe una copia. Para reproducir la misma implementación en otro equipo, fijar el SHA que se va a verificar y conservarlo junto al resultado. Desde la raíz del checkout:

```sh
python3.13 -m venv .venv
.venv/bin/python -m pip install -r backend/requirements-lock.txt
.venv/bin/python -m pip check
(cd frontend && flutter pub get)
flutter doctor -v
```

Las versiones exactas de paquetes Python y Flutter se conservan en [requirements-lock.txt](../backend/requirements-lock.txt) y [pubspec.lock](../frontend/pubspec.lock). Usar una distribución oficial de Ollama compatible, iniciar el servidor y comprobar `ollama list`. Si falta el modelo, `ollama pull qwen3:4b-instruct` lo obtiene del catálogo de Ollama. La ruta por GPU requiere acceso a Metal desde macOS. [Alternativa CPU comprobada](#validación-integral-del-mvp)

| Ajuste | Valor de ensayo o función |
|---|---|
| `SCAA_ENV`, `SCAA_DATA_ROOT` | Usar `test` con raíz temporal para verificar e introducir datos sintéticos. Para operar la demo persistente, comprobar explícitamente ruta y entorno antes de arrancar. |
| `OLLAMA_BASE_URL` | Loopback en `11434`. Para el proceso CPU de ensayo, apuntar al puerto separado `11445`. |
| `OLLAMA_MODEL`, `OLLAMA_PROMPT_PROFILE` | `qwen3:4b-instruct` y `linguistic` reproducen la configuración validada. Los valores de muestra generales se mantienen en [backend/.env.example](../backend/.env.example). |
| `OLLAMA_TIMEOUT`, `SCAA_ROUTINE_EXTERNAL_MATCH` | El ejemplo general conserva 60 s y `provider`. Mantener el perfil lingüístico y consultar su [criterio de asociación](traceability.md#ensayo-lingüístico-de-cu03). |
| `SCAA_IMAGE_PROVIDER_URL`, `SCAA_IMAGE_TIMEOUT` | URL vacía deja deshabilitada la opción. Un servidor local compatible y un modelo configurado habilitan el ensayo. El ejemplo general usa 90 s. [Configuración y aceptación](#proveedor-optativo-de-imágenes-ia) |
| `API_BASE_URL` | Definición de compilación de Flutter. Usar `http://localhost:8015` en el simulador del mismo Mac o la URL HTTPS del anfitrión para un iPad físico. |

El [arranque aislado](#validar-la-iteración-5-en-el-simulador) inicia FastAPI y aplica migraciones automáticamente, incluida 005. Comprueba `curl -fsS http://127.0.0.1:8015/api/v1/health`. Para preparar datos sintéticos, registra un alias de ensayo y contexto ficticio, incorpora recursos de ejemplo y crea una rutina siguiendo el [checklist](evidence/iteration-5/manual-check.md). La sonda de API también genera datos temporales. Mantener copias de la demo conforme al [procedimiento de copia y restauración](operating-procedures.md#copia-y-restauración).

### Simulador, Device Hub e iPad físico

1. En macOS, comprueba `xcode-select -p`, `xcodebuild -version` y `xcrun simctl list devices available`. Selecciona un iPad con runtime instalado mediante Device Hub o abre Simulator con `open -a Simulator`. Confirma el identificador con `flutter devices`.
2. Inicia Flutter con el [comando del incremento](#validar-la-iteración-5-en-el-simulador). Si quieres comprobar solo compilación, ejecuta `flutter build ios --simulator --debug --no-pub --dart-define=API_BASE_URL=http://localhost:8015` desde `frontend`. Abre la interfaz y verifica la conexión y el modo inicial.
3. Si CoreSimulator pierde conexión, comprueba la lista y abre el simulador desde una Terminal normal de macOS. Si SwiftPM falla al aplicar su sandbox en una sesión restringida, ejecuta la compilación desde esa Terminal con acceso a Xcode y a Simulator. Revisa la salida antes de ejecutar las comprobaciones nativas de voz. [Resultados y bloqueos observados](evidence/iteration-5/mvp-validation.md#regresión-de-cierre)
4. Para iPad físico, confirmar firma y equipo de desarrollo en Xcode, emparejar el dispositivo y comprobar que aparece en `flutter devices`. Conectar el Mac y el iPad a una LAN controlada. Configurar [HTTPS en la red privada](#https-para-ipad-físico). Desde el iPad, comprobar `/api/v1/health` antes de compilar con `flutter run -d ID_IPAD --dart-define=API_BASE_URL=https://NOMBRE_DEL_MAC:8443`. Mantener Ollama y el proveedor de imágenes en loopback y evitar exponer FastAPI públicamente.
5. Al probar dictado, concede permisos de micrófono y reconocimiento, comprueba que el idioma admita reconocimiento local y verifica que el texto quede editable. Comprueba síntesis y VoiceOver con el checklist. Si el iPad no conecta, revisar la red local, firewall, dirección y restricciones aplicables al tráfico HTTP de desarrollo.

El recorrido integrado desde Flutter en el simulador está documentado en la [validación visual](evidence/visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado). La instalación física sigue pendiente. [Checklist de aceptación](evidence/iteration-5/manual-check.md) · [Diagnóstico y monitorización](monitoring-maintenance.md)

## Configurar la credencial administrativa

Desde la raíz, con dependencias instaladas y una terminal privada, selecciona un entorno. Este ejemplo crea datos sintéticos separados de la demo. Usa la misma raíz y entorno para los dos comandos.

```sh
SCAA_AUTH_DATA=$(mktemp -d)
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_AUTH_DATA" PYTHONPATH=backend \
  .venv/bin/python -m scaa_backend.admin_cli
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_AUTH_DATA" \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

Para un entorno existente, respalda primero SQLite y sus imágenes. Con el backend detenido, comprueba propietario y ACL con `ls -lde` y verifica el directorio del entorno (0700) y SQLite (0600). El backend rechaza permisos amplios sobre esas dos rutas. Configura la contraseña desde la terminal. Usa `--replace` únicamente para cambiar una credencial existente y revocar su sesión. No copies la contraseña a `.env`. [Control de intentos y sesiones](administration-security.md)

### HTTPS para iPad físico

Usa una LAN controlada y un nombre de anfitrión resoluble desde el iPad. El certificado debe ser válido, incluir ese nombre y ser de confianza en iPadOS. El archivo de clave debe pertenecer a la persona operadora y tener modo 0600. Con un certificado y una clave ya provisionados, configura las opciones de Uvicorn `--host IP_PRIVADA_DEL_MAC --port 8443 --ssl-certfile RUTA_CERT --ssl-keyfile RUTA_CLAVE` en lugar de las opciones de escucha local. Restringe el puerto a la LAN autorizada. Si se emplea un terminador TLS, limita Uvicorn a loopback y confía cabeceras reenviadas únicamente desde ese intermediario. Mantén Ollama y el proveedor de imágenes en loopback. La conexión con un iPad físico se verifica según el [checklist de seguridad](evidence/administrative-security/README.md#validación-manual-pendiente).
