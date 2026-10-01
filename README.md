# AI Harness

Agent-agnostic skills, role prompts, and conventions for feature work, bug fixes, and new repos. Works in a single git project or a folder of sibling git repos.

Drop this pack at the project root or at the parent of several repos, then start the agent in that directory. Codex, OpenCode, Grok Build, and Pi read `AGENTS.md` and `.agents/skills/` there. Claude Code needs the extra link in its section below.

Vendored [Superpowers](https://github.com/obra/superpowers) v5.1.0 skills (MIT) live alongside harness-specific skills. See `NOTICE`.

## Install

Copy or clone this repository to:

- a **single-project** root (one `.git`), or
- a **workspace parent** (child directories each have their own `.git`; the parent need not be a git repo)

Start the agent in that directory. Codex, OpenCode, Grok Build, and Pi walk upward from the working directory and stop at a git root, so a session opened inside a child repo does not see a pack that lives in the parent.

If the target already has an `AGENTS.md`, merge `templates/AGENTS.md` into it. Leave the pack's `AGENTS.md` as the only copy when the target has none.

After installing, open a new session and ask for a feature, a bug fix, or a new repo. The `harness` skill is the entry point (`/harness` where the host exposes skill commands).

### Claude Code

Claude Code reads `CLAUDE.md` when both `CLAUDE.md` and `AGENTS.md` exist. This pack's `CLAUDE.md` is a one-line import, `@AGENTS.md`, so the bootstrap is included. If the target already has a `CLAUDE.md`, add `@AGENTS.md` to it. To load both files without the import, set Project instructions in `/config` to `claude-md-and-agents-md` (Claude Code 2.1.277 or later).

Skills load from `.claude/skills/<name>/SKILL.md`. From the pack directory, link each skill once:

```bash
mkdir -p .claude/skills
for d in .agents/skills/*; do
  name=$(basename "$d")
  ln -sfn "../../.agents/skills/$name" ".claude/skills/$name"
done
```

Start with `claude` in the pack directory. `/harness` runs the loop. For every project on this machine, repeat the links under `~/.claude/skills/` and put `@AGENTS.md` in `~/.claude/CLAUDE.md` (with `AGENTS.md` beside it, or an absolute `@/path/to/ai-harness/AGENTS.md`).

Optional reminder: merge `templates/hooks/hooks.json` into `.claude/settings.json`. See `templates/hooks/README.md`.

### Codex

Codex reads `AGENTS.md` from the launch directory up to the git root, and `~/.codex/AGENTS.md` for every repo. Skills come from `.agents/skills/` along that same walk, and from `~/.agents/skills/` for every repo.

```bash
cd /path/to/the/pack
codex
```

Restart Codex after adding the files. Ask for the feature, bug fix, or new repo; Codex selects `harness` from the skill description.

A user-wide install is the skills directory only. Copy or symlink `.agents/skills/*` into `~/.agents/skills/`, and copy the bootstrap to `~/.codex/AGENTS.md` when every repo should follow the loop.

### OpenCode

OpenCode uses `AGENTS.md` as project rules (`CLAUDE.md` is the fallback when `AGENTS.md` is absent). It loads `.agents/skills/<name>/SKILL.md` from the working directory up to the git worktree, and also `~/.agents/skills/` and `~/.config/opencode/skills/`.

```bash
cd /path/to/the/pack
opencode
```

The `skill` tool loads `harness` when the task matches. For every project, symlink `.agents/skills/*` into `~/.agents/skills/` and put the bootstrap in `~/.config/opencode/AGENTS.md`.

### Grok Build

Grok loads `AGENTS.md` and `CLAUDE.md` from the working directory up to the repo root. Project skills in `.agents/skills/` load on the same walk. The first open of a folder asks for trust; `grok --trust` records it. Until the folder is trusted, project skills and project hooks stay unloaded.

```bash
cd /path/to/the/pack
grok
```

`/skills` lists `harness`. `/harness` starts the loop.

To use the skills from any directory, add the pack to `~/.grok/config.toml`:

```toml
[skills]
paths = ["/absolute/path/to/ai-harness/.agents/skills"]
```

That path loads skills only. Copy `AGENTS.md` into the repo, or into `~/.grok/rules/harness.md`, when the bootstrap should apply outside the pack directory.

Optional reminder: copy `templates/hooks/hooks.json` to `.grok/hooks/session-start.json`.

### Pi

Pi (the `pi` coding agent) reads `AGENTS.md` walking up from the working directory. It loads skills from `.agents/skills/` on that walk, from `.pi/skills/`, and globally from `~/.agents/skills/` and `~/.pi/agent/skills/`.

```bash
cd /path/to/the/pack
pi
```

Invoke `/skill:harness`, or ask for a feature, bug fix, or new repo and let Pi load the skill. For every project, symlink `.agents/skills/*` into `~/.agents/skills/` and copy the bootstrap to `~/.pi/agent/AGENTS.md`.

## Loop

```
detect workspace/project
explore → GATE
design → GATE          # no implementation files before this
write changes/ ledger
plan vertical slices + PR policy → GATE
for each slice:
    ponytail ladder, then interface + smallest check, then implementation
    keep the build green; ~5–6 files per commit
    review: business + OWASP web/API + docs + ponytail-review → GATE
finish
```

Work items are files only: `changes/changes.yml` and `changes/<id>/*.md`. No Linear/Jira/GitHub issue APIs in v1.

## Workspace vs project

| | How it is detected | Local file | Shared ledger |
|---|---|---|---|
| **Workspace** | ≥2 immediate child dirs contain `.git` | gitignored `workspace.yml` (members + roles) | `changes/` at the parent **and** in each touched repo |
| **Single project** | one `.git`, no such siblings | none | `changes/` in the project |

`workspace.yml` is harness memory. Do not commit it. `changes/` is the team record. Commit it.

## Layout

```
AGENTS.md                 bootstrap
.agents/skills/           harness + Superpowers + Ponytail skills
agents/                   explorer, designer, implementer, reviewer, security-auditor
references/               schemas and OWASP checklists
templates/                copy-paste starters, optional hooks
```

## Fixture check (detect-workspace)

```bash
tmp=$(mktemp -d)
mkdir "$tmp/api" "$tmp/web"
git -C "$tmp/api" init
git -C "$tmp/web" init
# From $tmp, an agent following detect-workspace must write $tmp/workspace.yml
# listing api and web, and must not git-add it.
```

## v1 non-goals

- Host plugins (Claude marketplace, Grok plugin, Cursor, Codex) and Grok `.rhai` workflows
- Linear, Jira, GitHub issue sync
- Auto-merging PRs
