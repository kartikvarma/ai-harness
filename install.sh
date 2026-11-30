#!/bin/sh
# Install AI Harness by copying files. This script never creates symlinks.
set -eu

SCRIPT_ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
HOME_DIR=${HOME:?HOME is required}

START_MARK='<!-- ai-harness:start -->'
END_MARK='<!-- ai-harness:end -->'
MARKER_NAME='.ai-harness-managed'

die() {
  echo "ai-harness: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
usage: ./install.sh [install|update|--update|uninstall|project [dir]]

  install      copy the pack to ~/.ai-harness and into each host (default)
  update       refresh an existing install from this checkout
  --update     same as update
  uninstall    remove managed copies and the marked instruction blocks
  project      copy the pack into a repository (no commit)
EOF
}

assert_no_symlinks() {
  link_root=$1
  if find "$link_root" -type l | grep -q .; then
    die "refusing to install symlinks under $link_root"
  fi
}

copy_path() {
  from_path=$1
  to_path=$2
  rm -rf "$to_path"
  mkdir -p "$(dirname "$to_path")"
  cp -R "$from_path" "$to_path"
  assert_no_symlinks "$to_path"
}

skill_names() {
  skills_root=$1/.agents/skills
  [ -d "$skills_root" ] || die "missing $skills_root"
  find "$skills_root" -mindepth 1 -maxdepth 1 -type d | sort
}

collect_collisions() {
  collision_root=$1
  agents_dest=$2
  claude_dest=$3
  collisions=$(mktemp)
  for skill_src in $(skill_names "$collision_root"); do
    skill_name=$(basename "$skill_src")
    for target in "$agents_dest/$skill_name" "$claude_dest/$skill_name"; do
      if [ -e "$target" ] && [ ! -f "$target/$MARKER_NAME" ]; then
        echo "$target" >> "$collisions"
      fi
    done
  done
  if [ -s "$collisions" ]; then
    echo "ai-harness: skill name already exists and is not managed by this installer:" >&2
    cat "$collisions" >&2
    rm -f "$collisions"
    exit 1
  fi
  rm -f "$collisions"
}

copy_skills() {
  skills_from=$1
  agents_dest=$2
  claude_dest=$3
  mkdir -p "$agents_dest" "$claude_dest"
  for skill_src in $(skill_names "$skills_from"); do
    skill_name=$(basename "$skill_src")
    for dest_root in "$agents_dest" "$claude_dest"; do
      target=$dest_root/$skill_name
      copy_path "$skill_src" "$target"
      : > "$target/$MARKER_NAME"
    done
  done
}

copy_pack() {
  pack_root=$1
  pack_dest=$2
  write_source=${3:-yes}
  git -C "$pack_root" rev-parse --verify HEAD >/dev/null 2>&1 \
    || die "source must be a git checkout: $pack_root"
  if [ -d "$pack_dest" ] && [ ! -f "$pack_dest/SOURCE" ] && [ ! -f "$pack_dest/VERSION" ]; then
    if find "$pack_dest" -mindepth 1 | grep -q .; then
      die "refusing to replace $pack_dest because it has no SOURCE or VERSION marker"
    fi
  fi
  rm -rf "$pack_dest"
  mkdir -p "$pack_dest"
  for pack_name in AGENTS.md CLAUDE.md GEMINI.md LICENSE NOTICE README.md prompt.md install.sh; do
    cp "$pack_root/$pack_name" "$pack_dest/$pack_name"
  done
  for pack_name in agents references templates .agents scripts; do
    copy_path "$pack_root/$pack_name" "$pack_dest/$pack_name"
  done
  assert_no_symlinks "$pack_dest"
  git -C "$pack_root" rev-parse HEAD > "$pack_dest/VERSION"
  if git -C "$pack_root" remote get-url origin >/dev/null 2>&1; then
    git -C "$pack_root" remote get-url origin > "$pack_dest/ORIGIN"
  fi
  if [ "$write_source" = yes ]; then
    printf '%s\n' "$pack_root" > "$pack_dest/SOURCE"
  fi
  chmod +x "$pack_dest/install.sh"
}

write_block() {
  home=$1
  block=$2
  cat > "$block" <<EOF
$START_MARK
Harness home: $home
Before a new feature, a bug fix, or a new repo, read that home's AGENTS.md and follow it.
When a skill names agents/, references/, templates/, or scripts/, read those paths under the harness home.
Write changes/ and workspace.yml in the project you are working on.
$END_MARK
EOF
}

upsert_block() {
  file=$1
  block=$2
  mkdir -p "$(dirname "$file")"
  if [ ! -f "$file" ]; then
    cp "$block" "$file"
    return
  fi
  tmp=$(mktemp)
  if grep -q "$START_MARK" "$file"; then
    awk -v start="$START_MARK" -v end="$END_MARK" -v block="$block" '
      $0 == start { skip = 1; if (!done) { while ((getline line < block) > 0) print line; done = 1 } next }
      $0 == end { skip = 0; next }
      !skip { print }
    ' "$file" > "$tmp"
  else
    cat "$file" > "$tmp"
    printf '\n' >> "$tmp"
    cat "$block" >> "$tmp"
  fi
  mv "$tmp" "$file"
}

strip_block() {
  file=$1
  [ -f "$file" ] || return 0
  tmp=$(mktemp)
  awk -v start="$START_MARK" -v end="$END_MARK" '
    $0 == start { skip = 1; next }
    $0 == end { skip = 0; next }
    !skip { print }
  ' "$file" > "$tmp"
  if grep -q '[^[:space:]]' "$tmp"; then
    mv "$tmp" "$file"
  else
    rm -f "$tmp" "$file"
  fi
}

warn_codex_override() {
  if [ -f "$HOME_DIR/.codex/AGENTS.override.md" ]; then
    echo "ai-harness: $HOME_DIR/.codex/AGENTS.override.md exists, so Codex ignores $HOME_DIR/.codex/AGENTS.md until that override is removed." >&2
  fi
}

install_user() {
  root=$1
  write_source=${2:-yes}
  home=$HOME_DIR/.ai-harness
  agents=$HOME_DIR/.agents/skills
  claude=$HOME_DIR/.claude/skills
  collect_collisions "$root" "$agents" "$claude"
  copy_pack "$root" "$home" "$write_source"
  copy_skills "$root" "$agents" "$claude"
  block=$(mktemp)
  write_block "$home" "$block"
  upsert_block "$HOME_DIR/.codex/AGENTS.md" "$block"
  upsert_block "$HOME_DIR/.config/opencode/AGENTS.md" "$block"
  upsert_block "$HOME_DIR/.pi/agent/AGENTS.md" "$block"
  upsert_block "$HOME_DIR/.claude/CLAUDE.md" "$block"
  upsert_block "$HOME_DIR/.grok/rules/ai-harness.md" "$block"
  rm -f "$block"
  warn_codex_override
  echo "ai-harness: installed to $home"
}

uninstall_user() {
  for base in "$HOME_DIR/.agents/skills" "$HOME_DIR/.claude/skills"; do
    [ -d "$base" ] || continue
    for dir in "$base"/*; do
      [ -d "$dir" ] || continue
      [ -f "$dir/$MARKER_NAME" ] || continue
      rm -rf "$dir"
    done
  done
  rm -rf "$HOME_DIR/.ai-harness"
  strip_block "$HOME_DIR/.codex/AGENTS.md"
  strip_block "$HOME_DIR/.config/opencode/AGENTS.md"
  strip_block "$HOME_DIR/.pi/agent/AGENTS.md"
  strip_block "$HOME_DIR/.claude/CLAUDE.md"
  strip_block "$HOME_DIR/.grok/rules/ai-harness.md"
  echo "ai-harness: uninstalled"
}

project_install() {
  project_root=$1
  project_dest=$2
  [ -d "$project_dest" ] || die "project directory does not exist: $project_dest"
  project_dest=$(CDPATH= cd -- "$project_dest" && pwd)
  project_claude=$project_dest/.claude/skills
  # The pack copy owns project_dest/.agents/skills. Only Claude's skill
  # folders can collide with skills the project already had.
  collisions=$(mktemp)
  for skill_src in $(skill_names "$project_root"); do
    skill_name=$(basename "$skill_src")
    target=$project_claude/$skill_name
    if [ -e "$target" ] && [ ! -f "$target/$MARKER_NAME" ]; then
      echo "$target" >> "$collisions"
    fi
  done
  if [ -s "$collisions" ]; then
    echo "ai-harness: skill name already exists and is not managed by this installer:" >&2
    cat "$collisions" >&2
    rm -f "$collisions"
    exit 1
  fi
  rm -f "$collisions"
  for pack_name in agents references templates .agents scripts; do
    copy_path "$project_root/$pack_name" "$project_dest/$pack_name"
  done
  copy_skills_claude_only "$project_root" "$project_claude"
  if [ ! -f "$project_dest/AGENTS.md" ]; then
    cp "$project_root/AGENTS.md" "$project_dest/AGENTS.md"
  elif ! grep -q "$START_MARK" "$project_dest/AGENTS.md"; then
    block=$(mktemp)
    {
      echo "$START_MARK"
      cat "$project_root/templates/AGENTS.md"
      echo "$END_MARK"
    } > "$block"
    upsert_block "$project_dest/AGENTS.md" "$block"
    rm -f "$block"
  fi
  echo "ai-harness: project copy at $project_dest"
}

copy_skills_claude_only() {
  claude_from=$1
  claude_dest=$2
  mkdir -p "$claude_dest"
  for skill_src in $(skill_names "$claude_from"); do
    skill_name=$(basename "$skill_src")
    target=$claude_dest/$skill_name
    copy_path "$skill_src" "$target"
    : > "$target/$MARKER_NAME"
  done
}

cmd=${1:-install}
case "$cmd" in
  -h|--help|help) usage ;;
  install)
    if [ "$SCRIPT_ROOT" = "$HOME_DIR/.ai-harness" ]; then
      die "run install from the source checkout, or run ./install.sh update"
    fi
    install_user "$SCRIPT_ROOT"
    ;;
  update|--update)
    home=$HOME_DIR/.ai-harness
    [ -d "$home" ] || die "no install found at $home"
    # This checkout wins, so a newer copy can refresh the install.
    if [ "$SCRIPT_ROOT" != "$home" ] && git -C "$SCRIPT_ROOT" rev-parse --verify HEAD >/dev/null 2>&1; then
      install_user "$SCRIPT_ROOT"
    else
      source_root=
      if [ -f "$home/SOURCE" ]; then
        source_root=$(cat "$home/SOURCE")
        if ! git -C "$source_root" rev-parse --verify HEAD >/dev/null 2>&1; then
          source_root=
        fi
      fi
      if [ -n "$source_root" ]; then
        install_user "$source_root"
      elif [ -f "$home/ORIGIN" ]; then
        origin=$(cat "$home/ORIGIN")
        tmp=$(mktemp -d)
        git clone -- "$origin" "$tmp/src"
        install_user "$tmp/src" no
        rm -rf "$tmp"
      else
        die "recorded source is missing and ORIGIN is absent: $home"
      fi
    fi
    ;;
  uninstall)
    uninstall_user
    ;;
  project)
    project_install "$SCRIPT_ROOT" "${2:-.}"
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
