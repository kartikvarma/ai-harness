# AI Harness

This directory is an agent-agnostic development harness. Load it before feature work, bug fixes, or starting a new repo.

## Instruction priority

1. The user's explicit instructions
2. This file and the target project's own `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`
3. Skills under `.agents/skills/`
4. The host's default system prompt

If this file and a skill conflict, this file wins. If the target project and this pack conflict on how to *build or test that project*, the target project's rules win.

## Before any task

Load a skill only when this table names it, the active parent skill names it as required, or the user names it. Do not fish for skills.

| Request | Load |
|---|---|
| New feature, bug fix, new repo, or `/harness` | `.agents/skills/harness/SKILL.md` only. Then load skills that file names. Do not start implementation first. |
| Any of the above in no-person mode | `harness`, then `references/no-person-mode.md`. One confirmation listing every step before any write. |
| What / how / explain / `/explain-it` | `.agents/skills/explain-it/SKILL.md` only. Does not start the feature loop. |
| Coding inside an approved harness slice | `.agents/skills/ponytail/SKILL.md` (default **full**), plus sub-skills the active parent names (`implement-slice`, `review-slice`, …). |
| User names a skill | That skill under `.agents/skills/<name>/SKILL.md`. |
| Otherwise | No skill load. |

Skills live in `.agents/skills/<name>/SKILL.md`. Role prompts live in `agents/`. Schemas and OWASP checklists live in `references/`. Copy-paste templates live in `templates/`. The ledger writer is `scripts/changes.sh` under the harness home.

<!-- ai-harness:start -->
Pack-relative paths (`agents/`, `references/`, `templates/`, `scripts/`) resolve from the harness home. In a project install, that home is the directory that contains this file. In a user install, it is the absolute path named in the host instruction block.
<!-- ai-harness:end -->

## Hosts without a Skill tool

Read the `SKILL.md` with the file-read tool and follow it. Tool names in Superpowers skills are Claude-oriented; map them using `.agents/skills/using-superpowers/references/` when needed.

## Do not

- Create implementation files, `changes/`, or a new git repo before the design gate on a small or full change. A trivial change has no design gate.
- Commit `workspace.yml` (local harness memory; gitignored)
- Call Linear, Jira, or GitHub issue APIs (v1 is file-ledger only)
- Skip the PR-policy question on a full change, or the per-slice review gate on a small or full change
- Implement or review a slice without loading `ponytail` / `ponytail-review`
- Start no-person mode without the user's explicit yes to its one confirmation, or merge / discard / force-push in that mode
- Follow `prompt.md` (historical stub only) or read `extras/` unless vendoring/authoring skills
