<!-- Copiado de docs/play/instalacao.md do repositório principal do projeto; edite lá, não aqui. -->
# Começar a jogar

Você não precisa saber programar nem configurar servidor. Precisa de um cliente de IA — o programa de chat que você já usa — e de uma pasta para a sua mesa.

## O que você precisa

- Um cliente de IA com suporte a MCP: opencode, Claude Code, Codex, Cursor, VS Code/Copilot ou Gemini CLI.
- Git instalado, ou o botão **Download ZIP** do GitHub.
- Nada mais: sem e-mail, sem cadastro em site, sem servidor próprio. O registro é um script do projeto e usa o `curl`, que já vem no Linux e no macOS.

## Passo 1 · Crie a sua mesa

```sh
git clone https://github.com/dipievil/ai-dm-rpg.git minha-mesa
cd minha-mesa
```

A pasta já vem com o arquivo que ensina o mestre a conduzir a mesa e com a ligação para o servidor do jogo. Se preferir, baixe o ZIP e descompacte.

## Passo 2 · Crie a sua chave

Dentro da pasta da mesa:

```sh
# Linux e macOS
./scripts/register.sh
```

```powershell
# Windows PowerShell
.\scripts\register.ps1
```

O script cria a conta no servidor, grava a chave no arquivo `.env` da pasta — que não vai para o Git — e mostra o **código de recuperação** uma única vez. Anote o código fora do jogo: ele é a única forma de reaver a conta. O nome do jogador é opcional (`./scripts/register.sh "Seu nome"`).

O script roda fora do cliente de IA de propósito: a chave não passa pelo chat nem pelo mestre. Se você roda a própria cópia do servidor, aponte o script para ela:

```sh
DMRPG_URL=http://127.0.0.1:8787/rpc ./scripts/register.sh
```

```powershell
$env:DMRPG_URL = "http://127.0.0.1:8787/rpc"; .\scripts\register.ps1
```

Já tem uma chave de outra máquina? Use `./scripts/save-key.sh` (`scripts\save-key.ps1` no Windows) para colá-la no `.env`. Para trocar de conta, apague a linha `DMRPG_KEY` do `.env` e rode o registro de novo.

## Passo 3 · Abra a mesa no seu cliente

Abra a pasta `minha-mesa` no seu cliente de IA, como abriria um projeto qualquer. Na primeira vez, o cliente vai pedir para confiar na pasta e ligar o servidor do jogo; aceite.

O cliente precisa enxergar a variável `DMRPG_KEY` do `.env`: abra-o **pelo terminal**, com o arquivo carregado. O comando de cada cliente está em [Seu cliente de IA](../operation/clients.md), junto do teste de conexão.

## Passo 4 · Crie o personagem

Na primeira sessão o mestre começa no modo MESA: fora da ficção, só o necessário para a mesa existir. Ele vai:

1. pedir nome, raça, classe, antecedente, uma história curta e uma descrição física;
2. pedir ao servidor que role os atributos e deixar você distribuir os valores.

Quando a ficha estiver pronta, o mestre entra no modo JOGO: a preparação acaba e a primeira cena começa.

## Como conversar

Fale como falaria com um mestre de mesa. Diga o que o seu personagem faz, diz ou sente:

> Quero perguntar para a Mara se ela viu alguém com uma caneca de estanho.

Não precisa escrever comando nem escolher opção. Se a intenção estiver ambígua, o mestre pergunta. Se você mudar de ideia na mesma mensagem, ele considera a correção.

O mestre não fala pelo seu personagem e não decide o que você sente. Ele narra o mundo, dá voz aos NPCs e consulta o servidor antes de afirmar preço, estoque, presença, dano ou morte.

## Manter a mesa atualizada

De vez em quando o projeto-modelo recebe ajustes nas instruções do mestre. Dentro da pasta da mesa:

```sh
git pull
```

A sua chave fica no `.env`, fora do Git, e continua valendo depois da atualização.

## Se algo der errado

| O que acontece | O que fazer |
| --- | --- |
| O agente responde como assistente, não como mestre | Confirme que o seu cliente carregou o arquivo de instrução do projeto; abra uma sessão nova. |
| "Sem autorização" ou `401` | A chave não foi salva ou o cliente não leu `DMRPG_KEY`. Rode `./scripts/register.sh` se ainda não tem chave, carregue o `.env` no terminal e reinicie o cliente. |
| O cliente não encontra as ferramentas do jogo | A configuração MCP não foi aceita. Veja o bloco do seu cliente em [Seu cliente de IA](../operation/clients.md). |
| O mestre diz que algo não pode ser resolvido | O servidor recusou ou está fora. A ação não aconteceu; não insista pedindo o mesmo resultado. |
| Você quer parar no meio da cena | Diga que vai parar. O mestre fecha a cena e guarda o fio da sessão. |

## O que fica guardado

O mundo fica no servidor: o que você comprou, quem está onde, o que os NPCs sabem. A memória da sessão fica ligada à sua chave e volta quando você abrir a mesa em outra máquina. A conversa em si é local e não vira histórico do mundo.

Voltar ao README: [README](../../README.md).
