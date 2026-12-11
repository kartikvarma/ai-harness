---
name: brainstorming
description: "Use on the harness full tier, during explore and design. Do not use for a trivial or small change. Explores user intent and presents a design for approval."
---

# Brainstorming Ideas Into Designs

Help turn ideas into fully formed designs and specs through natural collaborative dialogue.

Start by understanding the current project context, then ask a few questions to refine the idea. Once you understand what you're building, present the design and get user approval. The harness tier decides whether this skill runs.

<HARD-GATE>
Do NOT invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it. This applies to EVERY project regardless of perceived simplicity.
</HARD-GATE>

**No-person mode** (confirmed in `harness`): do not ask questions or wait for approval. Follow `references/no-person-mode.md` — record each choice under `## Assumptions` in the design.

## Anti-Pattern: "This Is Too Simple To Need A Design"

On the full tier, a short design still needs approval. A trivial change does not enter this skill. A small change uses the short design in `harness`, not this checklist.

## Checklist

You MUST create a task for each of these items and complete them in order:

1. **Explore project context** — check files, docs, recent commits
2. **Ask clarifying questions** — up to three independent questions in one message. One question when the next one depends on the answer. Understand purpose, constraints, and success criteria.
3. **Propose 2-3 approaches** — with trade-offs and your recommendation
4. **Present design** — in sections scaled to their complexity, get user approval after each section
5. **Stop** — do not write a file and do not invoke another skill. The harness orchestrator runs `changes-ledger`, then `vertical-slice` on the full tier.

## Process Flow

```dot
digraph brainstorming {
    "Explore project context" [shape=box];
    "Ask clarifying questions" [shape=box];
    "Propose 2-3 approaches" [shape=box];
    "Present design sections" [shape=box];
    "User approves design?" [shape=diamond];
    "Stop for the harness orchestrator" [shape=doublecircle];

    "Explore project context" -> "Ask clarifying questions";
    "Ask clarifying questions" -> "Propose 2-3 approaches";
    "Propose 2-3 approaches" -> "Present design sections";
    "Present design sections" -> "User approves design?";
    "User approves design?" -> "Present design sections" [label="no, revise"];
    "User approves design?" -> "Stop for the harness orchestrator" [label="yes"];
}
```

**The terminal state is the approved design.** Do not write a file. Do not invoke another skill. The harness orchestrator runs `changes-ledger`, then `vertical-slice` on the full tier.

## The Process

**Understanding the idea:**

- Check out the current project state first (files, docs, recent commits)
- Before asking detailed questions, assess scope: if the request describes multiple independent subsystems (e.g., "build a platform with chat, file storage, billing, and analytics"), flag this immediately. Don't spend questions refining details of a project that needs to be decomposed first.
- If the project is too large for a single spec, help the user decompose into sub-projects: what are the independent pieces, how do they relate, what order should they be built? Then brainstorm the first sub-project through the normal design flow. Each sub-project gets its own spec → plan → implementation cycle.
- For appropriately-scoped projects, ask questions to refine the idea
- Prefer multiple choice questions when possible, but open-ended is fine too
- Ask up to three independent questions in one message. Ask one when the next question depends on the answer.
- Focus on understanding: purpose, constraints, success criteria

**Exploring approaches:**

- Propose 2-3 different approaches with trade-offs
- Present options conversationally with your recommendation and reasoning
- Lead with your recommended option and explain why

**Presenting the design:**

- Once you believe you understand what you're building, present the design
- Scale each section to its complexity: a few sentences if straightforward, up to 200-300 words if nuanced
- Ask after each section whether it looks right so far
- Cover: architecture, components, data flow, error handling, testing
- Be ready to go back and clarify if something doesn't make sense

**Design for isolation and clarity:**

- Break the system into smaller units that each have one clear purpose, communicate through well-defined interfaces, and can be understood and tested independently
- For each unit, you should be able to answer: what does it do, how do you use it, and what does it depend on?
- Can someone understand what a unit does without reading its internals? Can you change the internals without breaking consumers? If not, the boundaries need work.
- Smaller, well-bounded units are also easier for you to work with - you reason better about code you can hold in context at once, and your edits are more reliable when files are focused. When a file grows large, that's often a signal that it's doing too much.

**Working in existing codebases:**

- Explore the current structure before proposing changes. Follow existing patterns.
- Where existing code has problems that affect the work (e.g., a file that's grown too large, unclear boundaries, tangled responsibilities), include targeted improvements as part of the design - the way a good developer improves code they're working in.
- Don't propose unrelated refactoring. Stay focused on what serves the current goal.

## After the Design

Stop when the user approves the design in the conversation. Do not write a file. Do not commit. Do not invoke another skill.

Before you present the design, check it for placeholders, contradictions, and requirements that can be read two ways. Fix those in the design you show. The harness orchestrator writes `changes/<id>/design.md` after this gate.

## Key Principles

- **A few questions at a time** - Up to three when they are independent. One when the next depends on the answer.
- **Multiple choice preferred** - Easier to answer than open-ended when possible
- **YAGNI ruthlessly** - Remove unnecessary features from all designs
- **Explore alternatives** - Always propose 2-3 approaches before settling
- **Incremental validation** - Present design, get approval before moving on
- **Be flexible** - Go back and clarify when something doesn't make sense

Do not offer a visual companion. Ask in the terminal. Do not read `visual-companion.md`.
