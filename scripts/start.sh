#!/bin/sh
# Configura a mesa: confere o servidor, aponta o cliente para ele, cria a chave
# quando falta e deixa o jogador pronto para a primeira cena. Com a mesa já
# configurada e respondendo, só confirma e devolve o jogador ao MESA.
#
# Uso:
#   scripts/start.sh                 mesa atual, ou servidor oficial se não houver
#   scripts/start.sh --local         servidor local em http://127.0.0.1:8787/rpc
#   scripts/start.sh --local HOST    outro servidor, com ou sem esquema e /rpc
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OFFICIAL=${DMRPG_OFFICIAL_URL:-https://dmrpg.dipiapps.tec.br/rpc}
LOCAL_DEFAULT=${DMRPG_LOCAL_URL:-http://127.0.0.1:8787/rpc}
OFFICIAL_MESSAGE="Servidor indisponível. Use '/start-local' para configurar uma sessão local"
CONFIGS="opencode.json .mcp.json .cursor/mcp.json .gemini/settings.json"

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

saved_key() {
    [ -f "$ROOT/.env" ] && grep -q '^DMRPG_KEY=.' "$ROOT/.env" || return 1
    sed -n 's/^DMRPG_KEY=//p' "$ROOT/.env" | tail -1
}

# URL que o cliente está usando hoje.
current_url() {
    for file in $CONFIGS; do
        [ -f "$ROOT/$file" ] || continue
        url=$(sed -n 's/.*"[a-zA-Z]*[Uu]rl"[[:space:]]*:[[:space:]]*"\([^"]*\/rpc\)".*/\1/p' "$ROOT/$file" | head -1)
        if [ -n "$url" ]; then
            printf '%s' "$url"
            return 0
        fi
    done
    return 1
}

key_ok() {
    code=$(curl -s -o /dev/null -w '%{http_code}' -m 10 -X POST "$1" \
        -H "Authorization: Bearer $2" \
        -d '{"jsonrpc":"2.0","id":1,"method":"whoami"}')
    [ "$code" = "200" ]
}

# Mesa já configurada: /start não troca de servidor por baixo do jogador.
if [ "$LOCAL" -eq 0 ] && KEY=$(saved_key) && CUR=$(current_url); then
    if key_ok "$CUR" "$KEY"; then
        echo "Mesa já configurada em ${CUR%/rpc}. Continue no modo MESA."
        exit 0
    fi
fi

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

for file in $CONFIGS; do
    rewrite "$ROOT/$file"
done

if KEY=$(saved_key); then
    if ! key_ok "$URL" "$KEY"; then
        echo "A chave salva em .env nao foi aceita por $BASE." >&2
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
