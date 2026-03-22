---
name: total-recall
description: Display the cached knowledge map as a visual tree with last-updated dates
---

# /total-recall

Print the cached knowledge map as a visual tree. This reads the CACHE, not the source files. If the cache doesn't exist, tell the user to run `/total-recall-update`.

## Instructions

1. Run this single bash command to get everything needed:
   ```bash
   PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
   MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
   CACHE="$MEMORY_DIR/.knowledge-map.cache"
   COUNT="$MEMORY_DIR/.knowledge-map.count"
   if [ ! -f "$CACHE" ]; then echo "NO_CACHE"; exit 0; fi
   echo "COUNT:$(cat "$COUNT")"
   echo "CACHE_AGE:$(( ($(date +%s) - $(stat -c '%Y' "$CACHE")) / 60 ))m"
   # Get mtimes for all memory files in one stat call
   for f in "$MEMORY_DIR"/*.md; do
     [ "$(basename "$f")" = "MEMORY.md" ] && continue
     name=$(basename "$f" .md)
     mtime=$(stat -c '%Y' "$f")
     age=$(( ($(date +%s) - mtime) / 86400 ))
     if [ $age -gt 0 ]; then echo "MTIME:$name|${age}d"
     else
       hours=$(( ($(date +%s) - mtime) / 3600 ))
       if [ $hours -gt 0 ]; then echo "MTIME:$name|${hours}h"
       else echo "MTIME:$name|$(( ($(date +%s) - mtime) / 60 ))m"; fi
     fi
   done
   echo "---"
   cat "$CACHE"
   ```

2. If output is `NO_CACHE`: print "No knowledge map cache found. Run `/total-recall-update` to build it." and stop.

3. Parse the output. For each line in the cache (`filename: header1, header2, ...`), match it with the MTIME line for that filename to get the age.

4. Format as a tree. Keep it compact - one line per file, max 60 chars for the header list:
   ```
   MEMORY.md (index)
   ├── colony.md (11d)  Status, Stack, CF Resources, Gotchas
   ├── voice.md (5d)  Architecture, Phase 5, Streaming Pipeline
   └── workflow.md (16d)  Topology, Dependency Graph, Testing

   80 files | cache: 0m old
   ```

5. Do NOT read any memory files. Do NOT use the Read tool. Do NOT use the Explore agent. This is a cache display command, not a research command. One Bash call, then format the output as text.
