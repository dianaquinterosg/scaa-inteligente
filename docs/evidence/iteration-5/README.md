# Iteración 5 · Flujos del MVP y revisión de calidad

La [validación integral posterior](mvp-validation.md) añade ejecución real de Ollama por CPU para CU04 y CU03, regresión y un registro actualizado de pendientes. Los resultados de implementación inicial se conservan a continuación.

## Alcance y estado

| Funcionalidad | Criterios | Implementación | Evidencia y límite |
|---|---|---|---|
| CU04 · Recomendaciones | CA04.1–CA04.3 | Vocabulario de Ollama con contexto confirmado, asociación ARASAAC, exclusión de duplicados y revisión individual con el editor del catálogo | `18614e1`. API y Flutter aprobados con Ollama controlado. ARASAAC real aprobado con vocabulario fijo. La ejecución real de Ollama para CU04 falló al cargar el modelo en este entorno. OE3 pendiente. |
| CU05 · Interfaz comunicativa | CA05.1–CA05.2 | Reproducción de pictogramas y pasos aprobados, conservando catálogo, bienvenida y visor | `0a9048d`. Widgets aprobaron el contrato del canal, orden y orientaciones. Validación de audio en dispositivo pendiente. |
| CU02 · Dictado | CA02.20 | Dictado local editable de búsquedas y descripciones de rutina, con fallback textual | `529ae80`, `6990fe1`. Widgets probaron transcripción controlada, edición, cancelación y permisos. Micrófono y reconocimiento real pendientes. |
| CU02 · Propuesta IA | CA02.21–CA02.22 | Adaptador optativo para sd-server, prioridad a búsqueda existente, borrador y procedencia conservada tras confirmar | `3ce900c`. Transporte y widgets controlados probaron resultado, cancelación, timeout y origen. Inferencia de imagen real y revisión visual pendientes. |
| Revisión de diseño | OE1–OE4 | Diagramas de casos de uso, contexto, secuencia y arquitectura objetivo; ADR de inferencia e instrumentos de evaluación | [Arquitectura](../../architecture.md), [decisiones](../../decisions.md), [instrumentos y fórmulas](../../quality-evaluation.md). Mediciones con participantes pendientes. |

La iteración conserva los ajustes de rutinas de v0.3.0 y el control humano de la incorporación de recursos. La arquitectura operacional para múltiples usuarios queda como diseño. La única migración del producto en este incremento es la columna aditiva de procedencia de imagen. No se agregaron paquetes de producto.

## Regresión y validaciones observadas

| Verificación | Resultado |
|---|---|
| `.venv/bin/python -m pytest backend -q` | **145 aprobadas**. Se observó un aviso de deprecación de Starlette TestClient relativo a HTTPX. |
| `flutter test --no-pub` | **43 aprobadas**, incluidas pruebas de widgets de los incrementos y regresión CU01–CU03. |
| `flutter analyze --no-pub` | Sin incidencias. |
| `swiftc -typecheck` y `plutil -lint` | Validación de tipos de los canales de Runner con el SDK iOS y framework Flutter, y plist válido. |
| PlantUML `-checkonly -failfast2 docs/diagrams` | Aprobado con PlantUML 1.2026.10 para todos los diagramas de la carpeta. |
| `flutter build ios --simulator --debug --no-pub` | Xcode no pudo acceder a CoreSimulator y a su caché de SwiftPM desde este entorno. La comprobación en Device Hub queda pendiente. |
| [Recomendaciones y ARASAAC real](recommendations-arasaac.json) | HTTP 200 en **1,051 s** con términos de prueba fijos. IDs 2348 y 7141. El catálogo comenzó vacío y registró un solo recurso después de aprobación HTTP 201. El archivo aprobado se recuperó con HTTP 200. |
| [Ollama real para CU04](recommendations-ollama.json) | Ollama 0.40.17 inició en loopback en un puerto aislado. Qwen3 4B Instruct falló al crear la cola de comandos de Metal y FastAPI devolvió HTTP 503 en **0,556 s**. La prueba con cero capas GPU también falló al inicializar el backend de Metal. Los intentos dejaron el catálogo temporal vacío. |

Reproducción de sondas desde la raíz:

```sh
PYTHONPATH=backend .venv/bin/python backend/scripts/probe_recommendations.py --arasaac-only
PYTHONPATH=backend .venv/bin/python backend/scripts/probe_recommendations.py
```

La segunda ejecución utiliza el puerto normal de Ollama. En la sonda aislada se pasó `--ollama-url http://127.0.0.1:11445`. Ambas sondas crean un perfil sintético y una base temporal.

## Viabilidad de generación de imágenes

El equipo comprobado es Apple M1 ARM64, con 16 GB de memoria y alrededor de 268 GiB libres. Durante el arranque de Ollama se observaron entre 3,0 y 3,5 GiB de memoria disponible. No se encontró `sd-server` instalado ni un modelo de difusión configurado. El adaptador utiliza la API de trabajos de stable-diffusion.cpp. El proyecto del proveedor admite Metal en macOS y modelos de difusión locales. Antes de habilitarlo, verificar memoria pico, concurrencia con Qwen, tiempos, licencia del modelo y pertinencia visual con conceptos representativos. Las imágenes de fixtures solo verifican el contrato y la integridad del catálogo. [Modelos y aceleración del proveedor](https://github.com/leejet/stable-diffusion.cpp/blob/master/docs/models/README.md)

## Seguimiento

- [Recorrido documentado en Device Hub](../visual-validation/README.md) disponible. La [lista de pruebas manuales](manual-check.md) conserva las comprobaciones adicionales, incluida la instalación física.
- Probar Ollama para CU04 desde la sesión normal de macOS y comprobar la pertinencia de recomendaciones con OE3.
- Validar RF02.3 con el proveedor real antes de habilitarlo en la demo.
- Registrar mediciones OE1–OE4 con el [formato de captura](oe-results.tsv).
