#!/bin/sh
# Ledger writer: one parent file, member files, and a refusal for hand edits.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SH=$ROOT/scripts/changes.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

assert() {
  if ! eval "$1"; then
    echo "FAIL: $2" >&2
    echo "  $1" >&2
    exit 1
  fi
  echo "ok: $2"
}

PROJ=$TMP/proj
mkdir -p "$PROJ"
"$SH" --root "$PROJ" init --id add-billing --title "Add billing" --kind feature
assert 'grep -q "^id: add-billing$" "$PROJ/changes/add-billing/change.yml"' "init writes the feature ledger"
assert '! grep -q "^    repo:" "$PROJ/changes/add-billing/change.yml"' "single project omits repo"
assert '[ ! -e "$PROJ/changes/changes.yml" ]' "no top-level changes.yml"
"$SH" --root "$PROJ" add-slice --id add-billing --slice invoices --interface InvoiceService
"$SH" --root "$PROJ" set-slice --id add-billing --slice invoices --status review
assert 'grep -q "^    status: review$" "$PROJ/changes/add-billing/change.yml"' "set-slice updates status"
"$SH" --root "$PROJ" add-task --id add-billing --slice invoices --task t1 --title "Invoice API" --path changes/add-billing/t1-invoice-api.md
"$SH" --root "$PROJ" set-task --id add-billing --slice invoices --task t1 --status done
assert 'grep -q "^        status: done$" "$PROJ/changes/add-billing/change.yml"' "set-task updates status"
if "$SH" --root "$PROJ" add-slice --id add-billing --slice other --repo api; then
  echo "FAIL: single project must reject repo" >&2
  exit 1
fi
echo "ok: single project rejects repo"
if "$SH" --root "$PROJ" set-slice --id add-billing --slice invoices --status nope; then
  echo "FAIL: bad status must fail" >&2
  exit 1
fi
echo "ok: bad status exits non-zero"
assert 'grep -q "^    status: review$" "$PROJ/changes/add-billing/change.yml"' "failed status does not write"

WS=$TMP/ws
mkdir -p "$WS/api" "$WS/web"
cat > "$WS/workspace.yml" <<'EOF'
version: 1
root: /tmp/ws
members:
  - path: api
    role: backend
  - path: web
    role: frontend
EOF
"$SH" --root "$WS" init --id add-billing --title "Add billing" --kind feature
"$SH" --root "$WS" meta --id add-billing --pr-policy one_slice_one_pr
"$SH" --root "$WS" add-slice --id add-billing --slice api-invoices --repo api --interface InvoiceService
assert 'grep -q "^    repo: api$" "$WS/changes/add-billing/change.yml"' "parent keeps the api slice"
assert 'grep -q "^    repo: api$" "$WS/api/changes/add-billing/change.yml"' "api member gets its slice"
assert '[ ! -e "$WS/web/changes/add-billing/change.yml" ]' "web member is absent until it has a slice"
"$SH" --root "$WS" set-slice --id add-billing --slice api-invoices --status done
assert 'grep -q "^    status: done$" "$WS/api/changes/add-billing/change.yml"' "member status matches the parent"
"$SH" --root "$WS" add-slice --id add-billing --slice web-pay --repo web
assert 'grep -q "^    repo: web$" "$WS/web/changes/add-billing/change.yml"' "web member gets its slice"
assert '! grep -q "web-pay" "$WS/api/changes/add-billing/change.yml"' "api member does not gain the web slice"

printf 'version: 1\n' > "$WS/changes/add-billing/change.yml"
if "$SH" --root "$WS" validate --id add-billing; then
  echo "FAIL: hand-broken ledger must fail validate" >&2
  exit 1
fi
echo "ok: validate rejects a hand-broken file"

echo "all ledger checks passed"
