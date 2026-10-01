# Vertical slicing

A slice is a thin end-to-end piece of user-visible (or API-visible) behavior, not a horizontal layer (all models, then all APIs, then all UI).

## Single project

Split inside the repo. Each slice still has an interface, tests against that interface, then one implementation. Example: “create invoice” (API + persistence + the UI that calls it), then “void invoice”.

## Workspace

Split **across repos** when the behavior crosses them. One slice may touch more than one member, but prefer one primary repo per slice plus an explicit contract the others consume.

Example:

1. `api-invoices` — invoice API contract + tests + implementation (`repo: api`)
2. `web-invoices` — UI that calls that API (`repo: web`), blocked until the contract exists

Do not ship a UI slice that depends on an unpublished API shape. Put the contract in the earlier slice.

## Rules

- Name the **interfaces** each slice owns before implementation
- A slice must be demonstrable (test or UI) without the next slice
- If a slice would exceed ~5–6 files per commit, split it or ask
- `pr_policy` (asked once per change): `one_slice_one_pr` or `batched`
