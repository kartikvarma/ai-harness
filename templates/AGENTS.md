# Harness

This project uses AI Harness. Load a skill only when the dispatch below names it, the active parent skill names it, or the user names it. Do not fish for skills.

1. New feature, bug fix, new repo, or `/harness` → read `.agents/skills/harness/SKILL.md` and follow it.
2. Explain / `/explain-it` → `.agents/skills/explain-it/SKILL.md` only.

Pack-relative paths (`agents/`, `references/`, `templates/`, `scripts/`) resolve from the harness home. In a project install, that home is the directory that contains `AGENTS.md`. In a user install, it is the absolute path named in the host instruction block.

If those skill paths are missing, run `./install.sh` from an ai-harness checkout.
