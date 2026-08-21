# AGENTS.md — Instrucciones para todo agente de IA

> Este archivo aplica a Claude Code, OpenCode, Antigravity, Gemini CLI o cualquier otro agente.
> Si eres Claude Code y estás leyendo CLAUDE.md: este es el archivo real de instrucciones.

## Protocolo obligatorio de inicio de sesión

Antes de escribir una sola línea de código:

1. Lee `handoff/PLAN.md` — estado de las tareas del proyecto.
2. Lee `handoff/PROGRESS.md` — últimas 2-3 entradas para heredar contexto.
2b. Lee la sección "Aprendizajes acumulados" de este archivo, y los documentos
    del índice de referencia que apliquen a tu tarea.
3. Ejecuta `git log --oneline -10` y `git status` — estado real del código.
4. Identifica tu tarea: la marcada `[~]` (en progreso) o la primera `[ ]` de la fase actual.
5. Si tomas una tarea nueva, márcala `[~]` en `handoff/PLAN.md` ANTES de empezar (actúa como lock).

## Protocolo obligatorio de fin de sesión (o pausa)

**Cierre preventivo por cuota:** si el usuario avisa de que la ventana de tokens
o la cuota se agota ("me quedan pocos tokens", "guarda el estado"), o notas que
la tarea no cerrará en esta sesión, ejecuta este protocolo ANTES de seguir
escribiendo código. Un cierre limpio a tiempo vale más que media tarea extra.

1. Commit del trabajo, aunque esté incompleto: `wip: T-XX descripción de lo que falta`.
2. Agrega una entrada al inicio de `handoff/PROGRESS.md` con el formato definido ahí.
3. Actualiza `handoff/PLAN.md`: `[x]` solo si la verificación quedó registrada (ver Escalera de verificación); si no, déjala `[~]`.
4. Si `handoff/PROGRESS.md` supera ~50 entradas, mueve las antiguas a `handoff/PROGRESS.archive.md`
   y deja solo las últimas ~10 (la entrada más reciente nunca se mueve).

## Reglas de trabajo

- Una tarea a la vez. No avances a la siguiente sin cerrar la actual.
- Tareas atómicas: si una tarea te tomará más de una sesión, divídela en subtareas dentro de `handoff/PLAN.md` primero.
- Nunca marques `[x]` sin registrar la verificación de la tarea (ver Escalera de verificación).
- No refactorices código fuera del alcance de tu tarea sin registrarlo en `handoff/PROGRESS.md`.
- Ante una decisión de diseño ambigua: elige la opción más simple, documéntala en `handoff/PROGRESS.md` bajo "Decisiones".
- Si encuentras un bug fuera de tu tarea: NO lo arregles; agrégalo como tarea nueva en `handoff/PLAN.md` (sección Backlog).
- Al iniciar, detecta concurrencia por los locks `[~]` ajenos, las últimas entradas de `PROGRESS.md`, commits recientes y `git status`; no esperes que el usuario avise. Si hay una tarea ajena activa o cambios que no tomaste, asume paralelismo. Antes de editar código crea una rama y `git worktree` propios; asignar propiedad de archivos, commitear solo en esa rama y dejar que un integrador fusione/verifique una tarea a la vez en `main`. Las configuraciones externas sin código solo necesitan el lock y el diario. Nunca compartir un worktree ni hacer commits desde un árbol con cambios ajenos.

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
