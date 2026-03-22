#!/bin/bash
#
# claude-total-recall PreToolUse hook
# Intercepts /total-recall and /total-recall-update skill invocations
#

INPUT=$(cat)
SKILL_NAME=$(echo "$INPUT" | jq -r '.tool_input.skill // empty')

PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
CACHE="$MEMORY_DIR/.knowledge-map.cache"
COUNT_FILE="$MEMORY_DIR/.knowledge-map.count"
PLUGIN_ROOT="$CLAUDE_PLUGIN_ROOT"

# ─── /total-recall ─────────────────────────────────────────
if [[ "$SKILL_NAME" == "total-recall" || "$SKILL_NAME" == "claude-total-recall:total-recall" ]]; then

  if [[ ! -f "$CACHE" ]]; then
    cat << 'EOF'
{"hookSpecificOutput":{"suppressOutput":false,"additionalContext":"No knowledge map cache found. Run /total-recall-update to build it."}}
EOF
    exit 0
  fi

  COUNT=$(cat "$COUNT_FILE" 2>/dev/null || echo "0")
  CACHE_AGE=$(( ($(date +%s) - $(stat -c '%Y' "$CACHE")) / 60 ))
  NOW=$(date +%s)

  # Build tree into temp file
  TREE_FILE=$(mktemp)
  echo "MEMORY.md (index)" > "$TREE_FILE"

  ENTRIES=()
  while IFS=':' read -r name sections; do
    name=$(echo "$name" | xargs)
    [[ -z "$name" ]] && continue
    f="$MEMORY_DIR/${name}.md"
    if [[ -f "$f" ]]; then
      mtime=$(stat -c '%Y' "$f")
      age=$(( (NOW - mtime) / 86400 ))
      if [[ $age -gt 0 ]]; then age_str="${age}d"
      else
        hours=$(( (NOW - mtime) / 3600 ))
        if [[ $hours -gt 0 ]]; then age_str="${hours}h"
        else age_str="$(( (NOW - mtime) / 60 ))m"; fi
      fi
    else
      age_str="?"
    fi
    sections=$(echo "$sections" | sed 's/,/, /g' | head -c 55 | sed 's/, *$//')
    ENTRIES+=("${name}|${age_str}|${sections}")
  done < "$CACHE"

  TOTAL=${#ENTRIES[@]}
  for i in "${!ENTRIES[@]}"; do
    IFS='|' read -r name age sections <<< "${ENTRIES[$i]}"
    if [[ $((i + 1)) -eq $TOTAL ]]; then
      printf '└── %s (%s)  %s\n' "$name" "$age" "$sections" >> "$TREE_FILE"
    else
      printf '├── %s (%s)  %s\n' "$name" "$age" "$sections" >> "$TREE_FILE"
    fi
  done
  printf '\n%s files | cache: %sm old\n' "$COUNT" "$CACHE_AGE" >> "$TREE_FILE"

  node -e "
const fs = require('fs');
const tree = fs.readFileSync('$TREE_FILE', 'utf8');
fs.unlinkSync('$TREE_FILE');
console.log(JSON.stringify({
  hookSpecificOutput: {
    suppressOutput: false,
    additionalContext: '[total-recall-tree-output] Output ONLY the tree below in a code block. This is NOT the SessionStart knowledge map - this is the formatted tree view from the /total-recall command. No commentary:\n\n' + tree
  }
}));
  " 2>/dev/null

  if [[ $? -ne 0 ]]; then
    rm -f "$TREE_FILE"
  fi
  exit 0
fi

# ─── /total-recall-update ─────────────────────────────────
if [[ "$SKILL_NAME" == "total-recall-update" || "$SKILL_NAME" == "claude-total-recall:total-recall-update" ]]; then

  rm -f "$CACHE" "$COUNT_FILE"
  bash "$PLUGIN_ROOT/hooks/session-start.sh" > /dev/null 2>&1
  COUNT=$(cat "$COUNT_FILE" 2>/dev/null || echo "0")

  cat << EOF
{"hookSpecificOutput":{"suppressOutput":false,"additionalContext":"Knowledge map rebuilt. ${COUNT} files indexed. Tell the user: cache rebuilt, ${COUNT} files indexed."}}
EOF
  exit 0
fi
