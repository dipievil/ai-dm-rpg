<!-- Copiado de docs/play/instalacao.md do repositório principal do projeto; edite lá, não aqui. -->
# Começar a jogar

Você não precisa saber programar nem configurar servidor. Precisa de um cliente de IA — o programa de chat que você já usa — e de uma pasta para a sua mesa.

## O que você precisa

- Um cliente de IA com suporte a MCP, o padrão que liga o cliente às ferramentas do servidor: opencode, Claude Code, Codex, Cursor, VS Code/Copilot ou Gemini CLI.
- Git instalado, ou o botão **Download ZIP** do GitHub.
- Nada mais: sem e-mail, sem cadastro em site, sem servidor próprio. A configuração é um comando e usa o `curl`, que já vem no Linux e no macOS.

## Passo 1 · Crie a sua mesa

```sh
git clone https://github.com/dipievil/ai-dm-rpg.git minha-mesa
cd minha-mesa
```

A pasta já vem com o arquivo que ensina o mestre a conduzir a mesa e com a ligação para o servidor do jogo. Se preferir, baixe o ZIP e descompacte.

## Passo 2 · Abra a mesa no seu cliente

Abra a pasta `minha-mesa` no seu cliente de IA, como abriria um projeto qualquer. Na primeira vez, o cliente vai pedir para confiar na pasta e ligar o servidor do jogo; aceite.

O servidor do jogo ainda não conhece você, então ele aparece como falho na lista de MCP. É esperado: a chave vem no passo seguinte.

## Passo 3 · Configure a mesa com `/start`

Na conversa com o mestre, digite:

```text
/start
```

O comando confere o servidor oficial, aponta o cliente para ele, cria a sua chave no `.env` da pasta — que não vai para o Git — e mostra o **código de recuperação** no terminal. Se a mesa já está configurada e o servidor responde, ele só confirma o endereço e devolve você ao MESA, sem trocar de servidor. Anote o código fora do jogo: ele é a única forma de reaver a conta. Depois, feche e reabra o cliente pelo terminal, com o `.env` carregado (o comando de cada cliente está em [Seu cliente de IA](../operation/clients.md)).

Se o servidor oficial não responder, o mestre avisa: **“Servidor indisponível. Use '/start-local' para configurar uma sessão local”**. Para jogar na sua cópia do servidor, use:

```text
/start-local
/start-local 192.168.0.10:8787
```

Sem endereço, ele procura o servidor em `http://127.0.0.1:8787`; com endereço, usa o que você passar. O passo a passo para subir a própria cópia está em [Instalação do servidor](../operation/instalacao.md).

Os comandos existem no opencode, no Claude Code, no Gemini CLI e no VS Code/Copilot. No Codex, que não lê comandos de projeto, rode o mesmo script no terminal:

```sh
./scripts/start.sh              # servidor oficial
./scripts/start.sh --local      # servidor em 127.0.0.1:8787
```

```powershell
# Windows PowerShell
.\scripts\start.ps1
.\scripts\start.ps1 -Local
```

Já tem uma chave de outra máquina? Use `./scripts/save-key.sh` (`scripts\save-key.ps1` no Windows) para colá-la no `.env` e rode `/start` de novo. Para trocar de conta, apague a linha `DMRPG_KEY` do `.env` e repita o passo.

## Passo 4 · Crie o personagem

Na primeira sessão o mestre começa no modo MESA: fora da ficção, só o necessário para a mesa existir. Ele vai:

1. pedir nome, raça, classe, antecedente, uma história curta e uma descrição física;
2. pedir ao servidor que crie o personagem e role os atributos; o servidor devolve os seis valores.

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
| “Servidor indisponível” | O servidor oficial está fora ou o seu não está no ar. Use `/start-local` com o endereço do seu servidor. |
| “Sem autorização” ou `401` | A chave não foi salva ou o cliente não leu `DMRPG_KEY`. Rode `/start` se ainda não tem chave, carregue o `.env` no terminal e reinicie o cliente. |
| O cliente não encontra as ferramentas do jogo | A configuração MCP não foi aceita. Veja o bloco do seu cliente em [Seu cliente de IA](../operation/clients.md). |
| O mestre diz que algo não pode ser resolvido | O servidor recusou ou está fora. A ação não aconteceu; não insista pedindo o mesmo resultado. |
| Você quer parar no meio da cena | Diga que vai parar. O mestre fecha a cena e guarda o fio da sessão. |

## O que fica guardado

O mundo fica no servidor: o que você comprou, quem está onde, o que os NPCs sabem. A memória da sessão fica ligada à sua chave e volta quando você abrir a mesa em outra máquina. A conversa em si é local e não vira histórico do mundo.

Voltar ao README: [README](../../README.md).
