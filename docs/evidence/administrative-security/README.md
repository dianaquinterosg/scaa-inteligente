# Evidencia de seguridad administrativa

Base funcional de partida: `3f0e2a7`. El alcance y el protocolo de OE1–OE4 se conservan en la [evaluación preliminar](../iteration-5/quality/README.md). Este registro corresponde a pruebas con datos sintéticos.

| Comprobación | Resultado observado |
|---|---|
| Backend completo | 169 pruebas aprobadas. Incluye acceso directo 401 en las rutas administrativas, hash y salt, reemplazo de credencial, expiración y cierre, 429 persistente tras reinicio, privacidad del perfil y descripción de rutina, protección de archivos y comprobación de esquema HTTPS del lado de FastAPI. Se conserva un aviso de deprecación de TestClient. |
| Flutter | 46 pruebas aprobadas. Incluye rechazo de contraseña en diálogo, conservación del modo comunicativo, cierre del editor al perder sesión, expiración en memoria y rechazo de HTTP no local o cambio de origen. |
| Análisis Flutter | Sin incidencias. |
| Configuración interactiva | Alta y reemplazo de contraseña comprobados con una pseudoterminal y SQLite temporal. |
| HTTP real local | 10 comprobaciones aprobadas entre cliente Dart, Uvicorn y SQLite temporal. Incluye 401 sin sesión, consulta pública, edición autenticada y rechazo del token después de revocarlo. [JSON](http-profile.json) |
| Datos de demostración | Las sumas SHA-256 de la base y archivos de la demo coincidieron antes y después. |
| Diagramas y documentación | Sintaxis PlantUML y enlaces relativos comprobados. Las pruebas previas y las métricas históricas se conservaron. |

Los proveedores Ollama, ARASAAC y generación de imágenes se prueban con dobles controlados en la regresión de seguridad. Las mediciones reales previas de estos servicios se conservan en su evidencia de origen.

## Reproducción

Desde la raíz del proyecto:

```sh
PYTHONPATH=backend .venv/bin/python -m pytest backend/tests -q
(cd frontend && flutter test --no-pub && flutter analyze --no-pub)
mkdir -p work/admin-security
.venv/bin/python backend/scripts/run_profile_probe.py --flow profile \
  --output work/admin-security/nueva-sonda.json
```

La sonda configura una credencial efímera, inicia Uvicorn en loopback y usa una base temporal. Su salida registra estados y escenarios sin incluir la credencial ni el token.

## Validación manual pendiente

El [recorrido en iPad simulado](../visual-validation/README.md#resultado-del-recorrido-en-ipad-simulado) registró entrada en administración, cierre, retorno a visualización y acceso a recursos aprobados tras el cierre. La comprobación en iPad físico, las pruebas de segundo plano y la ejecución de dictado con permisos siguen abiertas.

1. Configurar una [credencial sintética aislada](../../development-setup.md#configurar-la-credencial-administrativa) e iniciar la app en Device Hub. Abrir catálogo y rutinas y escuchar etiquetas sin autenticación.
2. Verificar error de contraseña, acceso válido y creación o edición de perfil, incorporación de pictograma, edición de una rutina y acceso a recomendaciones dentro de administración.
3. Probar cierre desde el inicio y desde un editor o módulo, salida al segundo plano y vencimiento. Confirmar retorno a visualización y desaparición del perfil privado. Verificar voz y dictado nativos en dispositivo como parte del recorrido de regresión.
4. En iPad físico, comprobar firma, certificado de confianza, HTTPS y alcance de red en una LAN controlada. Registrar el escenario y el resultado observado sin capturar contraseñas ni tokens.

[Requisitos y trazabilidad](../../traceability.md#seguridad-administrativa) · [Diseño de seguridad](../../administration-security.md)
