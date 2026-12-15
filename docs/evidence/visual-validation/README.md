# Validación visual del MVP en iPad simulado

**Referencia funcional:** `8854009`. **Entorno:** iPad (A16) en Device Hub, iPadOS 27.2, orientación vertical, FastAPI en loopback, SQLite temporal, Ollama 0.40.17 con `qwen3:4b-instruct` y perfil `linguistic` para rutinas, y ARASAAC. La consulta de Recomendaciones y los recorridos posteriores incluyen el ajuste visual de Flutter de esta publicación. [Índice de capturas](captures-index.md)

## Resultado del recorrido en iPad simulado

| Caso de uso | Criterio o aspecto observado | Resultado | Evidencia |
|---|---|---|---|
| CU01 · Perfil y contexto | Configuración inicial y guardado del perfil | El acceso administrativo abrió el formulario inicial. Se observó el guardado del alias y del contexto. Se añadió «Ir al colegio» como rutina frecuente antes de una consulta de recomendaciones. | [Formulario inicial](capturas/03a-configuracion-inicial.png). El guardado quedó observado en la interfaz, en capturas reservadas por privacidad. |
| CU02 · Búsqueda e incorporación | CA02.1, CA02.3–CA02.4, CA02.7–CA02.8 | Buscar «jabón» mostró alternativas de ARASAAC, vista previa atribuida, aprobación explícita y recurso guardado visible en el catálogo. | [Búsqueda](capturas/04-busqueda-pictograma.png) · [Vista previa](capturas/04a-revision-pictograma.png) · [Guardado](capturas/05-pictograma-aprobado.png) |
| CU02 · Clasificación | CA02.13, CA02.16–CA02.17, CA02.19, en el alcance observado | Se crearon «Animales» e «Higiene» y se asignaron a «Perro» y «jabón». El catálogo aplicó ambos filtros en administración y visualización. Se comprobó el resultado al reabrir el catálogo tras salir de administración. | [Categorías](capturas/05b-categorias-guardadas.png) · [Animales en visualización](capturas/12a-animales-comunicativo.png) · [Higiene en visualización](capturas/12b-higiene-comunicativo.png) |
| CU03 · Rutinas | CA03.1–CA03.4 y CA03.8–CA03.9 | La descripción «Lavarse las manos» produjo una propuesta de tres pasos con candidatos de ARASAAC. Se revisaron los pictogramas, se abrió la confirmación explícita y se recuperó la rutina desde el listado en visualización. La secuencia conservó las etiquetas de la propuesta. | [Generación](capturas/06c-generacion-en-curso.png) · [Propuesta](capturas/06-rutina-propuesta.png) · [Confirmación](capturas/07a-confirmacion-guardado.png) · [Listado](capturas/08-rutina-guardada.png) |
| CU04 · Recomendaciones | CA04.1 y CA04.3, recorrido de consulta, revisión y aprobación | La aplicación mostró sugerencias con etiquetas e imágenes de ARASAAC. Tras guardar «Ir al colegio» como rutina frecuente, se observó una sugerencia con esa etiqueta junto a otras como «A», «B» y «C». Se abrió su vista previa y después se verificó su incorporación al catálogo. | [Resultados](capturas/09b-recomendaciones-contexto-escolar.png) · [Revisión](capturas/10a-revision-recomendacion-ir-al-colegio.png) · [Incorporación](capturas/10-recomendacion-aprobada.png) |
| CU05 · Interfaz comunicativa | CA05.1 y CA05.2, alcance observado | El catálogo aprobado mantuvo «Ir al colegio» después del cierre de sesión. Ambas categorías filtraron sus pictogramas. El visor mostró tres pasos en orden horizontal, con etiquetas y controles de voz. La persona que ejecutó el recorrido confirmó que la voz se escuchó en el simulador. | [Catálogo](capturas/12-catalogo-comunicativo.png) · [Visor](capturas/13-rutina-comunicativa.png) |
| Seguridad administrativa | CA-S02 y CA-S03, en la interfaz | Se confirmó el acceso administrativo con la credencial de ensayo y el retorno a visualización mediante la acción de cierre. El nombre y los controles privados dejaron de mostrarse y el catálogo siguió disponible. | [Inicio comunicativo](capturas/01-inicio-comunicativo.png) · [Retorno](capturas/11-retorno-comunicativo.png) |

El arranque en Terminal normal de macOS permitió comprobar Ollama y Uvicorn. En la sesión restringida de terminal, `simctl` devolvió error 61 de CoreSimulator. Device Hub permitió comprobar el catálogo y conservar capturas directas. Las sumas de los archivos de la demo se compararon sin usar esos archivos en el recorrido.

Los escenarios de ausencia de contexto, indisponibilidad y descarte de recomendaciones conservan su [evidencia controlada](../iteration-5/README.md). Este recorrido deja pendientes la comprobación audible de cada etiqueta en ambos módulos y orientaciones, los permisos y la ejecución real de dictado, VoiceOver, la generación de imágenes con modelo real, la comprobación física en iPad y las mediciones con participantes. [Checklist y resultados por escenario](../iteration-5/manual-check.md) · [Evidencia de seguridad](../administrative-security/README.md)

## Ajuste visual de Recomendaciones

En administración, la tarjeta de Recomendaciones usa el mismo tamaño y estilo que Pictogramas y Rutinas. Las acciones del módulo mantienen separación vertical y horizontal. Se comprobó la tarjeta y la navegación en Device Hub y se observaron los estados de [carga](capturas/09a-recomendaciones-en-carga.png) y [resultados](capturas/09-recomendaciones.png). Se ejecutaron **14 pruebas de widgets** de Inicio y Recomendaciones y el análisis estático focalizado quedó sin incidencias. Se conserva la lógica de generación y aprobación.

```sh
cd frontend
flutter test --no-pub test/view_mode_test.dart test/recommendations_test.dart
flutter analyze --no-pub lib/profile_screen.dart lib/recommendations/recommendations_screen.dart test/view_mode_test.dart test/recommendations_test.dart
```

## Revisión de privacidad y procedencia

Se publican 28 capturas reales revisadas visualmente. Quedaron excluidas cinco imágenes con datos de perfil cuyo carácter sintético no se pudo confirmar o con el campo de contraseña diligenciado. Las imágenes publicadas carecen de datos privados de perfil, contraseñas o tokens visibles. Se retiraron metadatos EXIF y XMP de las copias públicas y se comprobó que los datos codificados de imagen permanecieran idénticos. Se conservan la atribución de los pictogramas de ARASAAC y la barra de estado propia del simulador. [Inventario publicado](captures-index.md)

## Arranque desde Terminal de macOS

### Terminal 1 · Ollama, credencial de ensayo y FastAPI

```sh
cd /Users/diana/Documents/Codex/scaa-inteligente
git rev-parse --short HEAD
open -a Ollama
```

Cuando Ollama esté abierto, comprueba el servidor y el modelo. Sigue al siguiente bloque si `/api/version` responde y `/api/tags` incluye `qwen3:4b-instruct`.

```sh
curl -fsS --max-time 5 http://127.0.0.1:11434/api/version
curl -fsS --max-time 5 http://127.0.0.1:11434/api/tags
```

El siguiente bloque crea una raíz temporal separada y solicita una contraseña sintética de 15 a 128 caracteres dos veces, sin eco. Conserva esa contraseña para entrar al modo administración dentro del iPad. Deja Uvicorn en ejecución.

```sh
SCAA_VISUAL_DATA=$(mktemp -d -t scaa-visual) &&
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_VISUAL_DATA" PYTHONPATH=backend \
  .venv/bin/python -m scaa_backend.admin_cli &&
SCAA_ENV=test SCAA_DATA_ROOT="$SCAA_VISUAL_DATA" \
  OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  OLLAMA_MODEL=qwen3:4b-instruct OLLAMA_PROMPT_PROFILE=linguistic \
  .venv/bin/python -m uvicorn scaa_backend.main:app --app-dir backend \
  --env-file backend/.env.example --host 127.0.0.1 --port 8015
```

Si Ollama está abierto y falla al cargar Metal, la [alternativa CPU probada](../../development-setup.md#validación-integral-del-mvp) usa el puerto 11445. En ese caso ajusta `OLLAMA_BASE_URL` en el bloque de arranque.

### Terminal 2 · Device Hub y Flutter

Abre Device Hub, elige **iPad (A16)** y pulsa **Start** si está apagado. En Terminal normal, comprueba que el backend responda con `"environment":"test"`. Confirma el identificador del iPad en la lista y en Flutter. Si tu simulador usa otro UUID, sustituye el valor de `SCAA_IPAD` también en la terminal de capturas.

```sh
cd /Users/diana/Documents/Codex/scaa-inteligente/frontend
curl -fsS http://127.0.0.1:8015/api/v1/health
xcrun simctl list devices available
xcrun simctl list devices booted
flutter devices
SCAA_IPAD=A8EF03DC-81E7-4B9A-AD7E-F9E4235468FC
flutter run -d "$SCAA_IPAD" --no-pub \
  --dart-define=API_BASE_URL=http://localhost:8015
```

Si Device Hub no permite iniciar el simulador pero `simctl` lo enumera en Terminal normal, arráncalo mediante `xcrun simctl boot "$SCAA_IPAD"` cuando esté apagado y abre su ventana con `open -a Simulator`. Comprueba que aparezca en `flutter devices` y vuelve al comando de ejecución.

### Terminal 3 · Capturas del simulador

El botón **Screenshot** de Device Hub permite guardar un PNG del simulador en el Escritorio si `simctl` no tiene acceso desde la sesión de ejecución.

Crea una carpeta privada por recorrido. Desde esta terminal, usa el nombre de archivo indicado en la tabla al llegar a cada pantalla. Revisa el área visible antes de ejecutar la captura, incluidas notificaciones, teclado y datos prellenados.

```sh
cd /Users/diana/Documents/Codex/scaa-inteligente
SCAA_IPAD=A8EF03DC-81E7-4B9A-AD7E-F9E4235468FC
mkdir -p work/visual-validation
SCAA_SHOTS=$(mktemp -d "$PWD/work/visual-validation/capturas.XXXXXX")
printf '%s\n' "$SCAA_SHOTS"
xcrun simctl io "$SCAA_IPAD" screenshot "$SCAA_SHOTS/01-inicio-comunicativo.png"
```

Para las siguientes evidencias repite solo el último comando con el nombre correspondiente. Captura el simulador una vez cerrado el diálogo de contraseña. Las credenciales y tokens se mantienen fuera de capturas, mensajes y registros. Conserva los PNG originales en la carpeta privada hasta revisarlos.

## Recorrido y pantallas por capturar

| Archivo | Acción y resultado a comprobar |
|---|---|
| `01-inicio-comunicativo.png` | Abre la app por primera vez. Deben verse **Modo visualización**, **Pictogramas** y **Rutinas**. Comprueba que puedan abrirse sin credencial y vuelve al inicio. |
| `02-administracion-autenticada.png` | Entra por **Acceso de administración**. Si deseas comprobar el rechazo, haz un único intento incorrecto. Entra con la contraseña sintética. Si es el primer acceso, cancela momentáneamente el editor inicial para mostrar **Modo administración** y **Configurar perfil**. Toma la captura con el diálogo y el teclado cerrados. |
| `03-perfil-contexto.png` | Configura el alias **Perfil de ensayo**, interés **dibujar**, actividad **lavar las manos** y rutina frecuente **preparar la mochila**. Guarda y comprueba que se muestren los tres grupos. |
| `04-busqueda-pictograma.png` | Desde administración abre **Pictogramas**, busca **jabón** y usa **Buscar alternativas en ARASAAC** si se ofrece. Captura los resultados reales. |
| `05-pictograma-aprobado.png` | Abre un candidato con **Revisar**. Confirma etiqueta e imagen, crea y asigna la categoría **Higiene** si corresponde y pulsa **Aprobar y guardar**. Abre **Ver mis pictogramas** y comprueba que el recurso aparezca. |
| `06-rutina-propuesta.png` | Desde **Rutinas → Crear rutina**, escribe **Lavarse las manos** y pulsa **Generar propuesta**. Captura la secuencia recibida con sus etiquetas y candidatos sin aprobar. Si falla la IA, registra el mensaje real y deja la generación pendiente. |
| `07-rutina-revision.png` | Revisa orden y etiquetas. Corrige una etiqueta para precisar la acción o sustituye un pictograma con **Cambiar pictograma** si hace falta. Aprueba cada recurso correcto. Si la propuesta ya es adecuada, registra revisión sin cambios. |
| `08-rutina-guardada.png` | Pulsa **Guardar rutina** y luego **Confirmar guardado**. Regresa al listado y vuelve a abrir la rutina para comprobar los pasos guardados. |
| `09-recomendaciones.png` | Desde Inicio en administración abre **Recomendaciones → Obtener recomendaciones**. Comprueba imagen y etiqueta de las sugerencias devueltas para el contexto sintético. |
| `10-recomendacion-aprobada.png` | Selecciona una recomendación pertinente con **Revisar y aceptar**. Edita la etiqueta si hace falta y pulsa **Aprobar y guardar**. Abre el catálogo para comprobar la incorporación. Si no hay una candidata pertinente o aparece un error, registra el resultado observado. |
| `11-retorno-comunicativo.png` | Pulsa **Volver a visualización** desde administración. Captura el inicio mostrando **Modo visualización**. Comprueba que el perfil, las recomendaciones y la edición queden fuera de la consulta normal. |
| `12-catalogo-comunicativo.png` | Entra en **Pictogramas** con **Todas** y revisa que el catálogo muestre las imágenes y etiquetas aprobadas sin acciones de edición. |
| `12a-animales-comunicativo.png`, `12b-higiene-comunicativo.png` | Aplica ambos filtros por separado y comprueba que solo se muestren los recursos de la categoría seleccionada. |
| `13-rutina-comunicativa.png` | Abre la rutina aprobada desde **Rutinas**. Captura los pictogramas y etiquetas en secuencia horizontal. Si también compruebas síntesis, registra el audio escuchado como observación manual. |

En el registro de resultados añade el identificador de la pantalla, estado (**aprobado**, **fallido** o **pendiente**), observación y nombre del archivo si existe. Mantén separadas las capturas de los resultados de audio o de interacción que una imagen por sí sola no acredita. Para finalizar, pulsa `q` en Flutter y `Ctrl+C` en la terminal de Uvicorn.
