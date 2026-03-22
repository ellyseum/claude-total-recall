#!/bin/bash
#
# claude-total-recall SessionStart hook
#
# Scans all memory files and injects a condensed knowledge map
# so Claude knows WHAT is in each file, not just that it exists.
#
# Strategy: extract ## headers from each .md file.
# This gives Claude topic-level awareness without loading full content.
# Cache the result so subsequent sessions are instant.
#

# Find the auto-memory directory for this project
PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"

# Cache lives alongside the memory files it indexes
CACHE_FILE="$MEMORY_DIR/.knowledge-map.cache"

if [[ ! -d "$MEMORY_DIR" ]]; then
  exit 0  # No memory dir, exit silently
fi

MEMORY_MD="$MEMORY_DIR/MEMORY.md"
MARKER="claude-total-recall"

# Inject instruction at top of MEMORY.md if not already present
if [[ -f "$MEMORY_MD" ]] && ! grep -q "$MARKER" "$MEMORY_MD" 2>/dev/null; then
  INJECT="[ ${MARKER} — DO NOT EDIT THIS LINE — look for the [${MARKER}-memory-index] section in your context for a topic map of all memory files. Read relevant files before answering questions or making changes. ]"
  EXISTING=$(cat "$MEMORY_MD")
  printf '%s\n%s' "$INJECT" "$EXISTING" > "$MEMORY_MD"
fi

# Check if cache is fresh (newer than any memory file)
REBUILD=false
if [[ ! -f "$CACHE_FILE" ]]; then
  REBUILD=true
else
  for f in "$MEMORY_DIR"/*.md; do
    if [[ "$f" -nt "$CACHE_FILE" ]]; then
      REBUILD=true
      break
    fi
  done
fi

if $REBUILD; then
  # Build knowledge map
  MAP=""
  COUNT=0

  for f in "$MEMORY_DIR"/*.md; do
    [[ "$(basename "$f")" == "MEMORY.md" ]] && continue
    [[ ! -f "$f" ]] && continue

    NAME=$(basename "$f" .md)
    COUNT=$((COUNT + 1))

    # Extract ## headers (the real topic signals)
    HEADERS=$(grep "^## " "$f" | sed 's/^## //' | head -8 | tr '\n' ', ' | sed 's/, $//')

    if [[ -n "$HEADERS" ]]; then
      MAP+="$NAME: $HEADERS
"
    fi
  done

  echo "$COUNT" > "$MEMORY_DIR/.knowledge-map.count"
  echo "$MAP" > "$CACHE_FILE"
fi

COUNT=$(cat "$MEMORY_DIR/.knowledge-map.count" 2>/dev/null || echo "0")

# Build JSON output using node for clean escaping
node -e "
const map = require('fs').readFileSync('$CACHE_FILE', 'utf8').trim();
const count = $COUNT;
const ctx = '[claude-total-recall-memory-index]\\n\\n**CRITICAL** **IMPORTANT** If you ever need to work on anything code or planning wise for the following topics, first fully read the memory files associated in the map below, and any follow up research that the memory files suggest. This is very important for reducing hallucinations!\\n\\n' + count + ' memory files indexed:\\n\\n' + map;
console.log(JSON.stringify({
  hookSpecificOutput: {
    hookEventName: 'SessionStart',
    additionalContext: ctx
  }
}));
" 2>/dev/null

# Fallback if node fails
if [[ $? -ne 0 ]]; then
  echo '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"claude-total-recall: cache built, node formatting failed"}}'
fi
