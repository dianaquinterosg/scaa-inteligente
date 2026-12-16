# Validación manual en Device Hub

Usar el [entorno aislado de Iteración 5](../../development-setup.md#validar-la-iteración-5-en-el-simulador) con datos sintéticos y Ollama disponible. Abrir Xcode → Open Developer Tool → Device Hub. Probar en vertical y horizontal y registrar el resultado por escenario.

| ID | CA | Acción y resultado esperado | Estado |
|---|---|---|---|
| I5-M01 | CA04.1–CA04.2 | Entrar en administración, guardar intereses/actividades/rutinas sintéticas y obtener recomendaciones. Comprobar etiqueta, imagen y exclusión de recursos ya incorporados. Repetir sin contexto y con Ollama detenido. | Pendiente |
| I5-M02 | CA04.3 | Rechazar una sugerencia y cancelar la revisión de otra. Confirmar una tercera con etiqueta/categoría editadas. Volver a Pictogramas y verificar que solo aparece la confirmada. | Pendiente |
| I5-M03 | CA05.1–CA05.2 | En visualización, filtrar el catálogo, reproducir una etiqueta, abrir una rutina y reproducir un paso. Verificar correspondencia del audio, orden horizontal y desplazamiento, sin controles de edición. | Pendiente |
| I5-M04 | CA02.20 | Dictar en el catálogo y en la descripción de rutina. Editar el resultado y enviar desde el control habitual. Cancelar otro dictado y comprobar que se conserva el texto anterior. Denegar un permiso y buscar por escrito. | Pendiente |
| I5-M05 | CA02.21–CA02.22 | Con un proveedor real habilitado, probar un concepto sin alternativa adecuada. Cancelar una generación y aprobar una nueva tras revisar la imagen y editar sus datos. Confirmar que el catálogo conserva el origen IA solo al guardar. | Pendiente de proveedor |
| I5-M06 | CU01–CU03 | Guardar contexto, incorporar un pictograma, crear y guardar una rutina con la configuración lingüística de la demo. Reiniciar y comprobar recuperación e integridad referencial. | Pendiente |
