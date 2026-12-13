#!/bin/sh
# Generate the native instruction files and the client commands from
# instructions/dmrpg.md and commands/*.md.
# POSIX sh only: no network, no model, no dependencies.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
SRC="$ROOT/instructions/dmrpg.md"
CMD_DIR="$ROOT/commands"
HEADER="Generated from instructions/dmrpg.md by tools/build-instructions.sh. Do not edit."

usage() {
    echo "usage: $0 [--check]" >&2
    exit 2
}

CHECK=0
if [ "$#" -ne 0 ]; then
    if [ "$#" -eq 1 ] && [ "$1" = "--check" ]; then
        CHECK=1
    else
        usage
    fi
fi

[ -f "$SRC" ] || { echo "missing $SRC" >&2; exit 1; }
[ -s "$SRC" ] || { echo "empty $SRC" >&2; exit 1; }

TMP=$(mktemp -d "${TMPDIR:-/tmp}/dmrpg-instructions.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

targets=''

# write PATH reads the content from stdin and records the target. The caller
# records the path itself: a pipeline runs in a subshell, so a variable set
# here would be lost.
write() {
    mkdir -p "$TMP/$(dirname "$1")"
    cat > "$TMP/$1"
}

# A single trailing newline, regardless of the source file.
body() {
    cat "$SRC"
    if [ -n "$(tail -c 1 "$SRC")" ]; then
        printf '\n'
    fi
}

header() {
    printf '%s\n\n' "$HEADER"
}

# Faithful copies: the header plus the canonical text.
for name in AGENTS.md GEMINI.md .github/copilot-instructions.md; do
    {
        header
        body
    } | write "$name"
    targets="$targets $name"
done

# Claude Code imports the shared AGENTS.md.
{
    header
    printf '@AGENTS.md\n'
} | write CLAUDE.md
targets="$targets CLAUDE.md"

# Cursor needs the frontmatter first, then the header and the full text.
{
    printf '%s\n' '---'
    printf '%s\n' 'alwaysApply: true'
    printf '%s\n' '---'
    printf '\n'
    header
    body
} | write .cursor/rules/dmrpg.mdc
targets="$targets .cursor/rules/dmrpg.mdc"

# Commands: each commands/<name>.md becomes the native command of every client
# that reads commands from the project folder.
for src in "$CMD_DIR"/*.md; do
    [ -f "$src" ] || continue
    name=${src##*/}
    name=${name%.md}

    desc=$(sed -n '2s/^description:[[:space:]]*//p' "$src" | tail -1)
    [ -n "$desc" ] || { echo "missing description: $src" >&2; exit 1; }
    cbody=$(awk 'BEGIN{fm=0} /^---[[:space:]]*$/{fm++; next} fm>=2{print}' "$src" | sed '/./,$!d')
    [ -n "$cbody" ] || { echo "empty command body: $src" >&2; exit 1; }
    note="<!-- Generated from commands/$name.md by tools/build-instructions.sh. Do not edit. -->"

    {
        printf '%s\n' '---'
        printf 'description: %s\n' "$desc"
        printf '%s\n' '---'
        printf '\n'
        printf '%s\n\n' "$note"
        printf '%s\n' "$cbody"
    } | write ".opencode/commands/$name.md"

    {
        printf '%s\n' '---'
        printf 'description: %s\n' "$desc"
        printf '%s\n' '---'
        printf '\n'
        printf '%s\n\n' "$note"
        printf '%s\n' "$cbody"
    } | write ".claude/commands/$name.md"

    {
        printf '%s\n' '---'
        printf 'description: %s\n' "$desc"
        printf '%s\n' 'mode: agent'
        printf '%s\n' '---'
        printf '\n'
        printf '%s\n\n' "$note"
        printf '%s\n' "$cbody"
    } | write ".github/prompts/$name.prompt.md"

    {
        printf '# Generated from commands/%s.md by tools/build-instructions.sh. Do not edit.\n' "$name"
        printf 'description = "%s"\n\n' "$desc"
        printf "prompt = '''\n%s\n'''\n" "$cbody"
    } | write ".gemini/commands/$name.toml"

    targets="$targets .opencode/commands/$name.md .claude/commands/$name.md .github/prompts/$name.prompt.md .gemini/commands/$name.toml"
done

if [ "$CHECK" -eq 1 ]; then
    status=0
    for name in $targets; do
        if [ ! -f "$ROOT/$name" ] || ! cmp -s "$TMP/$name" "$ROOT/$name"; then
            echo "out of date: $name" >&2
            status=1
        fi
    done
    exit "$status"
fi

for name in $targets; do
    mkdir -p "$(dirname "$ROOT/$name")"
    cp "$TMP/$name" "$ROOT/$name"
done
