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
cp -R "$ROOT/agents" "$ROOT/references" "$ROOT/templates" "$ROOT/.agents" "$SRC/"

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

assert 'not_link "$HOME_A/.ai-harness/agents/explorer.md"' "pack home file is a real file"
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

# A one-line source change is copied by update.
printf '\nponytail-update-marker\n' >> "$SRC/.agents/skills/harness/SKILL.md"
HOME="$HOME_A" "$SRC/install.sh" update
assert 'grep -q ponytail-update-marker "$HOME_A/.agents/skills/harness/SKILL.md"' "update refreshes the installed skill"
assert 'grep -q ponytail-update-marker "$HOME_A/.claude/skills/harness/SKILL.md"' "update refreshes the claude skill"

HOME="$HOME_A" "$SRC/install.sh" uninstall
assert '[ ! -d "$HOME_A/.ai-harness" ]' "uninstall removes the pack home"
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
assert 'grep -q "^project rules$" "$PROJ/AGENTS.md"' "project AGENTS.md keeps its own text"
assert 'grep -q "ai-harness:start" "$PROJ/AGENTS.md"' "project AGENTS.md gains the marker"
HOME="$HOME_A" "$SRC/install.sh" project "$PROJ"
assert '[ "$(grep -c "ai-harness:start" "$PROJ/AGENTS.md")" = 1 ]' "second project install does not duplicate the marker"

echo "all install checks passed"
