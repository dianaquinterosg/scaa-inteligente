# Arquitectura operacional objetivo

La [arquitectura implementada](architecture.md) utiliza un perfil, una instancia FastAPI, SQLite y archivos en el Mac anfitrión. El [diagrama objetivo](diagrams/target-operations.puml) describe un diseño para múltiples espacios de datos. Se mantiene como propuesta de evolución.

## Separación y escalamiento

| Plano | Diseño objetivo |
|---|---|
| Cliente y entrada | Flutter conserva la interacción táctil y la voz nativa. Un balanceador TLS distribuye tráfico entre réplicas sanas de la API. Identidad, roles y pertenencia al espacio se comprueban en el servidor para cada operación. |
| Aplicación | Réplicas sin disco de datos local. Sesiones y estado de propuestas en un servicio compartido, con expiración. Idempotencia para aprobaciones y reintentos de mutaciones. Límites por espacio y cliente. |
| Datos | Base relacional con primario y réplicas, claves que incluyan el identificador del espacio y filtros de acceso en profundidad. Las operaciones mantienen las reglas de perfil, categoría, recursos y referencias. Imágenes en un almacén privado con claves por espacio, control de acceso y metadatos transaccionales. Usar estados de carga, confirmación y limpieza compensatoria para coordinar registro y objeto. |
| Inferencia | Trabajadores separados de la API, con modelos dentro del perímetro operacional y acceso mínimo a los datos. La cola limita demanda, preserva el aislamiento y admite expiración, prioridades y cancelación. Escalar por profundidad de cola, latencia y capacidad de CPU/GPU. Una caída del modelo permite consultar y utilizar contenido aprobado. |
| Servicios externos | ARASAAC se consulta desde la API con tiempos límite y degradación controlada. Las salidas de IA siguen pendientes de aprobación. |

## Disponibilidad, seguridad y recuperación

- Distribuir réplicas de entrada y aplicación entre dominios de fallo, supervisar salud y capacidad, y usar conmutación controlada en base y cola. Separar disponibilidad de consulta y disponibilidad de inferencia.
- Aplicar mínimo privilegio, cifrado en tránsito y reposo, secretos gestionados, cuotas y auditoría de acceso. Evitar perfil, texto de dictado e imágenes personales en trazas. Verificar aislamiento con pruebas de acceso cruzado entre espacios.
- Medir tasa de error, latencias p50/p95, saturación de API, presión de cola, disponibilidad del proveedor e integridad entre filas e imágenes. Usar identificadores de correlación sin datos personales y alertas de retraso y error.
- Programar copias cifradas de datos, objetos y configuración. Ensayar restauraciones coordinadas y verificar pérdida y recuperación observadas respecto de objetivos de recuperación acordados antes de operar. Probar restauración de un único espacio y reconciliación de filas con archivos.
- Antes de migrar, medir carga y definir objetivos de disponibilidad y recuperación. Validar migración de SQLite en copia, restricciones, desduplicación, recuperación e integridad de imágenes. El despliegue requiere aprobación y un plan de retorno.
