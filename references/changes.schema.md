# change.yml schema

Shared work record. Commit it. `scripts/changes.sh` is the only writer of `change.yml`, and only after the design gate. The file starts with `# changes.sh`. Hand-written YAML fails `validate`.

## Locations

- **Single project:** `<repo>/changes/<id>/change.yml` plus `changes/<id>/*.md`
- **Workspace parent:** the full ledger (every slice) at `changes/<id>/change.yml`
- **Member repo:** only slices whose `repo` matches that member, at `<member>/changes/<id>/change.yml`. Same `id`.

## File

```yaml
version: 1
id: add-billing
title: Add billing
kind: feature
status: in_progress
pr_policy: one_slice_one_pr
slices:
  - id: api-invoices
    repo: api
    status: in_progress
    interfaces: [InvoiceService]
    tasks:
      - id: t1
        title: Invoice API contract + tests
        status: done
        path: changes/add-billing/t1-invoice-api.md
```

| Field | Values |
|---|---|
| `kind` | `feature` \| `bug` \| `new-repo` |
| `status` / slice `status` / task `status` | `proposed` \| `in_progress` \| `review` \| `done` \| `blocked` |
| `pr_policy` | `one_slice_one_pr` \| `batched` |
| `slices[].repo` | Member `path` from `workspace.yml`. **Omit** in a single project. |
| `slices[].interfaces` | Names of the contracts this slice owns |
| `tasks[].path` | Repo-relative path to the task markdown |

## Change folder

`changes/<id>/` (same `id` as the yaml):

| File | When |
|---|---|
| `change.yml` | Ledger created at the design gate |
| `design.md` | Design gate passed |
| `plan.md` | Slice/PR-policy gate passed |
| `tN-<slug>.md` | One file per task |

Task markdown: title, acceptance criteria, interfaces, test plan, status. Start from `templates/task.md`.
