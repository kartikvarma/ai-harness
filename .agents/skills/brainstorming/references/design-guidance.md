# Design guidance

Read when shaping the design sections.

## Scope first

If the request describes several independent subsystems (e.g. "a platform with chat, file storage, billing, and analytics"), say so before asking detailed questions. Help split it into sub-projects: the pieces, how they relate, and build order. Brainstorm only the first one; each sub-project gets its own design → plan → implementation cycle.

## Asking questions

- Prefer multiple choice; open-ended is fine when choices don't fit.
- Up to three independent questions per message; one when the next depends on the answer.
- Aim at purpose, constraints, and success criteria.

## Presenting approaches

Lead with the recommended option and why. Give each alternative its main trade-off.

## Design sections

Scale each to its complexity: a few sentences when simple, up to 200–300 words when nuanced. Cover architecture, components, data flow, error handling, and testing. Ask after each section whether it looks right.

## Isolation and clarity

- Split into units with one clear purpose and well-defined interfaces, each understandable and testable alone.
- For each unit, answer: what it does, how it's used, what it depends on.
- If you can't change a unit's internals without breaking its consumers, the boundary needs work.
- Small, focused files are easier to reason about and edit reliably; a file that keeps growing is usually doing too much.

## Existing codebases

- Explore the structure first and follow existing patterns.
- Where existing problems block the work (an oversized file, tangled responsibilities), include a targeted fix in the design.
- No unrelated refactoring.
