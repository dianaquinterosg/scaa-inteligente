# Manual de usuario

SCAA Inteligente ayuda a organizar pictogramas y rutinas visuales que se pueden consultar y escuchar en un iPad. Está pensado para personas usuarias de comunicación aumentativa y alternativa y para familiares, cuidadores y profesionales que preparan los recursos.

## Inicio rápido

1. Abre la aplicación. Si todavía no existe un perfil, solicita a la persona cuidadora que entre en **Acceso de administración**, introduzca la contraseña administrativa y complete el perfil. La persona operadora del Mac configura primero esa contraseña.
2. Desde el inicio, selecciona **Pictogramas** para consultar el catálogo o **Rutinas** para ver actividades guardadas.
3. Para preparar materiales, usa **Acceso de administración** e introduce la contraseña. Vuelve a **Modo visualización** al terminar. El aviso en pantalla indica el modo activo.

El modo visualización permite consultar y escuchar los recursos aprobados sin contraseña. En administración se muestra el alias del perfil. Al salir o si vence el acceso, la aplicación vuelve a visualización. Consulta la [vista de navegación](diagrams/rendered/iteration-4-modes.svg).

<img src="evidence/visual-validation/capturas/01-inicio-comunicativo.png" alt="Inicio en modo visualización con las tarjetas Pictogramas y Rutinas" width="330">

## CU01 · Preparar el perfil

En administración, abre el perfil. Escribe un alias y agrega los intereses, las actividades y las rutinas frecuentes que ayuden a personalizar los recursos. Puedes corregir o quitar elementos antes de guardar. Usa un alias y evita anotar datos clínicos o personales innecesarios. Pulsa guardar para que el contexto se utilice en nuevas propuestas. Si cancelas, se conserva el perfil guardado.

<img src="evidence/visual-validation/capturas/03a-configuracion-inicial.png" alt="Formulario inicial con campos de alias, intereses, actividades y rutinas frecuentes" width="330">

## CU02 · Incorporar y clasificar pictogramas

1. En administración, abre **Pictogramas**. Escribe la acción o el objeto y pulsa **Buscar**. Revisa primero los recursos de tu catálogo. Si ninguno sirve, busca alternativas en ARASAAC.
2. Puedes usar **Importar imagen** para elegir un PNG, JPG o WebP accesible desde **Archivos** en el iPad. Si la imagen está en Fotos, primero puedes guardarla en Archivos.
3. Cuando el proveedor de imágenes esté habilitado, y después de consultar ARASAAC, puedes elegir **Ningún resultado me sirve · Generar con IA**. Revisa la imagen antes de usarla. Si no representa bien la idea, cancela o selecciona otro recurso.
4. Usa **Administrar categorías** para crear grupos como **Higiene**. En la vista previa, revisa la etiqueta y asígnale las categorías que faciliten encontrar el pictograma. Confirma para incorporarlo. Luego puedes abrir su editor para ajustar la etiqueta o las categorías.
5. Si el sistema impide eliminar un pictograma, revisa las rutinas que muestra el aviso. Sustituye el pictograma en esas rutinas y guarda los cambios antes de volver a intentar eliminarlo.

**Dictado.** Usa el micrófono del campo de búsqueda y concede los permisos solicitados. Revisa el texto transcrito, edítalo si hace falta y pulsa **Buscar**. Si el idioma no está disponible para reconocimiento en el dispositivo, se deniega un permiso o se cancela, puedes escribir el término. [Flujo de incorporación](diagrams/rendered/content-activity.svg)

<img src="evidence/visual-validation/capturas/04a-revision-pictograma.png" alt="Vista previa de un pictograma de jabón con etiqueta y botón Aprobar y guardar" width="330">

## CU03 · Crear y mantener rutinas

En administración, abre **Rutinas**. Describe la actividad por escrito o con el micrófono si está disponible. Pulsa **Generar propuesta** para obtener pasos y sugerencias de pictogramas. Usa **Crear manualmente** si prefieres elegir todo o la IA no responde.

Revisa el nombre y el orden de los pasos. Puedes agregar, eliminar, reordenar y editar pasos, y cambiar o aprobar el pictograma de cada uno. Una propuesta lingüística tiene de tres a cinco pasos y el editor admite hasta doce. Solo guarda cuando todos los pictogramas estén aprobados y la secuencia represente la actividad. **Guardar rutina** solicita confirmación. Si cancelas, la propuesta no queda guardada. Un recurso incorporado por separado al catálogo permanece disponible.

Las rutinas guardadas se pueden volver a abrir, editar o eliminar desde administración. Al eliminar una rutina, sus pictogramas quedan en el catálogo. [Flujo de rutinas](diagrams/rendered/routine-activity.svg)

<img src="evidence/visual-validation/capturas/07a-confirmacion-guardado.png" alt="Diálogo para confirmar el guardado de una rutina de tres pasos" width="330">

## CU04 · Revisar recomendaciones

Desde administración, abre **Recomendaciones** y solicita propuestas. Se usa el contexto guardado del perfil. Comprueba que cada imagen y su etiqueta sean útiles para la persona. Elige **Revisar y aceptar** para editar la propuesta y confirmar su incorporación, o **Rechazar** para descartarla. Si no aparecen sugerencias, revisa el contexto y continúa con una búsqueda de pictogramas o con una imagen propia.

<img src="evidence/visual-validation/capturas/10a-revision-recomendacion-ir-al-colegio.png" alt="Revisión de la recomendación Ir al colegio antes de incorporarla" width="330">

## CU05 · Consultar y escuchar recursos

En visualización, elige una categoría para encontrar pictogramas. Pulsa el botón de altavoz de un pictograma para escuchar su etiqueta. Abre una rutina guardada para consultar los pasos en orden de izquierda a derecha. Desliza para ver los demás pasos y pulsa el botón de altavoz de cada paso para escuchar su etiqueta. Puedes usar la pantalla del iPad en ambas orientaciones.

<img src="evidence/visual-validation/capturas/13-rutina-comunicativa.png" alt="Vista en modo comunicativo con tres pictogramas ordenados y botones de voz" width="330">

## Resolver problemas frecuentes

| Situación | Qué hacer |
|---|---|
| La contraseña es incorrecta o el acceso se bloquea | Comprueba que usas la credencial del entorno correcto. Tras cinco fallos, espera cinco minutos. Si olvidaste la contraseña, pide a la persona operadora del Mac que la reemplace. |
| El servidor aparece indisponible | Comprueba que el iPad tenga acceso al Mac anfitrión. Solicita a la persona operadora que revise el backend y la red. |
| No aparece una imagen para importar | Guarda una copia en **Archivos**, confirma que su extensión sea PNG, JPG o WebP y vuelve a abrir el selector. |
| La propuesta tarda, falla o tiene acciones incorrectas | Vuelve a intentar con una descripción breve o crea la rutina manualmente. Revisa siempre la secuencia y las imágenes antes de guardar. |
| ARASAAC no responde | Usa recursos aprobados del catálogo o importa una imagen propia. Si el error persiste, solicita revisar la conectividad. |
| No aparece generación de imágenes | Comprueba con la persona operadora que el proveedor esté habilitado. Esta capacidad requiere un modelo de imagen configurado y verificado. |
| No transcribe o no se oye la etiqueta | Revisa permisos de micrófono y reconocimiento, volumen y salida de audio. Usa el teclado cuando el dictado no esté disponible. |

El recorrido integrado y la voz audible se comprobaron en el simulador de iPad. Quedan por comprobar el dictado real, el uso con VoiceOver y la instalación en iPad físico. La generación de imágenes requiere una comprobación adicional con un modelo real. [Índice completo de capturas](evidence/visual-validation/captures-index.md) [Estado detallado](evidence/iteration-5/mvp-validation.md) · [Instalación](development-setup.md) · [Operación](operating-procedures.md)
