#!/bin/sh
# Save the player key in the gitignored .env of this table folder.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
KEY=${1-}

if [ -z "$KEY" ]; then
    printf 'Chave do jogador: ' >&2
    stty -echo 2>/dev/null || true
    IFS= read -r KEY || true
    stty echo 2>/dev/null || true
    printf '\n' >&2
fi

# Remove surrounding whitespace and an optional Bearer prefix.
KEY=$(printf '%s' "$KEY" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^[Bb]earer[[:space:]]*//')
case "$KEY" in
    *'
'*)
        echo "chave invalida: quebra de linha" >&2
        exit 1
        ;;
esac
[ -n "$KEY" ] || { echo "chave vazia" >&2; exit 1; }

umask 077
printf 'DMRPG_KEY=%s\n' "$KEY" > "$ROOT/.env"
chmod 600 "$ROOT/.env" 2>/dev/null || true
echo "chave salva em $ROOT/.env" >&2
