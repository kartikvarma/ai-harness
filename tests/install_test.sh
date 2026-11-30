#!/bin/sh
# Runs install.sh against a temporary HOME and a temporary checkout.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

SRC=$TMP/src
mkdir -p "$SRC"
cp "$ROOT/install.sh" "$SRC/install.sh"
chmod +x "$SRC/install.sh"
cp "$ROOT/AGENTS.md" "$ROOT/CLAUDE.md" "$ROOT/GEMINI.md" "$ROOT/LICENSE" "$ROOT/NOTICE" "$ROOT/README.md" "$ROOT/prompt.md" "$SRC/"
cp -R "$ROOT/agents" "$ROOT/references" "$ROOT/templates" "$ROOT/.agents" "$ROOT/scripts" "$SRC/"
git -C "$SRC" init -q
git -C "$SRC" add -A
git -C "$SRC" -c user.email=test@example.com -c user.name=test commit -q -m init

assert() {
  if ! eval "$1"; then
    echo "FAIL: $2" >&2
    echo "  $1" >&2
    exit 1
  fi
  echo "ok: $2"
}

not_link() {
  [ -f "$1" ] && [ ! -L "$1" ]
}

HOME_A=$TMP/home-a
mkdir -p "$HOME_A"
printf 'keep me\n' > "$HOME_A/.codex-placeholder"
mkdir -p "$HOME_A/.codex"
printf 'keep me\n' > "$HOME_A/.codex/AGENTS.md"

HOME="$HOME_A" "$SRC/install.sh"
HOME="$HOME_A" "$SRC/install.sh"

assert '[ "$(cat "$HOME_A/.ai-harness/VERSION")" = "$(git -C "$SRC" rev-parse HEAD)" ]' "VERSION is the source commit"
assert 'not_link "$HOME_A/.ai-harness/agents/explorer.md"' "pack home file is a real file"
assert '[ -x "$HOME_A/.ai-harness/scripts/changes.sh" ]' "user install copies executable scripts/changes.sh"
assert 'not_link "$HOME_A/.ai-harness/scripts/changes.sh"' "installed changes.sh is a real file"
assert 'grep -q "templates/, or scripts/" "$HOME_A/.codex/AGENTS.md"' "codex block names scripts under the home"
assert 'not_link "$HOME_A/.agents/skills/harness/SKILL.md"' "shared skill is a real file"
assert 'not_link "$HOME_A/.claude/skills/harness/SKILL.md"' "claude skill is a real file"
assert '[ -f "$HOME_A/.agents/skills/harness/.ai-harness-managed" ]' "shared skill is marked managed"
assert '[ -f "$HOME_A/.claude/skills/harness/.ai-harness-managed" ]' "claude skill is marked managed"
assert 'grep -q "Harness home: $HOME_A/.ai-harness" "$HOME_A/.codex/AGENTS.md"' "codex block names the home"
assert 'grep -q "Harness home: $HOME_A/.ai-harness" "$HOME_A/.config/opencode/AGENTS.md"' "opencode block names the home"
assert 'grep -q "Harness home: $HOME_A/.ai-harness" "$HOME_A/.pi/agent/AGENTS.md"' "pi block names the home"
assert 'grep -q "Harness home: $HOME_A/.ai-harness" "$HOME_A/.grok/rules/ai-harness.md"' "grok block names the home"
assert 'grep -q "Harness home: $HOME_A/.ai-harness" "$HOME_A/.claude/CLAUDE.md"' "claude block names the home"
assert '[ "$(grep -c "^keep me$" "$HOME_A/.codex/AGENTS.md")" = 1 ]' "existing codex line survives a second install"
assert '[ "$(grep -c "ai-harness:start" "$HOME_A/.codex/AGENTS.md")" = 1 ]' "codex block is not duplicated"
assert '! find "$HOME_A/.ai-harness" "$HOME_A/.agents/skills" "$HOME_A/.claude/skills" -type l | grep -q .' "install contains no symlinks"

# A one-line source change is copied by --update from this checkout.
printf '\nponytail-update-marker\n' >> "$SRC/.agents/skills/harness/SKILL.md"
HOME="$HOME_A" "$SRC/install.sh" --update
assert 'grep -q ponytail-update-marker "$HOME_A/.agents/skills/harness/SKILL.md"' "update refreshes the installed skill"
assert 'grep -q ponytail-update-marker "$HOME_A/.claude/skills/harness/SKILL.md"' "update refreshes the claude skill"

# The installed script has no newer checkout, so it follows ORIGIN's latest commit.
git -C "$SRC" add -A
git -C "$SRC" -c user.email=test@example.com -c user.name=test commit -q -m marker
rm -f "$HOME_A/.ai-harness/SOURCE"
printf '%s\n' "$SRC" > "$HOME_A/.ai-harness/ORIGIN"
HOME="$HOME_A" "$HOME_A/.ai-harness/install.sh" update
assert 'grep -q ponytail-update-marker "$HOME_A/.agents/skills/harness/SKILL.md"' "update from ORIGIN installs the latest commit"
assert '[ "$(cat "$HOME_A/.ai-harness/VERSION")" = "$(git -C "$SRC" rev-parse HEAD)" ]' "VERSION follows the ORIGIN commit"

rm -f "$HOME_A/.ai-harness/SOURCE" "$HOME_A/.ai-harness/ORIGIN"
if HOME="$HOME_A" "$HOME_A/.ai-harness/install.sh" update; then
  echo "FAIL: update without SOURCE or ORIGIN should stop" >&2
  exit 1
fi
assert '[ -d "$HOME_A/.ai-harness" ]' "failed update leaves the install in place"
echo "ok: update without SOURCE or ORIGIN stops"

HOME="$HOME_A" "$SRC/install.sh" uninstall
assert '[ ! -d "$HOME_A/.ai-harness" ]' "uninstall removes the pack home"
if HOME="$HOME_A" "$SRC/install.sh" --update; then
  echo "FAIL: update with no install should stop" >&2
  exit 1
fi
echo "ok: update with no install stops"
assert '[ ! -e "$HOME_A/.agents/skills/harness" ]' "uninstall removes managed skills"
assert 'grep -q "^keep me$" "$HOME_A/.codex/AGENTS.md"' "uninstall leaves foreign instruction text"
assert '! grep -q "ai-harness:start" "$HOME_A/.codex/AGENTS.md"' "uninstall removes the marked block"

HOME_B=$TMP/home-b
mkdir -p "$HOME_B/.agents/skills/harness"
printf 'foreign\n' > "$HOME_B/.agents/skills/harness/SKILL.md"
if HOME="$HOME_B" "$SRC/install.sh"; then
  echo "FAIL: unmanaged skill should stop the install" >&2
  exit 1
fi
assert '[ ! -d "$HOME_B/.ai-harness" ]' "collision leaves the home uncreated"
assert 'grep -q foreign "$HOME_B/.agents/skills/harness/SKILL.md"' "collision leaves the foreign skill in place"

PROJ=$TMP/project
mkdir -p "$PROJ"
printf 'project rules\n' > "$PROJ/AGENTS.md"
HOME="$HOME_A" "$SRC/install.sh" project "$PROJ"
assert 'not_link "$PROJ/agents/explorer.md"' "project copy is a real file"
assert 'not_link "$PROJ/.claude/skills/harness/SKILL.md"' "project claude skill is a real file"
assert '[ -x "$PROJ/scripts/changes.sh" ]' "project install copies executable scripts/changes.sh"
assert 'not_link "$PROJ/scripts/changes.sh"' "project changes.sh is a real file"
assert 'grep -q "^project rules$" "$PROJ/AGENTS.md"' "project AGENTS.md keeps its own text"
assert 'grep -q "ai-harness:start" "$PROJ/AGENTS.md"' "project AGENTS.md gains the marker"
HOME="$HOME_A" "$SRC/install.sh" project "$PROJ"
assert '[ "$(grep -c "ai-harness:start" "$PROJ/AGENTS.md")" = 1 ]' "second project install does not duplicate the marker"

BAD=$TMP/notgit
mkdir -p "$BAD/home"
cp -R "$SRC" "$BAD/pack"
rm -rf "$BAD/pack/.git"
if HOME="$BAD/home" "$BAD/pack/install.sh"; then
  echo "FAIL: non-git source should stop the install" >&2
  exit 1
fi
assert '[ ! -d "$BAD/home/.ai-harness" ]' "non-git source writes nothing"
echo "ok: non-git source is refused"

echo "all install checks passed"
