# Design: hard skill dispatch table

## Problem

`using-superpowers` tells agents to invoke any skill with a "1% chance" it might apply. That causes skill thrash, token waste, and inconsistent behavior across models. AGENTS.md already routes feature/bug/new-repo to `harness`, but the Superpowers entry skill still overrides with speculative fishing.

## Solution

1. Replace the "1% chance" rule and red-flag fishing table in `.agents/skills/using-superpowers/SKILL.md` with a hard dispatch table.
2. Mirror that table in `AGENTS.md` under "Before any task" so hosts that only load AGENTS still get the same routing.
3. Keep host skill-tool access notes and Claude tool-map pointers; drop EnterPlanMode digraph and persuasion tables.
4. Rule: load a skill only when (a) the dispatch table names it, (b) the active parent skill names it as required, or (c) the user names it.

## Acceptance criteria

- [x] No "1% chance" / speculative skill-invoke language remains in `using-superpowers/SKILL.md` or `AGENTS.md`
- [x] Both files state the same dispatch: feature|bug|new-repo|/harness → harness; explain|/explain-it → explain-it; coding under harness → ponytail (and parent-named sub-skills); otherwise do not fish for skills
- [x] Subagent stop and host skill-tool mapping still present in `using-superpowers`
- [x] `using-superpowers` description still points feature/bug/new-repo to harness first

## Slice

`skill-dispatch-table` — wording in AGENTS.md + using-superpowers/SKILL.md. `pr_policy: one_slice_one_pr`.
