# workspace.yml schema

Local harness memory at the **workspace parent**. Gitignored. Never commit.

Written by `detect-workspace` on first analysis. Refresh membership when child repos appear or disappear; do not change existing `role` values without asking.

```yaml
version: 1
root: /absolute/path/to/parent
members:
  - path: api          # relative to root; directory contains .git
    role: backend      # short label: backend | frontend | mobile | lib | unknown | custom
  - path: web
    role: frontend
```

| Field | Required | Notes |
|---|---|---|
| `version` | yes | `1` |
| `root` | yes | Absolute path of the parent |
| `members` | yes | ≥2 entries for a workspace |
| `members[].path` | yes | Relative path, no trailing slash |
| `members[].role` | yes | If unknown, set `unknown` and ask |

Single-project trees do not get this file.
