<p align="center">
  <img src="docs/assets/1797496636660.jpg" alt="Agent DM RPG — sua mesa" width="640">
</p>

<h1 align="center">Agent DM RPG — sua mesa</h1>

Esta pasta é a mesa: as instruções do mestre, a ligação com o servidor e os scripts para guardar a chave. Você não precisa programar nem configurar um servidor.

Você fala o que o seu personagem faz e o mestre responde em cena: narra o lugar, dá voz aos NPCs e consulta o servidor antes de afirmar preço, estoque, dano ou presença. Não aparece menu nem ficha na tela. O mundo é o mesmo para todo mundo; a sua cena é só sua.

Para jogar você precisa de um cliente de IA com suporte a MCP — opencode, Claude Code, Codex, Cursor, VS Code/Copilot ou Gemini CLI — e de Git, ou do botão **Download ZIP**.

## 1. Clone a mesa

```sh
git clone https://github.com/dipievil/ai-dm-rpg.git minha-mesa
cd minha-mesa
```

Se preferir, baixe o ZIP e descompacte.

## 2. Abra a mesa e digite `/start`

Abra `minha-mesa` no seu cliente de IA e aceite confiar na pasta. Na conversa, digite:

```text
/start
```

O comando confere o servidor oficial, aponta o cliente para ele, cria a sua chave no `.env` desta pasta — que fica fora do Git — e mostra o **código de recuperação** no terminal. Anote o código fora do jogo: é a única forma de reaver a conta. Depois feche e reabra o cliente pelo terminal, com o `.env` carregado (veja [Seu cliente de IA](docs/operation/clients.md)).

Se o servidor oficial não responder, o mestre avisa **“Servidor indisponível. Use '/start-local' para configurar uma sessão local”**. Para jogar na sua cópia do servidor:

```text
/start-local
/start-local 192.168.0.10:8787
```

Sem endereço, ele usa `http://127.0.0.1:8787`. Os comandos existem no opencode, no Claude Code, no Gemini CLI e no VS Code/Copilot; no Codex e no Cursor, rode `scripts/start.sh` (ou `.ps1`) no terminal, com `--local` para servidor próprio.

## 3. Jogue

O mestre começa no modo **MESA** (ficha) e entra no modo **JOGO** na primeira cena. Para o guia completo, veja [Começar a jogar](docs/play/instalacao.md).

## Arquivos gerados

`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md` e `.cursor/rules/dmrpg.mdc` são gerados a partir de `instructions/dmrpg.md`. Os comandos `.opencode/commands/`, `.claude/commands/`, `.gemini/commands/` e `.github/prompts/` são gerados a partir de `commands/*.md`. Não edite nenhum deles à mão: no repositório principal, `make starter` copia os textos canônicos e roda o gerador.

A chave nunca deve ser colada em arquivo versionado, no chat ou em captura de tela.
