# Design: shorten vendored harness skills

Linear: KOH-4

## Problem

Seven vendored Superpowers skills total ~53KB (~13k tokens). Most of it is persuasion (Iron Law essays, rationalization tables, flow diagrams, repeated examples) that changes tone, not behavior.

## Solution

For each skill, keep in `SKILL.md`: frontmatter, harness overrides, when to use, numbered steps, gates, done-when, and pointers to companion files. Move examples, rationalization tables, and red-flag lists to `<skill>/references/<name>.md`, read only on demand. Existing companion files stay where they are.

## Acceptance criteria (per slice)

- `SKILL.md` is roughly 60–70% smaller
- Every procedural step, gate, harness override (testing contract, no-person default), and safety rule (e.g. typed "discard" confirmation) is kept
- Moved material is under that skill's `references/`, and `SKILL.md` links to it
- `tests/changes_test.sh` and `tests/install_test.sh` pass
