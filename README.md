# AI Harness

Agent-agnostic skills, role prompts, and conventions for feature work, bug fixes, and new repos. Works in a single git project or a folder of sibling git repos.

Vendored [Superpowers](https://github.com/obra/superpowers) v5.1.0 skills (MIT) live alongside harness-specific skills. See `NOTICE`.

## Install

From a checkout of this repo:

```bash
./install.sh            # this machine, every supported host
./install.sh update     # refresh an existing install from this checkout
./install.sh --update   # same as update
./install.sh uninstall  # remove the copy and the marked instruction blocks
./install.sh project [dir]   # copy into one repository so a team can commit it
```

The installer copies files. It does not create symlinks, and it does not put the pack inside each project. `git pull` in the checkout does nothing to an existing install until `./install.sh update` from that checkout. From `~/.ai-harness`, `update` uses the recorded checkout, or the latest commit on `ORIGIN` when that checkout is gone.

Restart the host after install. Ask for a feature, a bug fix, or a new repo. The `harness` skill is the entry point (`/harness` where the host exposes skill commands).

| What | Where |
|---|---|
| Pack home (`AGENTS.md`, `agents/`, `references/`, `templates/`) | `~/.ai-harness/` |
| Skills for Codex, OpenCode, Grok Build, and Pi | `~/.agents/skills/<name>/` |
| Skills for Claude Code | `~/.claude/skills/<name>/` |
| Codex instructions | marked block in `~/.codex/AGENTS.md` |
| OpenCode instructions | marked block in `~/.config/opencode/AGENTS.md` |
| Pi instructions | marked block in `~/.pi/agent/AGENTS.md` |
| Grok Build instructions | `~/.grok/rules/ai-harness.md` |
| Claude Code instructions | marked block in `~/.claude/CLAUDE.md` |

Each instruction block names the harness home. When a skill mentions `agents/`, `references/`, or `templates/`, read those paths under that home. `changes/` and `workspace.yml` still belong to the project being edited.

The installer will not replace a skill directory it did not create. If a name such as `brainstorming` or `ponytail` is already in the skill folder, the run stops and lists it. Move that copy aside and run the installer again.

`./install.sh project` copies `agents/`, `references/`, `templates/`, and `.agents/` into the given directory, copies each skill into `.claude/skills/<name>/` as real files, and appends `templates/AGENTS.md` to an existing `AGENTS.md` when that file has no `ai-harness` marker. It does not commit. Codex, OpenCode, Grok, and Pi then see the pack because they walk up to the repo. Start them in that repo, or in its parent when the parent is the checkout that holds the pack.

Optional SessionStart reminder: `templates/hooks/README.md`. The install works without it.

## Loop

```
name a tier → GATE
trivial: edit, then one ponytail-review
small:   one short design → GATE
         changes/<id>/design.md and one slice
         implement, then one review → GATE
full:    detect workspace/project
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

Work items are files only: `changes/<id>/change.yml` and `changes/<id>/*.md`. No Linear/Jira/GitHub issue APIs in v1.

**No-person mode:** ask for it and the agent sends one confirmation listing the tier, every step that will run, the default that replaces each gate, and when it will stop and ask. After your yes, it runs to an open PR without waiting. It never merges, discards, or force-pushes. Details: `references/no-person-mode.md`.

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
