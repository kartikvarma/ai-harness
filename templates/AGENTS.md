# Harness

This project uses AI Harness. Before a new feature, bug fix, or new repo:

1. Read `.agents/skills/using-superpowers/SKILL.md` (check skills before acting).
2. Read `.agents/skills/harness/SKILL.md` and follow it.

Pack-relative paths (`agents/`, `references/`, `templates/`) resolve from the harness home. In a project install, that home is the directory that contains `AGENTS.md`. In a user install, it is the absolute path named in the host instruction block.

If those skill paths are missing, run `./install.sh` from an ai-harness checkout.
