# Validación integral del MVP

El [recorrido posterior en iPad simulado](../visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado) actualiza el estado manual. Las tablas siguientes conservan los resultados y las condiciones del ensayo integral inicial.

La [regresión de Iteración 5](README.md) conserva el historial del incremento. Este registro añade la ejecución real con Qwen3 4B Instruct y ARASAAC, la revisión de permisos locales y los escenarios pendientes de aceptación. El SRS v0.2 sigue siendo la línea base.

## Estado de cobertura

| Caso | Requisitos y criterios | Resultado y alcance |
|---|---|---|
| CU01 · Perfil y contexto | RF01.1–RF01.3 · CA01.1–CA01.10 | Regresión aprobada. Se guardaron perfiles sintéticos, se usó el contexto confirmado en CU04 y el perfil se recuperó al reabrir SQLite. Conserva la validación manual de las iteraciones previas. |
| CU02 · Catálogo | RF02.1–RF02.2, RF02.4–RF02.9 · CA02.1–CA02.19 | Regresión aprobada. Búsqueda local y alternativa ARASAAC, aprobación, recuperación de imagen, filtrado y conflicto referencial verificados. Conserva la validación manual anterior. |
| CU02 · Imagen IA | RF02.3 · CA02.21–CA02.22 | Pruebas controladas de revisión, rechazo, timeout, cancelación y origen. Falta ejecutar un modelo de imágenes real y revisar su salida. |
| CU02 · Voz | RF02.10 · CA02.20 | Widgets y contrato nativo verificados. Dictado, permisos y funcionamiento local reales pendientes en iPad. |
| CU03 · Rutinas | RF03.1–RF03.8 · CA03.1–CA03.15 | Regresión aprobada y propuesta real con Qwen3 4B Instruct y perfil `linguistic`. Se confirmó y recuperó por API. Conserva la validación manual anterior. |
| CU04 · Recomendaciones | RF04.1–RF04.3 · CA04.1–CA04.3 | Ollama real por CPU y ARASAAC real con tres perfiles. Aprobación, deduplicación y ausencia de contexto comprobadas. Pertinencia inicial revisada técnicamente. Pendientes el recorrido UI y la evaluación OE3. |
| CU05 · Comunicación | RF05.1–RF05.2 · CA05.1–CA05.2 | Widgets verifican categorías, orden, orientaciones, modo de visualización y etiquetas del canal nativo. Reproducción audible, uso con VoiceOver y prueba de dispositivo pendientes. |

## Requisitos no funcionales

| Requisito | Evidencia y condición pendiente |
|---|---|
| RNF01 · Usabilidad y accesibilidad | Widgets verifican orientaciones, texto ampliado y acceso a controles. Las tareas representativas con personas y VoiceOver se registrarán con el checklist y OE4. |
| RNF02 · Privacidad | Se excluyó el alias de las cargas a Ollama y se enviaron a ARASAAC solo términos de prueba. El código de Speech exige reconocimiento en dispositivo y ofrece entrada escrita cuando no está disponible. Los nuevos directorios de entorno e imágenes y los nuevos archivos de datos se crean con acceso del propietario. Los despliegues conservan la responsabilidad sobre permisos preexistentes y sobre el acceso al backend si se expone fuera de loopback. |
| RNF03 · Compatibilidad | Flutter y los archivos Swift de Runner superaron comprobación con el SDK iOS. La compilación y ejecución de este incremento en simulador requiere una sesión con acceso a CoreSimulator. Instalación física pendiente. |
| RNF04 · Mantenibilidad | Regresión de Flutter y FastAPI, análisis estático y pruebas aisladas de persistencia e integraciones. Se conservan los adaptadores, contratos y capas del incremento. |
| RNF05 · Integridad | En la sonda, las propuestas dejaron vacío el listado de rutinas y preservaron el catálogo hasta confirmar. El borrado de un pictograma referenciado devolvió 409 con su rutina. Después de reabrir la base, `integrity_check=ok` y `foreign_key_check` sin infracciones. La regresión verifica rollback y compensación de archivos. |

## Ollama y alcance de la evidencia

El endpoint habitual `127.0.0.1:11434` rechazó la conexión. El intento de abrir la aplicación Ollama desde el control de macOS se agotó. En el mismo entorno, una sonda Swift independiente usando `MTLCreateSystemDefaultDevice()` no obtuvo un dispositivo Metal. Esto reproduce la falta de acceso a Metal fuera de Ollama, dentro de la sesión de prueba. La disponibilidad en una sesión normal de macOS queda por confirmar.

Ollama **0.40.17** ejecutó **`qwen3:4b-instruct` Q4_K_M** en un proceso separado en loopback con `LLAMA_ARG_DEVICE=none`. El proceso informó cero capas en GPU y `size_vram=0`. El modelo, prompt, esquema y parámetros de CU03 conservaron la configuración de la demo. El cambio de dispositivo de cómputo se aplicó solo al proceso de prueba. La [guía de ejecución](../../development-setup.md#validación-integral-del-mvp) reproduce la sonda.

### CU04 · Evidencia real y revisión inicial

FastAPI procesó el contexto persistido de cada perfil en el [registro JSON](mvp-real-probe.json). El perfil sin contexto devolvió `no_context` sin iniciar inferencia. Ollama devolvió seis expresiones por perfil. Se descargaron e inspeccionaron visualmente las 14 imágenes de las sugerencias mostradas por la API.

| Perfil sintético | Generadas / mostradas | Latencia de Ollama / endpoint | Observación inicial |
|---|---:|---:|---|
| Higiene | 6 / 5 | 5,152 / 7,074 s | «burbuja», «manos», «cepillo» y «dormir» representan elementos del contexto. «baño» muestra el acceso a un aseo y requiere revisar el sentido de «bañarse». |
| Escuela | 6 / 3 | 4,252 / 5,953 s | «dibujar», «leer» y «jugar al fútbol» tienen correspondencia visual. Las otras expresiones quedaron fuera de las sugerencias al no obtener una coincidencia textual suficiente en ARASAAC. |
| Juego | 6 / 6 | 3,722 / 5,340 s | «perro», «bloques», «ordenar» y «merendar» corresponden al contexto. Revisar «rompecabezas», representado por un juguete específico tipo cubo, y «pasear», cuyo pictograma no muestra el perro. |

La [revisión técnica por pictograma](cu04-review.tsv) identificó 11 sugerencias utilizables y 3 para revisar. Esta muestra exploratoria utiliza perfiles sintéticos y deja pendiente la medición formal de [OE3](../../quality-evaluation.md#oe3--pertinencia-de-recomendaciones). La primera consulta de higiene con catálogo vacío mostró «burbuja» (ARASAAC 8389). El catálogo quedó en cero hasta confirmar. La solicitud sin confirmación recibió 422. La aprobación de prueba recibió 201 y dejó un único recurso. La aprobación duplicada recibió 409; Ollama volvió a sugerir «burbuja» y la API la excluyó de la siguiente tanda.

### CU01–CU03 · Persistencia y recuperación

En la misma base temporal se incorporó «Jabón» desde ARASAAC, se vinculó a «Higiene» y se recuperó la imagen. Para «Lavarse las manos», Ollama devolvió «echar el jabón», «lavar las manos» y «secar las manos». La inferencia tardó **8,287 s** y la propuesta con asociaciones **9,082 s**. El catálogo y el listado de rutinas permanecieron intactos hasta la confirmación de prueba. Al reabrir FastAPI, se recuperaron el perfil y la rutina. El intento de eliminar un pictograma referenciado devolvió 409. Esto verifica la ruta API/SQLite del escenario T16. El recorrido integrado desde Flutter permanece en el checklist.

## Regresión de cierre

| Comprobación | Resultado |
|---|---|
| Backend | 147 pruebas aprobadas. Se observó el aviso existente de deprecación de `TestClient` de Starlette. |
| Flutter | 43 pruebas de widgets aprobadas y `flutter analyze --no-pub` sin incidencias. |
| iOS nativo | `swiftc -typecheck` aprobado para AppDelegate y SceneDelegate usando el encabezado puente real y SDK de simulador. Permisos en `Info.plist` verificados con `plutil`. |
| Simulador | `xcrun simctl list devices available` perdió la conexión con CoreSimulator. `flutter build ios --simulator --debug --no-pub` se detuvo al aplicar el sandbox de SwiftPM. El acceso a Device Hub desde la sesión de control se agotó. |
| Datos de demo | Coincidieron las sumas de los archivos de la demo antes y después de las verificaciones. |

## RF02.3 · Proveedor candidato y condición de aceptación

El Mac es Apple M1 ARM64, con **16 GB** de memoria y **266 GiB** libres durante el inventario. No estaba instalado `sd-server`. Se preseleccionó **Stable Diffusion 1.5 FP16**, checkpoint de 2,13 GB con licencia CreativeML Open RAIL-M, y la distribución ARM64 de stable-diffusion.cpp. El proveedor documenta selección explícita de CPU o Metal. Primero se debe medir carga y generación por separado de Ollama, y después medir convivencia observando memoria disponible, latencia y errores. En este entorno la sonda Metal falló con independencia del proveedor. El [procedimiento de imágenes](../../development-setup.md#ensayo-con-stable-diffusion-15) identifica archivos, hashes y pasos. [Checkpoint y licencia](https://huggingface.co/Comfy-Org/stable-diffusion-1.5/blob/main/v1-5-pruned-emaonly-fp16.safetensors) · [Selección de dispositivo](https://github.com/leejet/stable-diffusion.cpp/blob/master/docs/guides/backend.md)

Validar un concepto sin alternativa adecuada, medir hasta la vista previa, revisar correspondencia visual y seguridad, y confirmar o rechazar en una base aislada. Medir cancelación y timeout y comprobar que dejan el catálogo intacto. La evidencia de generación real y la revisión de imagen son condiciones de cierre de RF02.3.

[Checklist de dispositivo](manual-check.md) · [Formato de resultados manuales](manual-results.tsv) · [Instrumentos OE1–OE4](../../quality-evaluation.md)
