#!/usr/bin/env bash
# PreCompact(auto) cuenta autocompactaciones por sesión; SessionStart(compact) avisa a Claude en la 3ª.
set -euo pipefail
input=$(cat)
sid=$(jq -r '.session_id // "unknown"' <<<"$input")
dir="$HOME/.claude/compact-count"; mkdir -p "$dir"
f="$dir/$sid"
case "${1:-}" in
  count) echo $(( $(cat "$f" 2>/dev/null || echo 0) + 1 )) > "$f" ;;
  check)
    n=$(cat "$f" 2>/dev/null || echo 0)
    [ "$n" -ge 3 ] && [ ! -e "$f.done" ] || exit 0
    touch "$f.done"
    msg="AVISO AUTOMÁTICO: esta sesión ha llegado a $n autocompactaciones. Haz ahora, sin preguntar: 1) Escribe TRASPASO-$(date +%F).md en el repo con todo lo útil de este chat que no esté ya en el repo (decisiones, pendientes, datos de reservas, mensajes). 2) Actualiza AGENTS.md si hace falta, commit y push a main. 3) Crea una sesión nueva con mcp__claude-code-remote__create_session (mismo repo/entorno) con un prompt que le diga que lea AGENTS.md y el TRASPASO y continúe. 4) Obtén el id de esta sesión con mcp__claude-code-remote__get_session (sin session_id) y ARCHÍVALA con mcp__claude-code-remote__archive_session. NUNCA borres sesiones: siempre archivar. 5) Dile al usuario en una línea el enlace/título de la sesión nueva."
    jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$m}}' ;;
esac
