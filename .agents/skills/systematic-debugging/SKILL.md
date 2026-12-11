---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

# Systematic Debugging

## The Iron Law

```
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

Finish Phase 1 before proposing any fix.

## When to use

Any test failure, bug, unexpected behavior, performance problem, build or integration failure — especially under time pressure, when a quick fix looks obvious, or after a fix already failed. Simple-looking issues still go through the phases; they just go fast.

## Phases

Complete each phase before the next.

### 1. Root cause

1. Read the full error and stack trace: line numbers, paths, codes.
2. Reproduce it reliably. If you can't, gather more data; don't guess.
3. Check recent changes: diffs, commits, dependencies, config, environment.
4. Multi-component system: log what enters and leaves each boundary, run once, and find the layer where it breaks before investigating that layer.
5. Error deep in the stack: trace the bad value back to where it originates and fix there (`root-cause-tracing.md`).

### 2. Pattern

1. Find similar working code in the same codebase.
2. If following a reference implementation, read all of it.
3. List every difference between working and broken, however small.
4. Note the dependencies, config, and assumptions involved.

### 3. Hypothesis

1. Write one hypothesis: "X is the cause because Y."
2. Test it with the smallest change, one variable at a time.
3. Worked → Phase 4. Didn't → new hypothesis; don't stack fixes.
4. Don't understand something? Say so and research or ask.

### 4. Fix

1. Write a failing reproduction first (per the harness Testing contract when the harness is loaded; `test-driven-development` for the cycle).
2. Make one change that addresses the root cause. No "while I'm here" edits.
3. Verify: the reproduction passes, other tests pass, the issue is gone.
4. Fix didn't work: fewer than 3 attempts → back to Phase 1 with the new information. **3 or more → stop and question the architecture** (each fix reveals new coupling elsewhere, or needs a big refactor). Discuss with the user before attempt 4.

## No root cause found

If the issue is truly environmental, timing-dependent, or external: document what you checked, add handling (retry, timeout, clear error), and add logging. Most "no root cause" cases are incomplete investigation, so be sure first.

## Done when

- Root cause stated with evidence
- Failing reproduction now passes, other tests pass
- One focused fix, verified (`verification-before-completion` before claiming success)

## References

- Instrumentation example, red flags, rationalizations: `references/debugging-examples.md`
- `root-cause-tracing.md` — trace backward through the call stack
- `defense-in-depth.md` — validate at several layers after the fix
- `condition-based-waiting.md` — replace sleeps with condition polling
