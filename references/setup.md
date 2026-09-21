# Instalación del sistema en un proyecto

Guiar al usuario según el caso. Al final, ambas rutas convergen en el bucle de
sesión descrito en `SKILL.md`.

## Paso común: instalar las plantillas

1. Confirmar que el proyecto es un repo git con el árbol limpio
   (`git status`). Si no es repo: `git init` + primer commit. Si hay cambios sin
   guardar: commitearlos antes de seguir.
2. Crear una rama de instalación: `git checkout -b setup/multi-agente`.
3. Copiar las plantillas de `assets/`: `AGENTS.md` a la **raíz** del proyecto
   (obligatorio: las herramientas lo auto-descubren ahí); `PLAN.md` y
   `PROGRESS.md` dentro de `handoff/`; crear también `handoff/tasks/` y copiar
   `TASK.md` como `handoff/TASK.template.md`.
4. Crear el puente al archivo común, según la herramienta:
   - Claude Code: `echo "Lee y sigue AGENTS.md." > CLAUDE.md`.
   - Gemini CLI: `echo "Lee y sigue AGENTS.md." > GEMINI.md`.
   - OpenCode y Antigravity leen `AGENTS.md` de forma nativa: no necesitan puente.
5. Completar en `AGENTS.md` las secciones marcadas "AJUSTAR POR PROYECTO":
   stack, comandos reales, convenciones, escalón de verificación.

## Ruta A — Proyecto NUEVO

1. Asegurar que exista el scaffold del proyecto (el esqueleto que genera, por
   ejemplo, `npx create-next-app`). El sistema necesita un repo con algo dentro.
2. Descomponer el objetivo del usuario en fases y tareas atómicas en `handoff/PLAN.md`.
   Cada tarea debe ser completable en una sesión y tener un resultado verificable
   (no "mejorar X", sino "lograr Y medible").
3. **Mostrar el plan al usuario y esperar aprobación antes de escribir código.**
4. Si el proyecto aún no tiene forma de verificar (ni build ni tests), definir el
   escalón de verificación disponible (probablemente E1 smoke manual) y, si se
   desea, poner "montar tooling de verificación" como una de las primeras tareas.
   No es obligatorio para arrancar.
5. Commit, merge a la rama de trabajo, y comenzar el bucle de sesión.

## Ruta B — Proyecto YA AVANZADO

1. **Línea base (la hace el usuario o el agente, midiendo, no asumiendo):**
   ejecutar `npm run` para ver qué scripts existen, y probar los de verificación
   que haya. Interpretar:
   - "Missing script" / no existe → ese escalón no está configurado (normal).
   - Existe y pasa → escalón disponible (E2/E3).
   - Existe y falla → escalón roto; arreglarlo es candidato a T-01.
   - No hay ninguno → se opera en E1 (smoke manual). Válido.
2. **Arqueología (solo lectura, sin escribir archivos).** Reconocer el proyecto:
   stack y estructura; comandos reales (leídos de package.json/Makefile/CI, no
   inventados); escalón de verificación disponible y flujos críticos a probar a
   mano si es E1; convenciones ya usadas; qué está terminado y funcionando (marcar
   si se verificó en el código o es suposición); qué está a medias; deuda y
   riesgos. Separar claramente HECHOS VERIFICADOS de SUPOSICIONES.
3. **Revisar el reporte con el usuario.** El agente no conoce el historial ni las
   decisiones de negocio; corregir antes de seguir.
4. **Generar `AGENTS.md`** reflejando lo que el proyecto YA hace (no lo ideal). Si
   hay inconsistencias en el código, elegir la convención dominante y anotar la
   excepción.
5. **Reconstruir `handoff/PLAN.md`:** una "Fase 0: Ya implementado" con lo terminado en
   `[x]` (una línea por bloque); lo a medias como `[~]`/`[ ]` con lo que falta;
   deuda y bugs al Backlog como `B-XX`. **Revisar con lupa los `[x]`:** el agente
   tiende a marcar como terminado lo que solo parece estarlo.
6. **Entrada cero de `handoff/PROGRESS.md`** titulada "Adopción del sistema": estado
   actual, línea base de verificación medida, decisiones de arquitectura a
   respetar, y gotchas encontrados. Agregar a mano las restricciones de negocio
   que el agente no puede inferir del código.
7. Si el proyecto es grande, hacer la arqueología por módulo, no todo de golpe.
8. Commit, merge, y comenzar el bucle de sesión.

## Si habrá agentes en paralelo

1. Proteger `main`: ningún agente implementa directamente allí. Si GitHub está
   disponible, exigir PR y checks obligatorios.
2. Designar un coordinador. Cada reserva es un commit publicado en `main` que
   asigna un ID, responsable, dependencias y rutas, y crea
   `handoff/tasks/T-XX.md`. Si el push es rechazado, sincronizar y reintentar;
   nunca asignar otro ID desde una copia local.
3. Solo después de la reserva, crear una rama y worktree por tarea desde el
   commit base registrado:

```bash
git fetch origin
git worktree add ../<proyecto>-<tarea> -b agent/<tarea> origin/main
```

4. Registrar en el manifiesto la propiedad de rutas, dependencias y estado base
   de CI. Los agentes actualizan únicamente su manifiesto.
5. Antes del PR, detener procesos locales, leer `.github/workflows` y ejecutar
   todos los gates reproducibles, incluidos E2E cuando existan.
6. Un integrador fusiona una rama a la vez y, en esa misma integración,
   consolida `PLAN.md`, `PROGRESS.md`, el manifiesto y cualquier documentación
   afectada; después verifica `main`.
7. Si la rama ya está contenida en `main` y el worktree está limpio, elimina el
   worktree y las ramas local/remota. Si conserva commits únicos o cambios sin
   commit, documenta responsable y siguiente acción en vez de borrarla.

## Errores comunes al instalar

- Tareas demasiado grandes: si no caben en una sesión, el relevo falla. Dividir antes.
- Saltarse la aprobación del plan por el usuario: es donde más tiempo se ahorra.
- Marcar `[x]` sin ver la evidencia de verificación.
- Instalar el sistema en medio de una urgencia y con el repo sucio.
- Dos agentes editando en la misma rama o worktree a la vez.
- Reservar IDs solo en una copia local del plan.
- Permitir commits directos a `main` durante el modo paralelo.
- No declarar propiedad de rutas, dependencias o la línea base de CI.
- Integrar el código sin cerrar su documentación.
- Dejar ramas completamente fusionadas o sin trabajo pendiente abiertas.
