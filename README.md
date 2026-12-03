# TOC Full Auto

## Quick Run (One-Liner)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Top76/toc-auto-quest/main/loader.lua"))()
```

To start paused (GUI visible, `autoQuest = false`):

```lua
getgenv().__TocStartPaused = true
loadstring(game:HttpGet("https://raw.githubusercontent.com/Top76/toc-auto-quest/main/loader.lua"))()
```

## Development Workflow

1. Edit `auto_quest.lua` (master script).
2. Rebuild and validate all 6 chunks (+ `toc_all.lua`):

```bash
python split_toc.py
python check_chunks.py
```

3. Commit & push changes; re-running the one-liner in Roblox pulls the latest version automatically.
