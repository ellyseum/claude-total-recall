# claude-total-recall

[![quality](https://github.com/ellyseum/claude-total-recall/actions/workflows/quality.yml/badge.svg)](https://github.com/ellyseum/claude-total-recall/actions/workflows/quality.yml) [![license](https://img.shields.io/github/license/ellyseum/claude-total-recall)](LICENSE)

A Claude Code plugin that scans a project's memory files at session start and injects a map of the `##` headers in each file, so Claude knows what every memory file covers before it reads any of them.

## The Problem

Claude Code loads `MEMORY.md` (the index) but not the 80+ memory files it points to. The index says `voice.md` exists but doesn't say it contains "Deepgram endpointing config" or "ElevenLabs v3 audio tags." So when you ask about voice latency, Claude doesn't know to read `voice.md` first - it guesses or greps the codebase.

## The Fix

A SessionStart hook extracts `##` headers from every memory file and injects them as context. Now Claude sees:

```
voice: Package Status, Architecture, Phase 5: Colony Voice Integration, Phase 5b: WS Streaming Pipeline...
honeycomb: What It Is, Architecture, Event Schema, Routing Mechanics, Competitive Position...
```

When you mention "event routing," Claude immediately knows to `Read honeycomb.md`. No guessing, no grep.

## Install

Requires `bash`, `node` and `jq` on the PATH.

```bash
claude plugin marketplace add ellyseum/claude-total-recall
claude plugin install claude-total-recall@ellyseum-claude-total-recall
```

## How It Works

1. **SessionStart** fires on startup, resume and compaction.
2. The hook locates the project's auto-memory directory, `~/.claude/projects/<working directory with / replaced by ->/memory/`.
3. It extracts up to eight `##` headers from each `*.md` file in that directory (`MEMORY.md` excluded).
4. It caches the result in that directory as `.knowledge-map.cache`.
5. It injects the map as `additionalContext`, so Claude sees it immediately.

On first run it also prepends a one-line pointer to `MEMORY.md` telling Claude to consult the injected map.

## Skills

| Skill | What it does |
|---|---|
| `total-recall` | Displays the knowledge map as a tree |
| `total-recall-update` | Rebuilds the knowledge map cache |
| `total-recall-load` | Loads every memory file into context, for planning sessions |

## Cost

About 3,500 tokens per session for 80 files, 0.35% of a 1M-token context window. The tradeoff is slightly less context space for better file selection when memory matters.

## Cache

The cache rebuilds when any memory file is newer than it. A first run scans every file (about 200 ms for 80 files); cached runs read one file (about 1 ms).

## Works With

[claude-brain-surgery](https://github.com/ellyseum/claude-brain-surgery): when the auto-memory directory is a symlink to `.context/memory/`, the hook follows it.

---

By [ellyseum](https://github.com/ellyseum). This repository does not accept outside contributions; issues are welcome.
