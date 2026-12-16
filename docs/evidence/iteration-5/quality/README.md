# Evaluación cuantitativa preliminar OE1–OE4

**Versión funcional evaluada:** 8caa72e. **Tipo de evidencia:** análisis documental y de controles, integración real por API y widgets focalizados. La medición con participantes y la comparación cronometrada en iPad quedan pendientes. [Procedimientos y fuentes](procedures.md) · [Matriz completa](comparison.tsv) · [Resumen ejecutivo](executive-summary.md)

## OE1 · Incorporar pictogramas

| Escenario | TD Snap | SCAA integrado o importado | Reducción frente a TD Snap | Referencia manual interna | Reducción interna |
|---|---:|---:|---:|---:|---:|
| Manzana | 9 | 6 | 33,3 % | 12 | 50,0 % |
| Cepillo de dientes | 9 | 8 | 11,1 % | 12 | 33,3 % |
| Mochila | 9 | 6 | 33,3 % | 12 | 50,0 % |
| Pijama | 9 | 6 | 33,3 % | 12 | 50,0 % |
| Imagen personalizada | 7 | 6 | 14,3 % | 6 | 0,0 % (misma importación) |

La comparación externa tiene **5 pares documentales**, mediana **33,3 %**, rango **11,1–33,3 %**. Ningún caso alcanza el 50 % de reducción para las rutas comparadas. TD Snap permite búsqueda nativa y foto local. Si el buscador nativo ya muestra el término, puede reducir su conteo, lo que reduce aún más la ventaja estimada de SCAA.

El contraste interno entre descarga web e integración tiene **4 pares**, mediana **50,0 %**, rango **33,3–50,0 %**. P5 se excluye de esa mediana porque aplica el mismo flujo en ambos lados. Si la referencia empieza en el navegador en primer plano, la mediana del contraste interno baja a **45,5 %**. El resultado depende del estado inicial y no establece cumplimiento integral de OE1 porque falta el tiempo. Las búsquedas reales de P1–P4 tardaron **0,782–0,864 s por API**, que no equivale al tiempo de la tarea. [Resultados de confirmación](api-confirmations.json)

## OE2 · Crear rutinas

Cada caso requiere cuatro acciones esenciales prefijadas. Los conteos reconstruidos corresponden a los controles necesarios con las correcciones identificadas; las búsquedas y guardados fueron reales por API. Las operaciones de corrección y los pictogramas están detallados en el registro. [Guiones](tasks.json) · [Correcciones](corrections.tsv) · [Salidas reales](real-proposals.json)

| Rutina | Manual SCAA | Ideal IA | IA sobre salida real | Reducción interna | Latencia API |
|---|---:|---:|---:|---:|---:|
| Lavarse las manos | 29 | 10 | 16 | 44,8 % | 8,246 s |
| Cepillarse los dientes | 29 | 10 | 10 | 65,5 % | 5,512 s |
| Prepararse para dormir | 29 | 10 | 20 | 31,0 % | 3,798 s |
| Ir al baño | 29 | 10 | 23 | 20,7 % | 3,382 s |
| Guardar los juguetes | 29 | 10 | 32 con recuperación manual | −10,3 % frente a manual directo | 3,417 s hasta el 502 |

La comparación interna de **4 propuestas válidas** tiene mediana **37,9 %** y rango **20,7–65,5 %**. Solo una alcanza 50 %. Excluir R5 de esta mediana conserva la distinción entre éxito asistido y recuperación manual. Al incluir la recuperación como estrategia completa en los cinco casos, la mediana es **31,0 %** y el rango **−10,3–65,5 %**. El ideal hipotético es **65,5 %** en los cinco casos. El catálogo local preparado reduce la referencia manual a 25 si los cuatro recursos están visibles. Esa preparación no se midió.

Para la comparación externa, **TD Snap tiene un mínimo documental de 17 y total indeterminado** en los cinco escenarios. Para alcanzar 50 % frente a TD Snap, el total real tendría que ser al menos **32, 20, 40 y 46** para R1–R4, respectivamente. R5 no produjo un par asistido válido. Tamaño válido para un porcentaje externo exacto: **0 pares**. Tamaño de muestra para tiempo de usuario, externo e interno: **0 pares**. Las cuatro respuestas válidas tardaron **3,382–8,246 s** de API, mediana **4,655 s**. El modelo corrió en CPU, precargado, con Qwen3 4B Instruct y perfil lingüístico. Los resultados de rutina se guardaron como selecciones técnicas en SQLite temporal; R5 se guardó por la ruta manual de la evaluación. [Consultas y confirmaciones reales](api-confirmations.json)

## OE3 · Pertinencia

**11 de 14 = 78,6 %** en tres perfiles sintéticos con Ollama y ARASAAC reales. Supera el umbral de 70 % en la clasificación exploratoria de un evaluador. Se incluyeron los tres casos dudosos en el denominador como no pertinentes. «Baño» y «pasear» pierden parte del contexto, y «rompecabezas» muestra un juguete más específico. Las 14 propuestas se produjeron con catálogo inicialmente vacío. La repetición con el ID 8389 aprobado se excluyó para mantener la condición inicial y sirvió para verificar que se deduplicó. Las cuatro expresiones sin imagen asociada no se mostraron; quedaron fuera del denominador definido en el instrumento. El perfil sin contexto devolvió vacío sin inferencia. [Ficha por recomendación](oe3-recommendations.tsv) · [Sonda reutilizada](../mvp-real-probe.json) · [Revisión visual original](../cu04-review.tsv)

## OE4 · Uso sin asistencia

Las **18 pruebas focalizadas** de catálogo, rutinas y visualización pasaron. Los widgets comprueban el filtro, la localización de un recurso, su etiqueta enviada al canal de síntesis, la navegación, el orden de los pasos y la etiqueta del último paso. La revisión técnica también cubre ambas orientaciones, texto ampliado y controles del modo visualización. Las pruebas registran el canal de voz, y el audio audible y VoiceOver requieren un dispositivo. **OE4 no medido**, con cero participantes e intentos empíricos. [Tareas y ficha](oe4-tasks.md)

## Reproducir

Desde la raíz, arrancar [Ollama por CPU en el puerto aislado 11445](../../../development-setup.md#validación-integral-del-mvp) y ejecutar en SQLite temporal:

~~~sh
mkdir -p work/quality-evaluation
PYTHONPATH=backend:backend/scripts .venv/bin/python docs/evidence/iteration-5/quality/run-proposals.py \
  > work/quality-evaluation/real-proposals.json
PYTHONPATH=backend:backend/scripts .venv/bin/python docs/evidence/iteration-5/quality/run-confirmations.py \
  > work/quality-evaluation/api-confirmations.json
cd frontend
flutter test --no-pub test/pictogram_test.dart test/routine_test.dart test/view_mode_test.dart
~~~

Se conservan las metas del [SRS](../../../SRS.md) y la [ficha empírica general](../oe-results.tsv). Para medir tiempos, ejecutar los procedimientos comparables en un mismo iPad y registrar gestos, esperas, repeticiones y correcciones desde la instrucción hasta verificar el resultado. El análisis preliminar carece de cronometraje humano y de una instalación de TD Snap observada.
