#!/bin/sh
# Configura a mesa: confere o servidor, aponta o cliente para ele, cria a chave
# quando falta e deixa o jogador pronto para a primeira cena.
#
# Uso:
#   scripts/start.sh                 servidor oficial
#   scripts/start.sh --local         servidor local em http://127.0.0.1:8787/rpc
#   scripts/start.sh --local HOST    outro servidor, com ou sem esquema e /rpc
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OFFICIAL=${DMRPG_OFFICIAL_URL:-https://dmrpg.dipiapps.tec/rpc}
LOCAL_DEFAULT=${DMRPG_LOCAL_URL:-http://127.0.0.1:8787/rpc}
OFFICIAL_MESSAGE="Servidor indisponível. Use '/start-local' para configurar uma sessão local"

LOCAL=0
TARGET=""
case ${1-} in
    --local)
        LOCAL=1
        shift
        TARGET=${1-}
        ;;
    "") ;;
    *)
        echo "uso: $0 [--local [url]]" >&2
        exit 2
        ;;
esac

normalize() {
    url=$1
    case $url in
        *://*) ;;
        *) url="http://$url" ;;
    esac
    url=${url%/}
    case $url in
        */rpc) ;;
        *) url="$url/rpc" ;;
    esac
    printf '%s' "$url"
}

if [ "$LOCAL" -eq 1 ]; then
    URL=$(normalize "${TARGET:-$LOCAL_DEFAULT}")
else
    URL=$(normalize "$OFFICIAL")
fi
BASE=${URL%/rpc}

die() {
    echo "$*" >&2
    exit 1
}

command -v curl >/dev/null 2>&1 || die "curl nao encontrado: instale o curl e rode de novo"

# Sem servidor não há mesa: a configuração fica como estava.
if ! curl -fsS -m 6 "$BASE/health" >/dev/null 2>&1; then
    if [ "$LOCAL" -eq 1 ]; then
        echo "Servidor local indisponível em $BASE." >&2
        echo "Suba a sua cópia do servidor (docs/operation/instalacao.md) e rode /start-local de novo." >&2
        echo "Se o servidor está em outra máquina, passe o endereço: /start-local 192.168.0.10:8787" >&2
        exit 3
    fi
    echo "$OFFICIAL_MESSAGE" >&2
    exit 3
fi

# Aponta o cliente para o servidor escolhido. Só a URL do MCP é trocada; o resto
# da configuração fica como está.
rewrite() {
    file=$1
    [ -f "$file" ] || return 0
    tmp="$file.dmrpg.tmp"
    if sed -E "s#(\"(httpUrl|url)\"[[:space:]]*:[[:space:]]*\")[^\"]*/rpc(\")#\1$URL\3#" "$file" >"$tmp"; then
        mv "$tmp" "$file"
    else
        rm -f "$tmp"
        die "nao foi possivel atualizar $file"
    fi
}

for file in opencode.json .mcp.json .cursor/mcp.json .gemini/settings.json; do
    rewrite "$ROOT/$file"
done

if [ -f "$ROOT/.env" ] && grep -q '^DMRPG_KEY=.' "$ROOT/.env"; then
    KEY=$(sed -n 's/^DMRPG_KEY=//p' "$ROOT/.env" | tail -1)
    CODE=$(curl -s -o /dev/null -w '%{http_code}' -m 10 -X POST "$URL" \
        -H "Authorization: Bearer $KEY" \
        -d '{"jsonrpc":"2.0","id":1,"method":"whoami"}')
    if [ "$CODE" != "200" ]; then
        echo "A chave salva em .env nao foi aceita por $BASE ($CODE)." >&2
        echo "Apague a linha DMRPG_KEY do .env e rode /start de novo." >&2
        exit 4
    fi
    echo "Chave confirmada em $BASE."
else
    DMRPG_URL=$URL sh "$ROOT/scripts/register.sh"
fi

cat >&2 <<EOF

Mesa pronta em $BASE.
Feche e reabra o cliente para ele carregar a chave e o endereço, e continue no modo MESA.
EOF
