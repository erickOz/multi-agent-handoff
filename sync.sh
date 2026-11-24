#!/usr/bin/env bash
# Copia la skill desde ESTE repo (la única fuente) a las carpetas de los otros agentes.
#
#   Fuente (repo git, en GitHub):  ~/.claude/skills/multi-agent-handoff   ← Claude Code (y OpenCode)
#   Copias (sin git, no editar):   ~/.agents/skills/multi-agent-handoff   ← Codex (y OpenCode)
#                                  ~/.hermes/skills/software-development/multi-agent-handoff ← Hermes
#
# Uso, tras mejorar la skill:  git commit … && ./sync.sh && git push
# OpenCode no sigue symlinks, por eso son copias reales. Nunca toca la fuente.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TARGETS=(
  "$HOME/.agents/skills/multi-agent-handoff"
  "$HOME/.hermes/skills/software-development/multi-agent-handoff"
)
for t in "${TARGETS[@]}"; do
  mkdir -p "$t"
  if [ "$(cd "$t" && pwd -P)" = "$REPO_DIR" ]; then echo "skip -> $t (es la fuente)"; continue; fi
  rsync -a --delete --exclude .git --exclude .DS_Store "$REPO_DIR/" "$t/"
  echo "sync -> $t"
done
echo "Hecho."
