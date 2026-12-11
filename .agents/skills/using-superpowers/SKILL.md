---
name: using-superpowers
description: Use when a harness skill names a Superpowers skill, or when mapping Claude Code tool names on another host. For a feature, a bug, or a new repo, read harness/SKILL.md first.
---

# Using Superpowers

Load a skill only when the dispatch table names it, the active parent skill names it as required, or the user names it. Do not fish for skills.

For a feature, a bug, or a new repo, read `harness/SKILL.md` and follow it. That instruction overrides the rest of this file when they conflict. `AGENTS.md` wins over this skill when they conflict.

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, skip this skill.
</SUBAGENT-STOP>

## Dispatch

| Request | Load |
|---|---|
| New feature, bug fix, new repo, or `/harness` | `harness` only. Then load skills that file names. |
| What / how / explain / `/explain-it` | `explain-it` only. Do not start the feature loop. |
| Coding inside an approved harness slice | `ponytail` (default **full**), plus sub-skills the active parent names (`implement-slice`, `test-driven-development`, `review-slice`, …). |
| User names a skill | That skill. |
| Otherwise | No skill load. Answer or edit without speculative invokes. |

## Instruction priority

1. User's explicit instructions
2. `AGENTS.md` / project `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`
3. Skills
4. Host default system prompt

## How to access skills

**Claude Code:** `Skill` tool — follow the loaded content; do not Read the skill file.
**Copilot CLI:** `skill` tool (same idea).
**Gemini CLI:** `activate_skill`.
**Hosts without a Skill tool:** Read `.agents/skills/<name>/SKILL.md` and follow it.

## Platform adaptation

Skills use Claude Code tool names. Map them with `references/copilot-tools.md`, `references/codex-tools.md`, or `references/gemini-tools.md` under this skill when needed.
