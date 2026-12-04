# AGENTS.md — Instrucciones para todo agente de IA

> Este archivo aplica a Claude Code, OpenCode, Antigravity, Gemini CLI o cualquier otro agente.
> Si eres Claude Code y estás leyendo CLAUDE.md: este es el archivo real de instrucciones.

## Protocolo obligatorio de inicio de sesión

Antes de escribir una sola línea de código:

0. Mira si existe `handoff/SESION-ABIERTA.md`. Si existe y no es tuyo, **para y
   pregunta al usuario**: hay otro agente trabajando en esta carpeta. Si no
   existe, créalo (agente, tarea, qué haces ahora, zona que vas a tocar, desde
   cuándo, equipo y qué archivos ya estaban cambiados al abrir); es
   local y no se versiona (`.git/info/exclude`). Reescribe su línea «Ahora»
   cada vez que cambies de paso y bórralo al cerrar o pausar. Si no puedes
   seguir sin el usuario, esa línea empieza por «esperando tu» o «necesito
   que» y dice qué falta: así el tablero le avisa.
1. Lee `handoff/PLAN.md` — estado de las tareas del proyecto.
2. Lee `handoff/PROGRESS.md` — últimas 2-3 entradas para heredar contexto.
2b. Lee la sección "Aprendizajes acumulados" de este archivo, y los documentos
    del índice de referencia que apliquen a tu tarea.
3. Ejecuta `git log --oneline -10` y `git status` — estado real del código.
3b. **Verifica cada pendiente antes de mencionarlo**: búscalo en todo `PLAN.md`
    (por id, nombre o número), en `PROGRESS.md`, en `git log` y en la fuente viva
    (código, base de datos, servicio). Si ya está hecho, márcalo `[x]` ahora. Al
    usuario le dices: pendientes confirmados, cerrados ahora y sin comprobar.
4. Identifica tu tarea: la marcada `[~]` (en progreso) o la primera `[ ]` ya verificada de la fase actual.
5. Detecta si hay trabajo paralelo. En solitario, marca la tarea `[~]` en
   `handoff/PLAN.md`. En paralelo, no asignes IDs desde tu copia local: el
   coordinador publica primero la reserva y `handoff/tasks/T-XX.md`.

## Protocolo obligatorio de fin de sesión (o pausa)

**«Cerremos el chat»** (disparador literal) ejecuta el cierre completo sin que el
usuario tenga que pedir cada paso: inventario de todo lo hecho en el chat
(también lo que hizo el usuario por su cuenta), `[x]` con evidencia en
`PLAN.md` y en todas sus menciones, entrada en `PROGRESS.md`, reglas nuevas en
`AGENTS.md`, notas de memoria caducas corregidas, ramas fusionadas eliminadas,
push, e informe corto de pendientes reales verificados. Detalle en la skill.

**Cierre preventivo por cuota:** si el usuario avisa de que la ventana de tokens
o la cuota se agota ("me quedan pocos tokens", "guarda el estado"), o notas que
la tarea no cerrará en esta sesión, ejecuta este protocolo ANTES de seguir
escribiendo código. Un cierre limpio a tiempo vale más que media tarea extra.

1. Commit del trabajo, aunque esté incompleto: `wip: T-XX descripción de lo que falta`.
2. En solitario, agrega una entrada a `handoff/PROGRESS.md` y actualiza
   `handoff/PLAN.md`. En paralelo, actualiza solo `handoff/tasks/T-XX.md`; el
   integrador consolida los archivos centrales.
3. `[x]` o `integrated` solo si la verificación quedó registrada.
4. Si `handoff/PROGRESS.md` supera ~50 entradas, mueve las antiguas a `handoff/PROGRESS.archive.md`
   y deja solo las últimas ~10 (la entrada más reciente nunca se mueve).

## Reglas de trabajo

- Una tarea a la vez. No avances a la siguiente sin cerrar la actual.
- Tareas atómicas: si una tarea te tomará más de una sesión, divídela en subtareas dentro de `handoff/PLAN.md` primero.
- Nunca marques `[x]` sin registrar la verificación de la tarea (ver Escalera de verificación).
- No refactorices código fuera del alcance de tu tarea sin registrarlo en `handoff/PROGRESS.md`.
- Ante una decisión de diseño ambigua: elige la opción más simple, documéntala en `handoff/PROGRESS.md` bajo "Decisiones".
- Si encuentras un bug fuera de tu tarea: NO lo arregles; agrégalo como tarea nueva en `handoff/PLAN.md` (sección Backlog).
- Al iniciar, detecta concurrencia por locks, manifiestos, commits, worktrees y
  `git status`; no esperes que el usuario avise.
- Commits solo con los archivos que tú editaste, añadidos uno por uno (`git add ruta`); nunca `git add -A`, `git add .` ni `git commit -a`.
- Si aparece cambiado un archivo que no tocaste (o ya lo estaba al abrir): para, no lo reviertas, no lo incluyas en tu commit y dile al usuario qué archivo es y a qué hora cambió.
- Solo lectura es literal: si la tarea es analizar o auditar, no edites, no instales dependencias y no arranques servidores.
- No entres a la zona que otro agente declaró en `handoff/SESION-ABIERTA.md`; `PLAN.md`, `PROGRESS.md`, dependencias y configuración solo los toca quien entró primero.

## Modo paralelo

- Desde que se activa, nadie implementa ni commitea directamente en `main`.
- El coordinador reserva cada tarea con un commit publicado en `main`: ID,
  responsable, rama, worktree, commit base, dependencias, propiedad de rutas y
  `handoff/tasks/T-XX.md`. Si el push falla, sincroniza y reintenta.
- Una tarea equivale a una rama, un worktree y un manifiesto. Nunca compartas
  worktree ni edites rutas ajenas sin reasignación explícita.
- El agente actualiza solo su manifiesto; el integrador consolida `PLAN.md` y
  `PROGRESS.md`, y fusiona una tarea a la vez. Quien integra los commits o el PR
  a `main` también actualiza, en ese mismo cierre, toda documentación afectada
  (`PLAN`, `PROGRESS`, manifiesto, README, ADR, runbook o referencias).
- Antes del PR, detén servidores/watchers, actualiza referencias, revisa los
  workflows reales de CI y ejecuta todos sus gates reproducibles. Compara los
  fallos con la línea base registrada al reservar.
- Las urgencias también usan rama/manifiesto propios y declaran qué tareas
  quedan obsoletas o necesitan rebase.
- Después de integrar, compara la rama con `main`. Si no conserva commits únicos
  y su worktree está limpio, elimina el worktree y la rama local/remota. Si hay
  trabajo único o cambios sin commit, no borres: registra responsable y próximo
  paso. No dejes ramas fusionadas, vacías u obsoletas abiertas «por si acaso».

## Verificación (definición de "terminado")

Verificar = **demostrar, de una forma que el siguiente agente pueda confiar y
reproducir, que la tarea quedó hecha y no rompiste lo que ya funcionaba.**
NO significa "los tests pasan"; significa "hay evidencia reproducible". Los tests
solo son la forma más barata y confiable de esa evidencia, no la única.

### Escalera de verificación

Cada tarea se verifica en el **escalón más alto que el proyecto permita hoy**.
Si un escalón alto no existe, se usa el inmediato inferior. Nunca se salta.

- **E3 · Tests automatizados** — la suite en verde: `[comando de tests]`
- **E2 · Chequeos estáticos** — typecheck / lint / que el build compile sin errores: `[comando]`
- **E1 · Smoke manual** (mínimo por defecto si no hay tooling) — la app levanta con
  `[comando dev]`, se ejercita a mano el flujo afectado, y se registran en
  `handoff/PROGRESS.md` los **pasos exactos + resultado** (idealmente con captura), de modo
  que otro agente o persona pueda repetirlos.
- **E0 · Revisión** (solo tareas de contenido/config sin lógica) — lectura del diff;
  se justifica en `handoff/PROGRESS.md` por qué no aplica ejecutar.

**Regla de oro:** una tarea pasa a `[x]` solo si su verificación quedó registrada
en `handoff/PROGRESS.md` de forma reproducible. "Funciona en mi máquina" sin pasos escritos
no cuenta.

<!-- AJUSTAR POR PROYECTO: -->
- **Escalón actual del proyecto:** (ej. "E1 manual — aún sin tooling")
- **Comandos disponibles hoy:** (ej. `dev: npm run dev`; test/lint/build: no configurados)
- **Flujos críticos para smoke E1:** (los que SIEMPRE se prueban a mano tras un
  cambio — ej. login, checkout, envío de formulario de contacto)

**Subir de escalón es una mejora OPCIONAL, no un requisito de arranque.** Montar
lint/build/tests entra al Backlog como tarea normal; el sistema funciona igual
mientras tanto operando en el escalón que haya.

## Stack y comandos del proyecto

<!-- AJUSTAR POR PROYECTO -->
- Stack: (ej. Next.js 14, TypeScript, Tailwind, Supabase)
- Dev: `npm run dev`
- Convención de commits: `tipo: T-XX descripción` (feat, fix, wip, chore, docs)
- Rama de trabajo: (ej. `develop`; nunca commitear directo a `main`)

## Convenciones de código

<!-- AJUSTAR POR PROYECTO -->
- (ej. componentes en PascalCase, hooks en src/hooks, no usar any, etc.)

## Documentación de referencia del proyecto

> Índice de documentos que ya existen. NO se duplica su contenido aquí.
> Cada uno lleva cuándo leerlo y su nivel de confianza.
> Confianza: `[vigente]` verificado al día · `[parcial]` mayormente válido, verificar contra el código · `[histórico]` solo contexto, el código manda.

<!-- AJUSTAR POR PROYECTO -->
| Documento | Cuándo leerlo | Confianza |
|---|---|---|
| `docs/arquitectura.md` | Antes de tocar estructura o agregar módulos | [vigente] |
| `docs/api-externa.md` | Al integrar con la pasarela / servicios externos | [parcial] |
| `README.md` | Setup del entorno local | [vigente] |

**Regla:** si un documento contradice al código, gana el código. Reporta la
contradicción en `handoff/PROGRESS.md` y baja la confianza del documento en esta tabla.

## Aprendizajes acumulados

> Reglas nacidas de errores reales de este proyecto. Si un gotcha aparece
> 2-3 veces en `handoff/PROGRESS.md`, se promueve aquí y deja de repetirse.
> Formato: regla en imperativo + de dónde salió.

<!-- Se llena con el tiempo. Ejemplo: -->
- Nunca correr migraciones sin backup previo — se perdió data de staging en T-14.
- Los webhooks de la pasarela necesitan ngrok en local — descubierto en T-09.
