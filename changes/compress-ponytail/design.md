# Design: compress ponytail hot path

## Problem

`ponytail/SKILL.md` is ~1.7k tokens on every coding turn. The ladder and exceptions are the quality lever; intensity examples and hardware asides are not.

## Solution

1. Keep in `SKILL.md`: persistence, ladder, short rules, output pattern, intensity table (no examples), When NOT to be lazy, Testing contract pointer, boundaries.
2. Move intensity examples and hardware aside to `references/ponytail-examples.md`; link from SKILL.md.
3. Tighten prose without dropping a ladder rung or a hard exception.

## Acceptance criteria

- [x] `ponytail/SKILL.md` still has all 7 ladder rungs and When NOT to be lazy
- [x] Intensity examples and hardware paragraph live only under `references/`
- [x] File is materially shorter than before (~half or better by bytes)
- [x] Pack tests still pass

## Slice

`compress-ponytail` — skill trim. `pr_policy: one_slice_one_pr`.
