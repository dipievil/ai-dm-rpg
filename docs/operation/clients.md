<!-- Copiado de docs/operation/clients.md do repositório principal do projeto; edite lá, não aqui. -->
# Seu cliente de IA

Configuração do cliente para abrir a mesa. O servidor é o mesmo para todos: `https://dmrpg.dipiapps.tec.br/rpc`. Se você roda a própria cópia, troque pela URL local.

Cada bloco traz o arquivo de instrução que o cliente lê, a configuração MCP, o teste de conexão e o que fazer quando o cliente ignora as instruções. O projeto-modelo já traz os arquivos de instrução; a configuração MCP é uma vez por cliente.

Use uma pasta de mesa por servidor; não reutilize a chave de outra instância ao configurar /start-local. Para uma mesa remota, use HTTPS. A chave fica em `DMRPG_KEY`, no `.env` da pasta da mesa. O `.env` não vai para o Git. Nunca cole a chave no chat, em um arquivo versionado ou em uma captura de tela.

## Comandos da mesa

O projeto-modelo traz dois comandos que configuram tudo sem editar arquivo:

| Comando | O que faz |
| --- | --- |
| `/start` | Com a mesa já configurada e respondendo, só confirma o endereço e devolve você ao MESA. Sem mesa configurada, confere o servidor oficial, aponta o cliente para ele, cria a chave no `.env` e confirma a chave salva. |
| `/start-local` | O mesmo contra um servidor seu: `http://127.0.0.1:8787` por padrão, ou o endereço passado depois do comando (`/start-local 192.168.0.10:8787`). |

Os dois rodam `scripts/start.sh` (ou `scripts\start.ps1`) e terminam pedindo para fechar e reabrir o cliente, que é quando ele recarrega a chave e o endereço. Quando o servidor oficial não responde, o `/start` avisa: **“Servidor indisponível. Use '/start-local' para configurar uma sessão local”**.

Os comandos existem no opencode (`.opencode/commands/`), no Claude Code (`.claude/commands/`), no Gemini CLI (`.gemini/commands/`) e no VS Code/Copilot (`.github/prompts/`). O Codex não tem comando de projeto: nele, rode `scripts/start.sh --local` no terminal.

## Antes de abrir o cliente

A chave nasce fora do cliente: `scripts/start.sh` (ou `scripts\start.ps1`) confere o servidor e, se ainda não houver chave, chama `scripts/register.sh` (`.ps1`), que cria a conta, grava o `.env` e mostra o código de recuperação. O cliente nunca chama o registro. Sem chave no `.env`, o servidor responde `401` e o cliente não chega a listar as ferramentas do jogo — o registro é o primeiro passo de [Começar a jogar](../play/instalacao.md).

Não conte com o cliente lendo o `.env` sozinho. Abra o cliente pelo terminal, na pasta da mesa, depois de carregar o arquivo:

```sh
# Linux e macOS
set -a
. ./.env
set +a
```

```powershell
# Windows PowerShell
Get-Content .env | Where-Object { $_ -and $_ -notmatch '^\s*#' } | ForEach-Object {
  $nome, $valor = $_ -split '=', 2
  Set-Item "Env:$nome" $valor
}
```

O Codex é a exceção: ele também carrega `~/.codex/.env`, como o bloco dele explica.

## Visão geral

| Cliente | Instrução | Config MCP |
| --- | --- | --- |
| opencode | `AGENTS.md` | `opencode.json` |
| Claude Code | `CLAUDE.md` (importa `AGENTS.md`) | `.mcp.json` |
| Codex | `AGENTS.md` | `~/.codex/config.toml` |
| Cursor | `.cursor/rules/dmrpg.mdc` | `.cursor/mcp.json` |
| VS Code/Copilot | `.github/copilot-instructions.md` | `.mcp.json` |
| Gemini CLI | `GEMINI.md` | `~/.gemini/settings.json` |

Os arquivos de instrução são gerados a partir do mesmo texto, [`instructions/dmrpg.md`](../../instructions/dmrpg.md). Não edite o adaptador à mão.

## opencode

Instrução: `AGENTS.md` na raiz da mesa. O opencode também lê `.opencode/` para comandos.

`opencode.json` na raiz da mesa:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "dmrpg": {
        "type": "remote",
        "url": "https://dmrpg.dipiapps.tec.br/rpc",
        "oauth": false,
        "headers": {
          "Authorization": "Bearer {env:DMRPG_KEY}"
        }
      }
    }
  }
}
```

O opencode expande `{env:NOME}` no arquivo. Use `oauth: false`: a chave é fixa e o servidor não oferece descoberta de OAuth.

**Teste:** rode `opencode mcp list` e confirme o servidor `dmrpg` conectado. Na mesa, com a chave salva e o cliente reaberto, peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra uma sessão nova; confirme que `AGENTS.md` está na raiz da mesa; verifique se há um `AGENTS.md` global em `~/.config/opencode/` competindo.

## Claude Code

Instrução: `CLAUDE.md` na raiz, importando o texto com `@AGENTS.md` (o projeto-modelo já traz).

`.mcp.json` na raiz da mesa:

```json
{
  "mcpServers": {
    "dmrpg": {
      "type": "http",
      "url": "https://dmrpg.dipiapps.tec.br/rpc",
      "headers": {
        "Authorization": "Bearer ${DMRPG_KEY}"
      }
    }
  }
}
```

O Claude Code expande `${NOME}`. Na primeira sessão ele pede aprovação do servidor do projeto; aceite. Alternativa por linha de comando:

```sh
claude mcp add --transport http dmrpg https://dmrpg.dipiapps.tec.br/rpc \
  --header "Authorization: Bearer $DMRPG_KEY"
```

**Teste:** `/mcp` deve mostrar `dmrpg` conectado. Na mesa, com a chave salva e o cliente reaberto, peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra uma sessão nova; rode `/context all` e confirme `CLAUDE.md` na lista de arquivos de memória (ou `/memory` para abrir e editar); procure um `CLAUDE.md` global em `~/.claude/` competindo.

## Codex

Instrução: `AGENTS.md` na raiz da mesa.

`~/.codex/config.toml`:

```toml
[mcp_servers.dmrpg]
url = "https://dmrpg.dipiapps.tec.br/rpc"
bearer_token_env_var = "DMRPG_KEY"
```

O Codex lê a chave da variável de ambiente; não cole o valor no TOML. O Codex carrega apenas `~/.codex/.env`, não o `.env` da mesa: exporte `DMRPG_KEY` no terminal antes de abrir, ou grave a chave em `~/.codex/.env`, que fica fora do repositório.

**Teste:** `codex mcp list` deve listar `dmrpg`. Na mesa, com a chave salva e o cliente reaberto, peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra uma sessão nova; confirme que `AGENTS.md` está na raiz da mesa; procure um `~/.codex/AGENTS.md` global competindo.

## Cursor

Instrução: `.cursor/rules/dmrpg.mdc` com `alwaysApply: true` (o projeto-modelo já traz).

`.cursor/mcp.json` na pasta da mesa:

```json
{
  "mcpServers": {
    "dmrpg": {
      "url": "https://dmrpg.dipiapps.tec.br/rpc",
      "headers": {
        "Authorization": "Bearer ${env:DMRPG_KEY}"
      }
    }
  }
}
```

O Cursor expande `${env:NOME}` em `headers`.

**Teste:** em **Cursor Settings → MCP**, o servidor `dmrpg` deve aparecer conectado. Na mesa, com a chave salva e o cliente reaberto, peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra um chat novo; em **Cursor Settings → Rules**, confirme a regra do projeto ativa; procure uma regra global em **User Rules** competindo.

## VS Code/Copilot

Instrução: `.github/copilot-instructions.md` (o projeto-modelo já traz).

Configuração nativa do Copilot: `.mcp.json` na raiz da mesa — o mesmo arquivo do Claude Code:

```json
{
  "mcpServers": {
    "dmrpg": {
      "type": "http",
      "url": "https://dmrpg.dipiapps.tec.br/rpc",
      "headers": {
        "Authorization": "Bearer ${DMRPG_KEY}"
      }
    }
  }
}
```

O Copilot expande `${NOME}` a partir do ambiente do processo do VS Code/Copilot. Se você abre o VS Code pelo ícone e a variável não chega, abra pelo terminal com o `.env` carregado (`code .`) ou defina `DMRPG_KEY` no ambiente do sistema e reabra o editor. Alternativa: **MCP: Add Server** no Command Palette.

**Teste:** no chat do Copilot, use o modo **Agent**, confirme as ferramentas do `dmrpg` na lista e peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra um chat novo; confirme que `.github/copilot-instructions.md` existe e que as instruções do repositório estão ligadas (`github.copilot.chat.codeGeneration.useInstructionFiles`); procure instruções pessoais globais competindo.

## Gemini CLI

Instrução: `GEMINI.md` na raiz da mesa.

`~/.gemini/settings.json` (também vale em `.gemini/settings.json` na pasta da mesa):

```json
{
  "mcpServers": {
    "dmrpg": {
      "httpUrl": "https://dmrpg.dipiapps.tec.br/rpc",
      "headers": {
        "Authorization": "Bearer ${DMRPG_KEY}"
      }
    }
  }
}
```

O Gemini CLI expande `${NOME}` nos headers. Se a variável não chegar, confira se `DMRPG_KEY` está no ambiente do processo; o arquivo de configuração não deve receber a chave literal.

**Teste:** `/mcp` deve mostrar `dmrpg` como `CONNECTED`. Na mesa, com a chave salva e o cliente reaberto, peça “onde eu estou e quem está aqui?”. O mestre responde com o lugar, os presentes e o período do dia — essa resposta vem de `get_context`.

**Se ignorar as instruções:** abra uma sessão nova e rode `/memory show` para ver o texto carregado, ou `/memory reload` para reler os `GEMINI.md`; confirme que `GEMINI.md` está na pasta da mesa e procure um `GEMINI.md` global competindo.

## Se algo der errado

| O que acontece | O que fazer |
| --- | --- |
| O agente responde como assistente | O arquivo de instrução não foi carregado. Abra uma sessão nova, confirme o arquivo do cliente na raiz da mesa e remova instruções globais conflitantes. |
| “Sem autorização” ou `401` | A chave não chegou ao cliente. Confira `DMRPG_KEY` no `.env` (o script de registro grava), carregue o arquivo no terminal antes de abrir o cliente e reinicie. Se ainda não tem chave, rode `./scripts/register.sh`. No opencode, o serviço em segundo plano só enxerga a variável se o cliente foi aberto depois de carregar o `.env`. |
| O cliente não encontra as ferramentas | A configuração MCP não foi aceita. Confira o caminho e o formato do arquivo no bloco do seu cliente. |
| As ferramentas funcionam, mas a cena não muda | O servidor recusou a ação ou está fora. A ação não aconteceu; não insista pedindo o mesmo resultado. |

O servidor continua validando o mundo mesmo quando o cliente ignora o arquivo de instrução: o agente não consegue inventar uma compra confirmada. O texto do MCP reforça as regras, mas a mesa fica menos imersiva sem o arquivo local.

Voltar para [Começar a jogar](../play/instalacao.md) · [README](../../README.md).
