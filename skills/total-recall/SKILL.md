---
name: total-recall
description: Display the memory file knowledge map as a tree with topics, summaries, and last-updated dates
---

# /total-recall

Print the project's memory file index as a visual tree.

## Instructions

1. Find the auto-memory directory for this project:
   ```bash
   PROJECT_HASH=$(echo -n "$PWD" | tr '/' '-')
   MEMORY_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
   ```

2. For each `.md` file in the directory (skip MEMORY.md):
   - Get the filename (without .md)
   - Get the file's last modified date: `stat -c '%Y' "$file"` → format as relative ("2d ago", "5h ago")
   - Read the first `## ` header as the primary topic
   - Read the frontmatter `description:` field if present (first 80 chars)
   - If no description, use the first non-empty, non-header, non-frontmatter line (first 80 chars)

3. Print as a tree:

```
MEMORY.md (index)
├── acp-spec.md (2d ago)
│   ACP spec - parser, renderer, variables, types
│   Sections: Versions, Spec Format, Key Files, Variable Resolution
├── colony.md (5h ago)
│   Colony DO, storage, guard chain, MCP
│   Sections: Status, Stack, Cloudflare Resources, Critical Gotchas
├── voice.md (1d ago)
│   Voice system - Colony pipeline, streaming, scaling
│   Sections: Architecture, Phase 5, Phase 5b, Product Vision
└── ... (N total files)
```

4. At the bottom, print:
   - Total file count
   - Cache status (fresh/stale + path)
   - Total estimated tokens if all files were loaded

5. Use the Read tool to read the files, not bash cat/head. Format the output with proper tree characters (├── │ └──). Keep descriptions to one line max.
