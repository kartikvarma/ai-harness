# Optional SessionStart hook

The JSON matches Claude Code's `hooks` settings and Grok's hook files. The pack works without it. `AGENTS.md` is the real bootstrap.

- **Claude Code:** merge the `hooks` object into the project `.claude/settings.json` (or `.claude/settings.local.json`).
- **Grok Build:** copy this file to `<project>/.grok/hooks/session-start.json`, or to `~/.grok/hooks/session-start.json` for every project. Trust the folder (`grok --trust` or `/hooks-trust`) before project hooks run.
- **Codex, OpenCode, Pi:** skip this file. Those hosts take the loop from `AGENTS.md` and `.agents/skills/`.
