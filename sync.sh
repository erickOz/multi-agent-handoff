#!/usr/bin/env bash
# Sincroniza la skill handoff desde este repo (fuente única) a las 3 carpetas
# de agentes. OpenCode NO sigue symlinks (su scanner usa glob), por eso aqui
# se hace cp -R (copia real), no symlink.
set -e
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGETS=(
  "$HOME/.claude/skills/multi-agent-handoff"
  "$HOME/.agents/skills/multi-agent-handoff"
  "$HOME/.hermes/skills/software-development/multi-agent-handoff"
)
for t in "${TARGETS[@]}"; do
  # nunca borrar la fuente: si el destino es este mismo repo, saltarlo
  if [ -d "$t" ] && [ "$(cd "$t" && pwd -P)" = "$(cd "$REPO_DIR" && pwd -P)" ]; then
    echo "skip -> $t (es la fuente)"; continue
  fi
  # si es symlink, eliminarlo y dejar carpeta real
  if [ -L "$t" ]; then rm "$t"; fi
  rm -rf "$t"
  mkdir -p "$(dirname "$t")"
  cp -R "$REPO_DIR/." "$t/"
  echo "sync -> $t"
done
echo "Hecho. Recorda: git add -A && git commit en el repo si editaste."
