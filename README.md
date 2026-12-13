# Agent DM RPG — sua mesa

Esta pasta é a mesa: as instruções do mestre, a ligação com o servidor e os scripts para guardar a chave. Você não precisa programar nem configurar um servidor.

Você fala o que o seu personagem faz e o mestre responde em cena: narra o lugar, dá voz aos NPCs e consulta o servidor antes de afirmar preço, estoque, dano ou presença. Não aparece menu nem ficha na tela. O mundo é o mesmo para todo mundo; a sua cena é só sua.

Para jogar você precisa de um cliente de IA com suporte a MCP — opencode, Claude Code, Codex, Cursor, VS Code/Copilot ou Gemini CLI — e de Git, ou do botão **Download ZIP**.

## 1. Clone a mesa

```sh
git clone https://github.com/dipievil/ai-dm-rpg.git minha-mesa
cd minha-mesa
```

Se preferir, baixe o ZIP e descompacte.

## 2. Abra a pasta no seu cliente

Abra `minha-mesa` no seu cliente de IA. Na primeira vez, aceite confiar na pasta e ligar o servidor do jogo.

- **opencode** já usa `opencode.json`.
- **Claude Code** e **VS Code/Copilot** usam `.mcp.json`.
- **Cursor** usa `.cursor/mcp.json`.
- **Codex** e **Gemini CLI** configuram o MCP nos arquivos globais do próprio cliente.

O passo a passo de cada cliente, com URL, chave e teste, está em [Seu cliente de IA](docs/operation/clients.md). Para o guia completo, veja [Começar a jogar](docs/play/instalacao.md).

## 3. Guarde a chave e jogue

O primeiro acesso cria a chave do jogador. Guarde-a no `.env` desta pasta, que fica fora do Git:

```sh
# Linux e macOS
scripts/save-key.sh
```

```powershell
# Windows PowerShell
.\scripts\save-key.ps1
```

Depois de salvar a chave, reabra o cliente. O mestre começa no modo **MESA** (conexão e ficha) e entra no modo **JOGO** na primeira cena.

## Arquivos gerados

`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md` e `.cursor/rules/dmrpg.mdc` são gerados a partir de `instructions/dmrpg.md`. Não edite os adaptadores à mão: no repositório principal, `make starter` copia o texto canônico e roda o gerador.

A chave nunca deve ser colada em arquivo versionado, no chat ou em captura de tela.
