# Hacer evolucionar el sistema

El sistema mejora convirtiendo el historial en reglas. El aprendizaje sube por
tres niveles, de lo efímero a lo permanente:

1. **`handoff/PROGRESS.md` (registro)** — cada sesión deja gotchas y decisiones. Crece sin
   límite; nadie lo lee entero.
2. **`AGENTS.md` → "Aprendizajes acumulados" (doctrina del proyecto)** — lo que se
   repite 2-3 veces en el registro se promueve a regla. Curado y corto.
3. **Plantilla base (doctrina transversal)** — lo útil en varios proyectos sube y
   se aplica a los siguientes.

La disciplina clave es **podar**: la sección de aprendizajes debe caber en una
pantalla. Una regla que ya es obvia o que nunca se aplicó debe eliminarse.
Doctrina que crece sin límite deja de leerse, y una regla que nadie lee es peor
que no tenerla. Cuando una retrospectiva proponga 8 reglas, quedarse con 2.

## Retrospectiva del proyecto (cada 2-4 semanas)

Objetivo: mejorar el sistema de trabajo, no el producto.

1. Leer todas las entradas de `handoff/PROGRESS.md` desde la última retrospectiva.
2. Identificar patrones: gotchas repetidos, errores cometidos más de una vez,
   decisiones que hubo que rehacer, tareas subestimadas.
3. Para cada patrón recurrente (2+ veces), proponer una regla concreta en
   imperativo para "Aprendizajes acumulados" de `AGENTS.md`.
4. Revisar si alguna regla actual ya no aplica, estorba o se contradice con la
   práctica: proponer eliminarla o corregirla.
5. Evaluar el tamaño de las tareas: si varias necesitaron más de una sesión,
   proponer un criterio más estricto de granularidad.
6. Revisar la tabla de documentación de referencia: ¿cambió algún nivel de confianza?

Mostrar las propuestas al usuario antes de editar `AGENTS.md`. Ser selectivo.

## Promover aprendizajes a la plantilla base (cada 1-2 meses)

Comparar "Aprendizajes acumulados" del proyecto contra la plantilla base.
Clasificar cada aprendizaje:

- **GENERAL** — aplicaría a cualquier proyecto → proponer subirlo a la plantilla,
  redactado de forma agnóstica al stack.
- **ESPECÍFICO** — solo aplica a este stack/cliente → se queda en el proyecto.

Criterios para promover a la plantilla base: ocurrió en 2+ proyectos distintos, o
tuvo un costo alto aunque haya sido una sola vez (pérdida de datos, retrabajo
mayor); se puede redactar sin mencionar un stack; y es accionable (dice qué hacer,
no describe un problema). Si no cumple, se queda donde nació.

## Indexar documentación existente

Si el proyecto ya tiene docs (READMEs, arquitectura, ADRs), no duplicar su
contenido en `AGENTS.md`: indexarlos con cuándo leerlos y un nivel de confianza
(`[vigente]` / `[parcial]` / `[histórico]`). Contrastar cada doc contra el código
real para asignar la confianza. Regla: si un doc contradice al código, gana el
código; reportarlo en `handoff/PROGRESS.md` y bajar la confianza del doc.

## Editar la propia skill

La fuente única es el repo git `~/.claude/skills/multi-agent-handoff` (privado
en GitHub: `erickOz/multi-agent-handoff`). Las carpetas de Codex
(`~/.agents/skills/…`) y Hermes (`~/.hermes/skills/software-development/…`) son
copias sin git: **no se editan**. Tras cada mejora: commit en la fuente,
`./sync.sh` y `git push`.
