#!/bin/sh
# Cria a conta do jogador, guarda a chave no .env desta mesa e imprime o codigo
# de recuperacao. Roda fora do cliente de IA: a chave nunca passa pelo agente.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
URL=${DMRPG_URL:-https://dmrpg.dipiapps.tec.br/rpc}
NAME=${1-${DMRPG_NAME-}}

die() {
    echo "$*" >&2
    exit 1
}

command -v curl >/dev/null 2>&1 || die "curl nao encontrado: instale o curl e rode de novo"

# Uma mesa tem uma chave. Rodar de novo com chave salva criaria outra conta e a
# anterior ficaria inacessivel.
if [ -f "$ROOT/.env" ] && grep -q '^DMRPG_KEY=.' "$ROOT/.env"; then
    die "ja existe uma chave em $ROOT/.env; apague a linha DMRPG_KEY para criar outra conta"
fi

# O nome do jogador e opcional e nao entra na ficcao; o servidor usa um nome
# generico quando ele falta. Aspas e quebras de linha quebrariam o JSON.
NAME=$(printf '%s' "$NAME" | tr -d '"\\' | tr '\n\r\t' '   ')

PAYLOAD=$(printf '{"jsonrpc":"2.0","id":1,"method":"register","params":{"name":"%s"}}' "$NAME")
RESP=$(curl -sS -m 20 -X POST "$URL" -H 'Content-Type: application/json' -d "$PAYLOAD") ||
    die "nao foi possivel falar com $URL"

field() {
    printf '%s' "$RESP" | sed -n 's/.*"'"$1"'":"\([^"]*\)".*/\1/p'
}

KEY=$(field key)
RECOVERY=$(field recovery_code)

if [ -z "$KEY" ]; then
    MSG=$(field message)
    [ -n "$MSG" ] || MSG=${RESP:-resposta vazia}
    case $MSG in
        *"invalid params"*)
            echo "o servidor respondeu sem mundo: a base precisa do seed (make seed, em docs/operation/instalacao.md)." >&2
            ;;
    esac
    die "o servidor recusou o registro: $MSG"
fi

sh "$ROOT/scripts/save-key.sh" "$KEY" || die "nao foi possivel gravar a chave"

cat >&2 <<EOF

Codigo de recuperacao: $RECOVERY

Guarde o codigo fora do jogo: e a unica forma de reaver a conta. Nao mande a
chave nem o codigo para o mestre, para o chat ou para uma captura de tela.
Abra o cliente de IA pelo terminal, na pasta da mesa, para ele ler o .env.
EOF
