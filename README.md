# multi-agent-handoff

Skill para que varios agentes de IA (Claude Code, Codex, OpenCode, Gemini CLI, Antigravity, Cursor…), incluso de
modelos distintos, trabajen sobre un mismo proyecto turnándose sin perder el hilo. El estado vive en archivos del repo
(`AGENTS.md`, `handoff/PLAN.md`, `handoff/PROGRESS.md`) y en git, nunca en la memoria de un agente.

*A skill that lets different AI coding agents hand work off to each other on the same repo: the project state lives in
committed files, not in any agent's memory. Written in Spanish.*

## Qué hace

- **«Retomemos el proyecto»:** el agente lee el plan y el diario, comprueba en git y en el código cada pendiente y
  propone la siguiente tarea.
- **«Cerremos el chat»:** inventaría lo hecho, actualiza plan, diario y reglas, hace commit y deja el relevo listo.
- **Modo paralelo:** una tarea = una rama + un worktree + un manifiesto, con reserva atómica de ids e integrador.
- **Escalera de verificación:** una tarea solo se cierra con evidencia reproducible.

## Instalar

La skill es una carpeta con `SKILL.md`. Clónala donde tu agente busca skills:

```bash
# Claude Code
git clone https://github.com/erickOz/multi-agent-handoff ~/.claude/skills/multi-agent-handoff

# Codex (y OpenCode, que también lee ~/.claude/skills)
git clone https://github.com/erickOz/multi-agent-handoff ~/.agents/skills/multi-agent-handoff
```

Para otro agente, clónala en su carpeta de skills, o copia `assets/AGENTS.md` a la raíz del proyecto: casi todos los
agentes leen `AGENTS.md`.

Alternativa con el instalador de skills (sin probar en este repo): `npx skills add erickOz/multi-agent-handoff`.

Actualizar: `git -C ~/.claude/skills/multi-agent-handoff pull`.

## Usarla en un proyecto

Dile al agente «instala el sistema de handoff en este proyecto». La skill sigue `references/setup.md` (proyecto nuevo o
avanzado) y crea `AGENTS.md`, `handoff/PLAN.md`, `handoff/PROGRESS.md` y `handoff/tasks/`. Desde ahí, cada sesión
empieza con «Retomemos el proyecto» y termina con «Cerremos el chat». Manual corto: `references/manual-rapido.md`.

## Licencia

MIT. Ver `LICENSE`.
