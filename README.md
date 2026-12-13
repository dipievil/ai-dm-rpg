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

## 2. Crie a sua chave

Dentro da pasta da mesa, rode o registro:

```sh
# Linux e macOS
scripts/register.sh
```

```powershell
# Windows PowerShell
.\scripts\register.ps1
```

O script cria a conta no servidor, grava a chave no `.env` desta pasta — que fica fora do Git — e mostra o **código de recuperação** uma única vez. Anote o código fora do jogo: é a única forma de reaver a conta. Se você roda a própria cópia do servidor, aponte o script para ela com `DMRPG_URL`.

## 3. Abra a mesa e jogue

Abra `minha-mesa` no seu cliente de IA, **pelo terminal**, depois de carregar o `.env` (os comandos estão em [Seu cliente de IA](docs/operation/clients.md)). Na primeira vez, aceite confiar na pasta e ligar o servidor do jogo.

- **opencode** já usa `opencode.json`.
- **Claude Code** e **VS Code/Copilot** usam `.mcp.json`.
- **Cursor** usa `.cursor/mcp.json`.
- **Codex** e **Gemini CLI** configuram o MCP nos arquivos globais do próprio cliente.

O mestre começa no modo **MESA** (ficha) e entra no modo **JOGO** na primeira cena. Para o guia completo, veja [Começar a jogar](docs/play/instalacao.md).

## Arquivos gerados

`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md` e `.cursor/rules/dmrpg.mdc` são gerados a partir de `instructions/dmrpg.md`. Não edite os adaptadores à mão: no repositório principal, `make starter` copia o texto canônico e roda o gerador.

A chave nunca deve ser colada em arquivo versionado, no chat ou em captura de tela.
