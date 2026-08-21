---
name: multi-agent-handoff
description: >-
  Coordina varios agentes de IA (Claude Code, OpenCode, Antigravity, Cursor,
  etc.), posiblemente de modelos distintos, para trabajar sobre un mismo
  proyecto de forma que cualquiera pueda retomar donde otro quedó. Úsalo
  SIEMPRE que el usuario: empiece o cierre una sesión de trabajo en un proyecto
  que use este sistema; pida "continuar donde quedó otro agente", "retomar la
  tarea", "Retomemos el proyecto" (disparador literal), "cerrar/pausar la
  sesión", "traspaso" o "handoff"; avise de que la
  ventana de tokens o la cuota se está agotando ("me quedan pocos tokens",
  "guarda el estado", "que te releve otro agente"); quiera aplicar,
  instalar o adoptar este flujo en un proyecto nuevo o ya avanzado; o mencione
  AGENTS.md, PLAN.md o PROGRESS.md. Actívalo aunque el usuario no nombre el
  sistema por su nombre, siempre que el contexto sea trabajo continuado y
  verificable en un repositorio con relevo entre agentes.

# Metadatos para que Hermes la auto-descubra (la skill vive en una sola
# fuente: ~/.claude/skills/multi-agent-handoff y Hermes la apunta vía symlink).
metadata:
  hermes:
    tags: [handoff, multi-agent, coordination, project-context, workflow]
    related_skills: [plan, spike, test-driven-development, requesting-code-review]
---

# Multi-agent handoff

Sistema para que agentes de IA distintos (y de modelos distintos) trabajen sobre
un mismo proyecto turnándose sin perder el hilo. Funciona en cualquier
herramienta que lea `AGENTS.md` (Claude Code, OpenCode, Antigravity, Gemini CLI,
Cursor…).

## Principio único del que sale todo lo demás

**El estado del proyecto vive en archivos del repositorio, nunca en la memoria
de un agente.** La memoria de sesión se pierde al cerrar, difiere entre modelos
y no se puede auditar. Un archivo commiteado, sí. Por eso cada agente se orienta
leyendo archivos al empezar y deja su rastro en archivos al terminar. Si algo
importa y no está en un archivo o en un commit, para el sistema no existe.

Tres archivos sostienen esto en cada proyecto:

- **`AGENTS.md`** (en la raíz) — las reglas de trabajo (doctrina). Pequeño y curado; se lee siempre. Vive en la raíz porque las herramientas lo auto-descubren ahí; no se mueve.
- **`handoff/PLAN.md`** — las tareas y su estado. La fuente de verdad de qué falta.
- **`handoff/PROGRESS.md`** — el diario de relevo. Cada agente escribe aquí al pausar o terminar.

La doctrina (`AGENTS.md`) está en la raíz; el estado volátil se agrupa en
`handoff/` para no mezclarse con los archivos propios del proyecto (código,
requirements, etc.). Los agentes llegan a `handoff/` porque `AGENTS.md` les
dice dónde está.

Git es el cuarto pilar: los commits son los checkpoints reales. El código nunca
miente; un `handoff/PROGRESS.md` desactualizado sí.

## Estados de una tarea en handoff/PLAN.md

`[ ]` pendiente · `[~]` en progreso (funciona como lock: solo un agente a la vez)
· `[x]` terminada y verificada · `[!]` bloqueada. Una tarea solo llega a `[x]`
con su verificación registrada (ver escalera abajo).

## El ciclo de cada sesión de trabajo

Cuando el usuario esté trabajando en un proyecto que ya tiene el sistema
instalado, seguir este bucle. Es lo que reemplaza los "prompts de copiar-pegar".

### Al ABRIR una sesión (o al retomar el trabajo)

1. Leer `handoff/PLAN.md`, `handoff/PROGRESS.md` (últimas 2-3 entradas) y la sección
   "Aprendizajes acumulados" de `AGENTS.md`.
2. Ejecutar `git log --oneline -10` y `git status` para ver el estado real.
3. Identificar la tarea: la que esté `[~]` (que otro dejó a medias) o la primera
   `[ ]` de la fase actual.
4. Si es una tarea nueva, marcarla `[~]` en `handoff/PLAN.md` ANTES de empezar (el lock).
5. **Proponer el plan al usuario y esperar su confirmación antes de implementar.**
   Corregir un plan cuesta segundos; corregir código mal encaminado cuesta horas.

Si la tarea la dejó otro agente a medias: leer su última entrada en `handoff/PROGRESS.md`
y el diff del último commit. Confirmar qué está hecho, qué falta y qué decisiones
ya se tomaron — **no revertirlas**. Luego continuar.

### Al CERRAR una sesión (o pausar, aunque la tarea quede incompleta)

1. Commit del trabajo, aunque esté a medias: `wip: T-XX lo que falta`.
2. Escribir una entrada nueva al inicio de `handoff/PROGRESS.md` (formato abajo).
3. Actualizar `handoff/PLAN.md`: `[x]` solo si la verificación quedó registrada; si no, `[~]`.

Escribir la entrada de `handoff/PROGRESS.md` pensando en que **otro agente de otro modelo
la leerá sin ningún contexto previo**. Ese es el criterio de calidad.

### Cierre preventivo por cuota (relevo de emergencia)

El relevo más común es por agotamiento: la ventana de tokens o la cuota se acaba
a mitad de tarea. La regla es **cerrar antes de quedarse sin margen**: un cierre
limpio a tiempo vale más que media tarea extra.

- **Disparadores:** el usuario avisa ("me quedan pocos tokens", "guarda el
  estado", "que te releve otro agente") o el agente nota que la sesión acumula
  mucho contexto y la tarea no cerrará en esta sesión.
- **Acción:** dejar de escribir código y ejecutar el protocolo de cierre
  completo (commit `wip:` + entrada en `handoff/PROGRESS.md` + `handoff/PLAN.md` al día).
- En ese cierre, "Pendiente" y "Decisiones" se escriben con especial cuidado:
  el siguiente agente retomará sin ningún otro contexto.
- Nunca estirar la sesión "hasta que aguante": si muere sin entrada en
  `handoff/PROGRESS.md`, el trabajo queda invisible para el sistema.

### Formato de entrada en handoff/PROGRESS.md

```markdown
## AAAA-MM-DD — T-XX (completa | incompleta) — [herramienta/modelo]
- Hecho: qué se implementó y en qué archivos
- Pendiente: qué falta EXACTAMENTE para cerrar (específico y accionable)
- Decisiones: elecciones tomadas y por qué (para que nadie las revierta)
- Gotchas: trampas, configs raras, cosas que le ahorran tiempo al siguiente
- Verificación: qué se corrió/probó y su resultado
- Último commit: hash + mensaje
```

### Mantener handoff/PROGRESS.md ligero (rotación)

`handoff/PROGRESS.md` crece sin límite y todo agente lo abre al iniciar sesión: un
archivo enorme encarece cada relevo. Cuando supere las ~50 entradas (o 2-3
meses), mover las antiguas a `handoff/PROGRESS.archive.md` y dejar en el activo solo
las últimas ~10. La entrada más reciente nunca se mueve.

## Escalera de verificación (definición de "terminado")

Verificar NO significa "los tests pasan". Significa **demostrar, de una forma que
el siguiente agente pueda confiar y reproducir, que la tarea quedó hecha y no
rompió lo que ya funcionaba.** Los tests son solo la forma más barata de esa
evidencia, no la única. Muchos proyectos válidos (landings, sitios, scripts) no
tienen tooling de tests, y el sistema debe funcionar igual.

Cada tarea se verifica en el **escalón más alto que el proyecto permita hoy**. Si
no existe, se usa el inmediato inferior. Nunca se salta la verificación.

- **E3 · Tests automatizados** — la suite en verde. El ideal.
- **E2 · Chequeos estáticos** — typecheck / lint / que el build compile sin errores.
- **E1 · Smoke manual** (mínimo por defecto si no hay tooling) — la app levanta,
  se ejercita a mano el flujo afectado y se registran en `handoff/PROGRESS.md` los pasos
  exactos y el resultado, de modo que otro pueda reproducirlos.
- **E0 · Revisión** (solo tareas de contenido/config sin lógica) — leer el diff;
  justificar en `handoff/PROGRESS.md` por qué no aplica ejecutar.

Regla de oro: una tarea pasa a `[x]` solo con su verificación registrada de forma
reproducible en `handoff/PROGRESS.md`. "Funciona en mi máquina" sin pasos escritos no cuenta.

Montar tooling que falte (subir de escalón) es una mejora que va al Backlog como
tarea normal; **nunca es requisito para empezar a usar el sistema.**

## Reglas de trabajo que todo agente debe respetar

- Una tarea a la vez. No avanzar a la siguiente sin cerrar la actual.
- Tareas atómicas: si una no cabe en una sesión, dividirla en `handoff/PLAN.md` primero.
- No refactorizar fuera del alcance de la tarea sin registrarlo en `handoff/PROGRESS.md`.
- Bug ajeno encontrado de paso: NO arreglarlo; agregarlo al Backlog de `handoff/PLAN.md`.
- Ante ambigüedad de diseño: elegir lo más simple y documentarlo en `handoff/PROGRESS.md`.
- No mezclar modelos a mitad de una decisión de diseño abierta: que la cierre
  quien la empezó, o reiniciarla desde el plan.

## Modo paralelo: aislar el código, compartir el estado

El handoff funciona con un único árbol de trabajo cuando los agentes se relevan.
Si dos o más agentes van a **editar código al mismo tiempo**, no deben compartir
el mismo directorio ni trabajar directamente sobre `main`: `git status`, el
staging y un commit de uno pueden capturar cambios del otro.

Al abrir una sesión, **detectar activamente** si hay concurrencia antes de
editar: revisar los locks `[~]` de `PLAN.md`, las últimas entradas de
`PROGRESS.md`, los commits recientes y `git status --short`. Si hay una tarea
activa de otro agente, archivos modificados/staged que el agente no tomó, o el
usuario informa trabajo simultáneo, asumir paralelismo aunque nadie lo haya
pedido expresamente. Antes de editar código, crear una rama y worktree propios;
no escribir en el árbol compartido para "probar" si esos cambios pertenecen a
otro agente. Si la tarea solo modifica una cuenta externa o el diario de
coordinación, el lock y el diario bastan; no crear un worktree solo por esa
configuración.

Para paralelismo real, mantener `AGENTS.md`, `handoff/PLAN.md` y
`handoff/PROGRESS.md` como estado común, pero aislar el código de cada tarea:

1. El coordinador divide el trabajo en tareas sin archivos solapados y asigna la
   propiedad de los archivos o módulos a cada agente.
2. Cada agente toma una sola tarea y trabaja en su **propia rama y worktree**,
   por ejemplo: `git worktree add ../proyecto-T-07 -b agent/T-07 origin/main`.
   Nunca usar el mismo worktree para dos agentes que escriben código.
3. Cada agente inspecciona, modifica, verifica y commitea solo en su rama. No
   integra ni empuja cambios ajenos desde un árbol de trabajo compartido.
4. Un agente integrador, o el usuario, actualiza `main`: revisa el diff,
   ejecuta la verificación requerida, integra una tarea terminada a la vez y
   recién entonces pushea. Si hay conflicto, vuelve a la persona dueña de esa
   tarea en lugar de arreglarlo de paso.
5. Tras integrar, registrar la verificación en `PROGRESS.md` y eliminar el
   worktree terminado con `git worktree remove <ruta>`.

El lock `[~]` sigue siendo necesario: evita que dos agentes tomen la misma
tarea.

## Instalar el sistema en un proyecto

Cuando el usuario quiera adoptar esto en un proyecto (nuevo o avanzado), leer
`references/setup.md` y seguir la ruta que corresponda. Resumen:

- **Proyecto nuevo:** instalar plantillas → descomponer el objetivo en tareas
  atómicas en `handoff/PLAN.md` → que el usuario apruebe el plan → arrancar el bucle.
- **Proyecto avanzado:** instalar plantillas → hacer arqueología del código (solo
  lectura) → reconstruir `handoff/PLAN.md` con lo ya hecho marcado `[x]` → entrada cero
  en `handoff/PROGRESS.md` → arrancar el bucle.

Las plantillas listas para copiar están en `assets/`: `AGENTS.md` va a la raíz
del proyecto (obligatorio); `PLAN.md` y `PROGRESS.md` van dentro de `handoff/`
(hay que crear la carpeta). En Claude Code, crear además `CLAUDE.md` con la línea
`Lee y sigue AGENTS.md.` para que apunte al archivo común.
`Lee y sigue AGENTS.md.` para que apunte al archivo común.

## Hacer evolucionar el sistema

El aprendizaje fluye de lo efímero a lo permanente: `handoff/PROGRESS.md` (registro) →
"Aprendizajes acumulados" de `AGENTS.md` (doctrina del proyecto) → plantilla base
(doctrina transversal). Cuando un gotcha aparece 2-3 veces, se promueve a regla.
La disciplina está en podar: la sección de aprendizajes debe caber en una
pantalla. Para las retrospectivas y la promoción entre proyectos, leer
`references/evolucion.md`.

## Referencias

- `references/setup.md` — instalación paso a paso para proyecto nuevo y avanzado.
- `references/evolucion.md` — retrospectivas y promoción de aprendizajes.
- `references/manual-rapido.md` — manual de bolsillo: rutas A/B resumidas, uso
  diario, errores comunes. Ideal para compartir con humanos o releer rápido.
- `assets/AGENTS.md`, `assets/PLAN.md`, `assets/PROGRESS.md` — plantillas a copiar.
