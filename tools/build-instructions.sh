#!/bin/sh
# Generate the native instruction files from instructions/dmrpg.md.
# POSIX sh only: no network, no model, no dependencies.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
SRC="$ROOT/instructions/dmrpg.md"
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

mkdir -p "$TMP/.github" "$TMP/.cursor/rules"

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
    } > "$TMP/$name"
done

# Claude Code imports the shared AGENTS.md.
{
    header
    printf '@AGENTS.md\n'
} > "$TMP/CLAUDE.md"

# Cursor needs the frontmatter first, then the header and the full text.
{
    printf '%s\n' '---'
    printf '%s\n' 'alwaysApply: true'
    printf '%s\n' '---'
    printf '\n'
    header
    body
} > "$TMP/.cursor/rules/dmrpg.mdc"

targets='AGENTS.md CLAUDE.md GEMINI.md .github/copilot-instructions.md .cursor/rules/dmrpg.mdc'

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

mkdir -p "$ROOT/.github" "$ROOT/.cursor/rules"
for name in $targets; do
    mkdir -p "$(dirname "$ROOT/$name")"
    cp "$TMP/$name" "$ROOT/$name"
done
