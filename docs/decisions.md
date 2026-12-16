# Registro de decisiones — v0.2

**Propósito:** preservar decisiones conocidas y comparar planificación versus realización. Los acuerdos funcionales de diseño se documentan como **propuestos para la implementación**, no como resultados.

| ID | Decisión | Motivo / impacto | Estado |
|---|---|---|---|
| ADR-001 | Entrega parcial incluye CU01, CU02, CU03 | Incremento de 3/5 CU para demostrar personalización, recursos y rutina con IA; no equivale a 60 % de esfuerzo demostrado | Acordado |
| ADR-002 | Alias obligatorio, contexto opcional y tags individuales | Reducir errores y favorecer reutilización estructurada | Acordado |
| ADR-003 | Buscar local antes de ARASAAC | Reutilización, menor dependencia y menos operaciones externas | Acordado |
| ADR-004 | Importar imagen propia para alternativa del 60 % | Permitir completar recursos sin segundo modelo de generación de imágenes | Acordado |
| ADR-005 | Generación de pictogramas/imágenes con IA **posterior al 60 %, prevista hacia MVP completo** | Mantiene visión inicial; requiere validación técnica y visual | Acordado en alcance; no implementado |
| ADR-006 | Categorías configurables N:M | Un pictograma puede facilitar acceso en distintos contextos sin duplicar datos | Acordado |
| ADR-007 | Mismo pictograma reutilizable en varias rutinas y pasos | Evitar copias y soportar repeticiones reales | Acordado |
| ADR-008 | IA propone pasos, no aprueba datos | Validación humana y responsabilidad clara del módulo | Acordado |
| ADR-009 | Preselección automática básica de pictogramas en CU03 | Minimizar trabajo manual; no confundir con recomendación contextual avanzada | Acordado |
| ADR-010 | Todos los pasos necesitan pictograma aprobado para guardar rutina | Mantener utilidad visual; pasos incompletos siguen en edición | Acordado |
| ADR-011 | Flutter + FastAPI + SQLite + archivos | Arquitectura sencilla y comprobable | Diseño propuesto |
| ADR-012 | Ollama como adaptador de IA local, modelo por seleccionar | Control de datos e independencia de nube de IA; latencia/calidad pendientes | **Sujeto a prueba** |
| ADR-013 | RF04/CU04, RF05/CU05 integral y voz para iteraciones posteriores | Priorizar funciones centrales del MVP parcial | Acordado |
| ADR-014 | No confundir IA local con producto iPad totalmente offline | Backend necesita red local; ARASAAC necesita Internet | Acordado |
| ADR-015 | Priorizar criterios P0/P1/P2 sin eliminar alcance | Evitar dispersión por plazo; registrar cualquier criterio no logrado y no declarar CU completo sin evidencia | Acordado |
| ADR-016 | Política de preselección textual determinística | Normalización, ranking exacta/prefijo/contiene, empate sin selección y candidato ARASAAC marcado para revisión | Acordado para diseño; evaluar pertinencia real |
| ADR-017 | Documentar UML y evidencia plan/real antes de implementación | Los diagramas, el control de configuración, el procedimiento de instalación y la trazabilidad permiten contrastar la implementación verificada con lo planificado | Acordado |
| ADR-018 | CU01 usa sqlite3 y migraciones SQL numeradas con PRAGMA user_version | Reutiliza SQLite sin incorporar ORM; cada migración se aplica en transacción y se rechaza un esquema posterior al soportado | Implementado y probado en Iteración 1 |
| ADR-019 | Validación independiente en Flutter y API; unicidad por tipo mediante clave casefold | El backend es autoridad sobre entradas y duplicados Unicode; el borrador no se incorpora hasta guardar íntegramente | Implementado y probado en Iteración 1 |
| ADR-020 | Compartir unidad de escritura de SQLite y archivos para catálogo y rutinas | Completar red y validación antes de la transacción, reutilizar referencias y compensar nuevos archivos en un rollback | Implementado y probado en Iteración 3 |
| ADR-021 | Usar Ollama local con esquema y mantener creación manual | Validar respuestas estrictamente, limitar contexto y exigir revisión humana. La calidad observada no justifica consolidar el modelo provisional | Implementado y probado con modelo provisional |

| ADR-022 | Arrancar en visualización y pedir confirmación para administrar | Reducir modificaciones accidentales tras la validación del incremento anterior. El estado vive en Flutter y los editores se reutilizan | Implementado en Iteración 4 |
| ADR-023 | Visor horizontal independiente del editor vertical | Facilitar seguimiento visual de la secuencia aprobada en ambas orientaciones. Reutiliza catálogo y contrato de rutinas. Avance parcial de CU05 | Implementado en Iteración 4 |
| ADR-024 | Devolver dependencias de rutina en el conflicto de borrado | Informar al usuario qué debe revisar. Reutiliza relaciones e índice de SQLite y conserva la protección referencial | Implementado en Iteración 4 |

## Plantilla de futuras desviaciones

```text
ID:
Iteración / funcionalidad:
Plan original:
Resultado/modificación:
Motivo y evidencia:
RF/CU afectados:
Impacto en alcance, criterios y pruebas:
Decisión y responsable:
Commit/PR/tag:
```

## Riesgos no resueltos

- Modelo local, memoria/latencia, confiabilidad de estructura JSON y criterios para detectar asociaciones ambiguas.
- Licenciamiento/atribución aplicables al almacenamiento y distribución de imágenes ARASAAC.
- Instalación reproducible en un entorno de release/demo y accesibilidad desde iPad.

## ADR-025 · Mantener inferencia de texto local para el MVP

**Decisión.** Usar un modelo pequeño servido por Ollama en el Mac anfitrión. La configuración validada de CU03 sigue siendo Qwen3 4B Instruct con perfil `linguistic` en la demo. CU04 utiliza un prompt de vocabulario y el mismo modelo que esté configurado, con contexto confirmado, esquema Pydantic y revisión humana. El modelo de rutinas y sus parámetros se conservan.

| Dimensión | Modelo pequeño local | Modelo frontera mediante API |
|---|---|---|
| Privacidad | El contexto de IA permanece dentro del entorno local. ARASAAC recibe solo términos de búsqueda. | Requiere definir qué datos pueden salir, retención, jurisdicción, contrato y medidas de minimización. |
| Conectividad y autonomía | Inferencia sin Internet, con disponibilidad del Mac y conectividad entre cliente y backend. ARASAAC mantiene su dependencia de Internet. | Depende además de Internet, credenciales, cuotas y disponibilidad del proveedor. |
| Costos | Aprovecha el equipo existente. El costo depende de memoria, energía, operación y capacidad ociosa. | Puede evitar equipamiento de inferencia. El costo depende de volumen, precio por uso y transferencia. |
| Calidad | Las evidencias muestran mejoras entre variantes y errores semánticos que requieren revisión. | Una capacidad mayor puede ayudar en instrucciones complejas. La pertinencia y el cumplimiento del esquema requieren evaluación con las mismas tareas. |
| Latencia y escala | Latencia depende de carga, modelo y memoria del anfitrión. Se puede evolucionar hacia trabajadores de inferencia separados y una cola acotada. | Añade latencia de red y límites del proveedor. El rendimiento y la capacidad real requieren medición bajo carga. |

La [evaluación existente](evidence/iteration-4/generation-quality.md) compara dos configuraciones locales y registra salidas, condiciones y latencias. En los tres casos reservados, la variante candidata coincidió con el laboratorio y requirió corrección en dos casos según la revisión técnica. Las [pruebas lingüísticas](evidence/iteration-4/linguistic-routines.md) registran los resultados del refinamiento posterior. La comparación con APIs frontera queda como alternativa de diseño. Para reconsiderar, ejecutar OE2/OE3 y una comparación pareada con datos sintéticos, comprobar retención y obligaciones de datos y estimar costo total con volumen realista.

«Local» describe dónde se ejecuta y controla la inferencia. «Frontera» describe una capacidad relativa. Las características pueden coexistir si la infraestructura permite alojar el modelo dentro del perímetro. Las ventajas potenciales de cada opción requieren mediciones para esa configuración. La evidencia disponible corresponde a variantes locales.

## ADR-026 · Usar voz nativa y mantener edición explícita

En iOS, Speech transcribe únicamente cuando se puede exigir reconocimiento en dispositivo. Se solicitan permisos al activar dictado, el texto resultante se deja editable y la búsqueda o generación requiere su acción habitual. AVFoundation reproduce etiquetas en el visor y el catálogo. El audio no se guarda en SCAA. La disponibilidad de reconocimiento se comprueba en el dispositivo. [Permisos de Speech](https://developer.apple.com/documentation/speech/asking-permission-to-use-speech-recognition) · [Reconocimiento en dispositivo](https://developer.apple.com/documentation/speech/sfspeechrecognizer/supportsondevicerecognition)

## ADR-027 · Habilitar generación de imágenes mediante adaptador optativo

El backend acepta únicamente un `sd-server` local explícitamente configurado y usa su contrato de trabajos cancelables. Cada propuesta pasa por el editor de CU02. La aprobación valida la prueba de origen emitida por el backend para esos bytes y guarda la imagen con su proveedor. La prueba de origen vive durante el proceso de FastAPI. La activación requiere modelo y licencia revisados, más evidencia de memoria, latencia y pertinencia visual en el hardware objetivo. [API oficial de stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp/blob/master/examples/server/api.md)


## ADR-028 · Restringir el acceso a nuevos datos locales

Crear los directorios de entorno y de imágenes con modo máximo `0700` y los archivos nuevos de SQLite e imágenes con modo máximo `0600` en macOS. Mantener las transacciones, las claves foráneas y la unidad de escritura de catálogo y rutinas. Verificar los permisos de directorios existentes como procedimiento de despliegue. El acceso HTTP fuera de loopback requiere protección de red acorde al entorno. [Pruebas y procedimiento](evidence/iteration-5/mvp-validation.md#requisitos-no-funcionales)

## ADR-029 · Autenticar la administración y conservar consulta comunicativa abierta

Configurar una contraseña por entorno desde una terminal interactiva en el Mac. Elegir scrypt disponible en Python, salt independiente y una sesión opaca revocable con expiración absoluta. Aplicar autorización en FastAPI y mantener los estados de administración y visualización en Flutter. El acceso de consulta se limita al contenido aprobado. Proteger el archivo SQLite y el directorio con permisos de propietario y exigir HTTPS fuera de loopback. La cuenta única mantiene el alcance del MVP. [Diseño y límites](administration-security.md)
