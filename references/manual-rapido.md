# Manual rápido — Skill multi-agent-handoff

> Versión de bolsillo del sistema. Para el detalle completo: `SKILL.md`,
> `references/setup.md` (instalación) y `references/evolucion.md` (retrospectivas).

## Lo esencial en 30 segundos

El estado vive en archivos versionados + git, nunca en la memoria del agente:

| Archivo | Qué es | Quién lo toca |
|---|---|---|
| `AGENTS.md` | Reglas de trabajo del proyecto | Se lee siempre; se edita poco |
| `handoff/PLAN.md` | Cola y estado consolidados | En solitario: el agente. En paralelo: coordinador/integrador |
| `handoff/PROGRESS.md` | Diario consolidado | En solitario: el agente. En paralelo: integrador |
| `handoff/tasks/T-XX.md` | Manifiesto vivo de una tarea paralela | Su responsable y el integrador |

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
| Abrir sesión | *"Retomemos el proyecto"* (verifica cada pendiente antes de listarlo) |
| Tokens agotándose | *"Me quedan pocos tokens, guarda el estado"* |
| Cambiar de agente | *"Te releva otro agente"* |
| Cerrar el chat | *"Cerremos el chat"* (inventario de todo lo hecho, PLAN/PROGRESS/AGENTS/memoria al día, ramas limpias, informe de pendientes reales) |

**Verificación (escalera):** E3 tests → E2 lint/build → E1 smoke manual →
E0 revisión de diff. Una tarea solo pasa a `[x]` con evidencia reproducible
escrita en `handoff/PROGRESS.md`.

### Si trabajan varios agentes en paralelo

1. Desde que se activa este modo, nadie implementa directamente en `main`.
2. Un coordinador reserva cada tarea mediante un commit atómico publicado en
   `main`: ID, responsable, rama, worktree, dependencias, propiedad de rutas y
   `handoff/tasks/T-XX.md`. Un push rechazado obliga a sincronizar y reintentar.
3. Solo después se crea la rama y worktree desde el commit base registrado. Una
   tarea equivale a una rama, un worktree y un manifiesto.
4. Cada agente modifica solo sus rutas y su manifiesto; no usa `PLAN.md` o
   `PROGRESS.md` como bitácoras concurrentes.
5. Antes del PR detiene procesos locales, revisa los workflows reales de CI y
   ejecuta todos los gates reproducibles, comparando con la línea base reservada.
6. Un integrador fusiona una tarea a la vez, consolida el handoff y cualquier
   documentación afectada, y verifica `main`.
7. Tras integrar, elimina worktree y ramas local/remota cuando la rama esté
   completamente contenida en `main` y el árbol esté limpio. Si conserva trabajo
   único, documenta dueño y siguiente acción; no la borres ni la abandones.

---

## Errores comunes (no los cometas)

- ❌ Tareas grandes ("rediseñar la API") → divídelas antes de empezar
- ❌ Saltarte tu aprobación del plan
- ❌ Marcar `[x]` sin evidencia de verificación
- ❌ Listar pendientes copiados del plan sin comprobar si ya se hicieron
- ❌ Entrar a una carpeta sin mirar `handoff/SESION-ABIERTA.md`: dos agentes abiertos en el mismo árbol se pisan antes de
  cualquier commit. Si existe y no es tuyo, se pregunta al usuario.
- ❌ `git add -A` o `git commit -a`: te llevas el trabajo de otro agente. Se añade archivo por archivo.
- ❌ Revertir o confirmar un archivo que cambió sin que lo tocaras: se avisa al usuario.
- ❌ «Solo voy a analizar» y acabar instalando o parchando: solo lectura es literal.
- ❌ Terminar un chat sin «Cerremos el chat»: lo no marcado vuelve como falso pendiente
- ❌ Dos agentes en la misma rama o worktree a la vez (paralelo = rama + worktree por tarea)
- ❌ Elegir un ID mirando solo un `PLAN.md` local
- ❌ Todos editando `PLAN.md` y `PROGRESS.md` en paralelo
- ❌ Recordar los checks de CI en vez de leer `.github/workflows`
- ❌ Dejar servidores o watchers activos durante el gate previo al PR
- ❌ Integrar código y dejar la documentación pertinente para otro agente
- ❌ Acumular ramas ya fusionadas, vacías u obsoletas
- ❌ Instalar el sistema en medio de una urgencia con el repo sucio
- ❌ Dejar que `AGENTS.md` crezca sin podar — los aprendizajes caben en una pantalla

## Mantenimiento

- **Cada 2-4 semanas**: retrospectiva → promueve gotchas repetidos a
  "Aprendizajes acumulados" de `AGENTS.md` (máx. 2 reglas por retro)
- **`handoff/PROGRESS.md` > 50 entradas**: las viejas se mueven a `handoff/PROGRESS.archive.md`
