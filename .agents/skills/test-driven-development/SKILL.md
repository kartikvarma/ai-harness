---
name: test-driven-development
description: Use when implementing any feature or bugfix, before writing implementation code
---

# Test-Driven Development (TDD)

## Harness testing contract (wins first)

When this pack’s harness is loaded, follow the Testing contract in `implement-slice` before the Iron Law below:

1. Target project names a test command → one failing check per interface, then green. Never invent a runner.
2. No test runner → one runnable self-check for non-trivial logic.
3. Trivial one-liner, pure docs, or config-only → no test.
4. No extra fixtures/factories/per-function suites unless the project already uses them for that kind of change.

If the contract says no check is required, skip the rest of this skill. If it requires a check, use the cycle below for that check only.

## When to use

- **Under the harness:** only when the Testing contract requires a check.
- **Skill used alone:** new features, bug fixes, refactoring, behavior changes. Ask before skipping for throwaway prototypes, generated code, or config files.

## The Iron Law

```
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```

Under the harness, the Testing contract overrides this law when they conflict. When a check is required and you wrote code before the test: delete it and start from the test. Do not keep it as a reference or adapt it.

## Cycle

1. **RED** — write one minimal test for one behavior. Clear name, real code (mocks only if unavoidable).
2. **Verify RED** — run it. It must *fail* (not error), with the expected message, because the feature is missing. Passes? You're testing existing behavior; fix the test. Errors? Fix the error and re-run.
3. **GREEN** — write the simplest code that passes. No extra options, no unrelated refactors.
4. **Verify GREEN** — run it. This test passes, other tests still pass, output has no errors or warnings. Fails? Fix the code, not the test.
5. **REFACTOR** — only while green: remove duplication, improve names. Add no behavior.
6. Repeat for the next behavior.

Bug fix: the RED test reproduces the bug. Never fix a bug without one when a check is required.

## Done when

- Each required check was watched failing for the right reason, then passing
- All tests pass with clean output
- Code is the minimum that passes

## References

- Examples, rationalizations, and when-stuck table: `references/tdd-examples.md`
- Adding mocks or test utilities: `testing-anti-patterns.md`
