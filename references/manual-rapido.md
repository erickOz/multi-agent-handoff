# Manual rápido — Skill multi-agent-handoff

> Versión de bolsillo del sistema. Para el detalle completo: `SKILL.md`,
> `references/setup.md` (instalación) y `references/evolucion.md` (retrospectivas).

## Lo esencial en 30 segundos

El estado del proyecto vive en **3 archivos + git**, nunca en la memoria del agente:

| Archivo | Qué es | Quién lo toca |
|---|---|---|
| `AGENTS.md` | Reglas de trabajo del proyecto | Se lee siempre; se edita poco |
| `handoff/PLAN.md` | Tareas y su estado | El agente lo actualiza al tomar/cerrar tareas |
| `handoff/PROGRESS.md` | Diario de relevo (entradas nuevas arriba) | El agente escribe una entrada al cerrar |

`AGENTS.md` vive en la raíz (las herramientas lo auto-descubren ahí); el estado
volátil se agrupa en `handoff/` para no mezclarse con los archivos del proyecto.

Estados de tarea: `[ ]` pendiente · `[~]` en progreso (lock, 1 agente) · `[x]`
terminada **y verificada** · `[!]` bloqueada.

---

## A) Proyecto NUEVO (Ruta A)

```
1. Crea el scaffold del proyecto (ej. create-next-app) y git init + primer commit
2. Dile a cualquier agente: "Instala el sistema de relevo multiagente en este proyecto nuevo"
3. El agente copiará las plantillas y descompondrá tu objetivo en tareas atómicas en handoff/PLAN.md
4. TÚ revisas y apruebas el plan  ← el paso que más tiempo ahorra
5. Empieza el bucle: "toma la T-01"
```

Regla de oro: cada tarea debe caber en **una sesión** y tener un resultado
**verificable** ("lograr Y medible", no "mejorar X").

## B) Proyecto AVANZADO (Ruta B)

```
1. Repo git con árbol limpio (commitea lo pendiente primero)
2. Dile: "Instala el sistema de relevo en este proyecto (Ruta B)"
3. El agente hace arqueología SOLO LECTURA: stack, comandos reales,
   qué está hecho vs a medias, deuda, y mide la verificación disponible
4. TÚ revisas el reporte y corriges (él no conoce tu historia de negocio)
5. El agente rellena AGENTS.md + handoff/PLAN.md + handoff/PROGRESS.md (lo hecho va a "Fase 0" en [x]),
   entrada cero, commit y merge
```

---

## El día a día (lo único que memorizas)

| Momento | Qué dices |
|---|---|
| Abrir sesión | *"Retoma el proyecto X"* |
| Tokens agotándose | *"Me quedan pocos tokens, guarda el estado"* |
| Cambiar de agente | *"Te releva otro agente"* |
| Cerrar bien | *"Cierra la sesión"* (commit wip + entrada PROGRESS + PLAN al día) |

**Verificación (escalera):** E3 tests → E2 lint/build → E1 smoke manual →
E0 revisión de diff. Una tarea solo pasa a `[x]` con evidencia reproducible
escrita en `handoff/PROGRESS.md`.

### Si trabajan varios agentes en paralelo

El plan y el diario siguen siendo compartidos, pero el código no: una tarea por
rama y worktree, con propiedad explícita de archivos. Un integrador revisa,
verifica y fusiona una tarea a la vez en `main`. Los cambios externos sin código
(hosting, Meta, correo) solo necesitan el lock de la tarea y el diario.

---

## Errores comunes (no los cometas)

- ❌ Tareas grandes ("rediseñar la API") → divídelas antes de empezar
- ❌ Saltarte tu aprobación del plan
- ❌ Marcar `[x]` sin evidencia de verificación
- ❌ Dos agentes en la misma rama o worktree a la vez (paralelo = rama + worktree por tarea)
- ❌ Instalar el sistema en medio de una urgencia con el repo sucio
- ❌ Dejar que `AGENTS.md` crezca sin podar — los aprendizajes caben en una pantalla

## Mantenimiento

- **Cada 2-4 semanas**: retrospectiva → promueve gotchas repetidos a
  "Aprendizajes acumulados" de `AGENTS.md` (máx. 2 reglas por retro)
- **`handoff/PROGRESS.md` > 50 entradas**: las viejas se mueven a `handoff/PROGRESS.archive.md`
