---
name: total-recall-update
description: Force rebuild the total-recall knowledge map cache
---

# /total-recall-update

Force rebuild the total-recall knowledge map cache and show what changed.

## Instructions

1. Find the auto-memory directory:
   ```bash
   PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
   MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
   ```

2. Delete the existing cache files:
   ```bash
   rm -f "$MEMORY_DIR/.knowledge-map.cache" "$MEMORY_DIR/.knowledge-map.count"
   ```

3. Run the session-start hook to rebuild:
   ```bash
   cd $PWD && bash ~/projects/claude-total-recall/hooks/session-start.sh 2>/dev/null
   ```

4. Print confirmation:
   - Number of files indexed
   - Cache file path
   - "Knowledge map rebuilt. New sessions will use the updated index."

5. If in an active session, note that the current session still has the old map in context — the updated map will be injected on next session start or compaction.
