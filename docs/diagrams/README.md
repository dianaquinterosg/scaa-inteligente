# Diagramas del MVP

| Vista | Propósito | Fuente | SVG |
|---|---|---|---|
| Contexto | Actores, cliente, ubicación de inferencia y servicios externos | [PlantUML](system-context.puml) | [SVG](rendered/system-context.svg) |
| Casos de uso | Objetivos CU01–CU05 y extensiones condicionadas | [PlantUML](use-cases.puml) | [SVG](rendered/use-cases.svg) |
| Actividad de pictogramas | Búsqueda, importación, generación y aprobación | [PlantUML](content-activity.puml) | [SVG](rendered/content-activity.svg) |
| Actividad de rutinas | Propuesta, edición alternativa y confirmación | [PlantUML](routine-activity.puml) | [SVG](rendered/routine-activity.svg) |
| Secuencia CU01 | Configurar y recuperar perfil | [PlantUML](cu01-sequence.puml) | [SVG](rendered/cu01-sequence.svg) |
| Secuencia CU02 | Catálogo, alternativas y borrado protegido | [PlantUML](cu02-sequence.puml) | [SVG](rendered/cu02-sequence.svg) |
| Secuencia CU03 | Propuesta y guardado transaccional | [PlantUML](cu03-sequence.puml) | [SVG](rendered/cu03-sequence.svg) |
| Secuencia CU04 | Recomendar y aprobar recursos | [PlantUML](iteration-5-recommendations.puml) | [SVG](rendered/iteration-5-recommendations.svg) |
| Secuencia CU05 | Cambiar modo y consultar una rutina | [PlantUML](iteration-4-modes.puml) | [SVG](rendered/iteration-4-modes.svg) |
| Componentes | Capas, sistemas y dependencias | [PlantUML](components.puml) | [SVG](rendered/components.svg) |
| Clases | Interfaces Dart y repositorios Python seleccionados | [PlantUML](classes.puml) | [SVG](rendered/classes.svg) |
| Entidad-relación | Esquema de datos y cardinalidades | [PlantUML](data-er.puml) | [SVG](rendered/data-er.svg) |
| Despliegue actual | Procesos, nodos, archivos y red | [PlantUML](deployment-current.puml) | [SVG](rendered/deployment-current.svg) |
| Operación objetivo | Diseño de evolución para múltiples usuarios | [PlantUML](target-operations.puml) | [SVG](rendered/target-operations.svg) |

## Criterio UML de los casos de uso

Las personas y ARASAAC permanecen fuera del límite del sistema. Los casos se nombran por objetivos observables. La confirmación es obligatoria al incorporar un pictograma y se representa con `include` desde el caso que la invoca. `extend` apunta al caso base y se usa para consultas externas, opciones de incorporación, dictado, generación y escucha cuando se cumple la condición indicada. Los diagramas de actividad y secuencia describen el orden, confirmaciones de rutina y fallos. [OMG UML 2.5.1, cláusula 18](https://www.omg.org/spec/UML/2.5.1/PDF)

## Reproducir los SVG

Usar Java y PlantUML 1.2026.10. Desde la raíz del repositorio, indicar en la variable `SCAA_PLANTUML_JAR` la ruta **absoluta** del jar. [Distribución de PlantUML](https://github.com/plantuml/plantuml/releases)

```sh
cd docs/diagrams
java -Djava.awt.headless=true -jar "$SCAA_PLANTUML_JAR" -checkonly -failfast2 '*.puml'
java -Djava.awt.headless=true -jar "$SCAA_PLANTUML_JAR" -tsvg -o rendered '*.puml'
```

Los diagramas estructurales emplean el motor Smetana. Revisar rótulos y flechas en los SVG después de editar una fuente. La vista operacional objetivo documenta un diseño de producción. Las demás representan componentes o escenarios del MVP según se indica en la tabla.
