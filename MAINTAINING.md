# Mantener la skill (solo para quien la mantiene)

Cuando el usuario pida cambiar o mejorar esta skill (no el sistema dentro de un
proyecto, sino la skill misma):

- **Fuente única:** el repo git `~/.claude/skills/multi-agent-handoff`, público
  en GitHub (`erickOz/multi-agent-handoff`). Solo se edita ahí.
- **Copias, sin git, que no se editan:** `~/.agents/skills/multi-agent-handoff`
  (Codex; OpenCode lee esta y la de Claude) y
  `~/.hermes/skills/software-development/multi-agent-handoff` (Hermes). Si una
  copia tiene cambios que la fuente no tiene, llevarlos primero a la fuente.

Pasos, siempre los cuatro:

1. Editar en la fuente. Si el cambio toca el inicio o el cierre, actualizar
   también `assets/AGENTS.md` y `references/manual-rapido.md`, que lo repiten.
2. `git commit` en la fuente.
3. `./sync.sh` (copia de una sola vía, con `rsync`, hacia las copias; nunca
   toca la fuente) y comprobar con
   `diff -rq --exclude=.git --exclude=.DS_Store <fuente> <copia>` que quedaron idénticas.
4. `git push`.

Los proyectos que ya usan la skill tienen su propio `AGENTS.md`: si el cambio
es una regla que deben seguir también los agentes que no cargan la skill,
avisar al usuario de qué proyectos conviene actualizar.

Otros equipos no necesitan nada de esto: instalan con el README.
