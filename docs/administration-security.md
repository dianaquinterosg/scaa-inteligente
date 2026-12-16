# Seguridad administrativa del MVP

El sistema mantiene una credencial administrativa por entorno. La persona operadora configura una contraseña de 15 a 128 caracteres desde una terminal privada del Mac. Elegir una contraseña larga y exclusiva. Los PIN cortos quedan fuera de este incremento. La persona cuidadora inicia sesión en Flutter. La consulta y la voz del catálogo y las rutinas aprobadas siguen disponibles en modo visualización sin credencial ni pasos adicionales.

## Límites de acceso

| Acceso | Operaciones |
|---|---|
| Comunicativo sin sesión | Salud, categorías, pictogramas aprobados y sus imágenes, listado y detalle de rutinas aprobadas. La descripción de creación de una rutina se devuelve vacía. Se muestran nombre, pictogramas y pasos aprobados. |
| Administrativo con Bearer vigente | GET y PUT de perfil, búsqueda administrativa y preview ARASAAC, generación de imágenes y rutinas, recomendaciones, altas, ediciones y borrados. El perfil y contexto completos y la descripción de creación quedan dentro de administración. |
| Configuración local | Creación y reemplazo de la contraseña desde el Mac mediante terminal interactiva. La opción explícita de reemplazo revoca la sesión actual. |

El contenido aprobado es visible para clientes que alcancen la API. Usar nombres, pasos, categorías y pictogramas adecuados para ese público. El inicio público usa un saludo general y el alias se muestra solo dentro de administración.

## Contrato y almacenamiento

- `POST /api/v1/admin/session` recibe `password` y devuelve `token` y `expires_in` (900 segundos). Un entorno sin credencial responde 503. Un acceso incorrecto responde 401 y activa el control de intentos.
- Después de cinco fallos en una ventana de cinco minutos, el backend devuelve 429 con `Retry-After` y bloquea el acceso administrativo durante cinco minutos. La cuenta y el bloqueo son por entorno y sobreviven a un reinicio. El acceso comunicativo sigue disponible.
- La migración 005 añade una fila administrativa con hash scrypt, salt aleatorio de 16 bytes, contador de intentos y huella de la sesión. Se usa `N=32768, r=8, p=3`. La contraseña se introduce sin eco y no se registra ni se coloca en argumentos o variables de entorno. [Configuraciones scrypt de OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html#scrypt)
- La sesión usa un token opaco aleatorio de 256 bits. SQLite conserva su huella SHA-256 y la expiración absoluta. Un nuevo acceso reemplaza la sesión anterior. `DELETE /api/v1/admin/session` revoca únicamente la sesión que corresponde al Bearer enviado y admite reintentos.
- En iOS, Flutter mantiene el token solo en memoria y no habilita autocompletado para el campo administrativo. Al salir del modo administración o dejar la aplicación en segundo plano, el cliente borra el token y solicita revocación. Al expirar o recibir 401 con el token activo, se cierra la edición y se descarta el perfil de la interfaz. Si se interrumpe la red antes de revocar, la expiración del servidor sigue acotando la sesión.
- El transporte se valida también en la API. Se admite HTTP únicamente con un par loopback. Para otro dispositivo se requiere HTTPS con certificado válido y red privada controlada. El cliente no sigue redirecciones en solicitudes autenticadas. [Instalación y red](development-setup.md#configurar-la-credencial-administrativa)

## Alcance y riesgos

El almacenamiento usa permisos del sistema operativo y mantiene SQLite y archivos en el Mac. Revisar propietarios y ACL, proteger las copias y evitar exponer puertos a Internet. La autenticación separa las operaciones cotidianas de una administración singular. El bloqueo por entorno puede afectar también a la persona cuidadora. Las operaciones que ya pasaron la comprobación de sesión pueden terminar durante un cierre de sesión. El despliegue multiusuario con aislamiento, observabilidad y alta disponibilidad se mantiene como propuesta. [Arquitectura objetivo](operational-target.md) · [Comprobaciones](evidence/administrative-security/README.md)
