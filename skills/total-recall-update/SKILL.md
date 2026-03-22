---
name: total-recall-update
description: Force rebuild the total-recall knowledge map cache
---

# /total-recall-update

Force rebuild the knowledge map cache and confirm it worked.

## Instructions

1. Delete the cache and rebuild in one command:
   ```bash
   PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
   MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
   rm -f "$MEMORY_DIR/.knowledge-map.cache" "$MEMORY_DIR/.knowledge-map.count"
   cd "$PWD" && bash ~/projects/claude-total-recall/hooks/session-start.sh 2>/dev/null | node -e "process.stdin.resume();let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const j=JSON.parse(d);const c=j.hookSpecificOutput.additionalContext;const lines=c.split('\n').filter(l=>l.includes(':')).length;console.log('Rebuilt: '+lines+' files indexed');console.log('Cache: '+require('path').resolve('$MEMORY_DIR','.knowledge-map.cache'))})"
   ```

2. Print: "Knowledge map rebuilt. Current session still has the old map - new sessions will use the updated index."

3. Do NOT read files, explore, or do anything else. One Bash command, confirm, done.
