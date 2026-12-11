---
name: brainstorming
description: "Use on the harness full tier, during explore and design. Do not use for a trivial or small change. Explores user intent and presents a design for approval."
---

# Brainstorming Ideas Into Designs

Turn an idea into an approved design through short dialogue. The harness tier decides whether this skill runs: full tier only. A small change uses the short design in `harness`; a trivial change has no design.

<HARD-GATE>
Do NOT invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it. This applies to EVERY project regardless of perceived simplicity.
</HARD-GATE>

**No-person mode** (confirmed in `harness`): do not ask questions or wait for approval. Follow `references/no-person-mode.md` under the harness home — record each choice under `## Assumptions` in the design.

## Steps

Track each as a task and do them in order.

1. **Explore context** — files, docs, recent commits. If the request spans several independent subsystems, flag it and split it before asking detailed questions; brainstorm the first piece only.
2. **Ask clarifying questions** — up to three independent questions in one message (one when the next depends on the answer). Prefer multiple choice. Aim at purpose, constraints, success criteria.
3. **Propose 2–3 approaches** — trade-offs for each, lead with your recommendation and why.
4. **Present the design in sections**, sized to complexity, and ask after each whether it looks right. Cover architecture, components, data flow, error handling, testing. Use small units with clear interfaces; follow existing patterns; include only refactors the work needs. YAGNI.
5. **Self-check before presenting** — no placeholders, contradictions, or requirements that read two ways.
6. **Stop at approval.** Do not write a file, commit, or invoke another skill. The harness orchestrator writes `changes/<id>/design.md`, then runs `changes-ledger` and `vertical-slice`.

Revise and re-present a section when the user pushes back.

Do not offer a visual companion. Ask in the terminal. Do not read `visual-companion.md`.

Longer guidance on scoping, questions, and unit boundaries: `references/design-guidance.md`.
