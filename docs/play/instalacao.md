<!-- Copiado de docs/play/instalacao.md do repositório principal do projeto; edite lá, não aqui. -->
# Começar a jogar

Você não precisa saber programar nem configurar servidor. Precisa de um cliente de IA — o programa de chat que você já usa — e de uma pasta para a sua mesa.

## O que você precisa

- Um cliente de IA com suporte a MCP: opencode, Claude Code, Codex, Cursor, VS Code/Copilot ou Gemini CLI.
- Git instalado, ou o botão **Download ZIP** do GitHub.
- Nada mais: sem e-mail, sem cadastro em site, sem servidor próprio.

## Passo 1 · Crie a sua mesa

```sh
git clone https://github.com/dipievil/ai-dm-rpg.git minha-mesa
cd minha-mesa
```

A pasta já vem com o arquivo que ensina o mestre a conduzir a mesa e com a ligação para o servidor do jogo. Se preferir, baixe o ZIP e descompacte.

## Passo 2 · Abra a mesa no seu cliente

Abra a pasta `minha-mesa` no seu cliente de IA, como abriria um projeto qualquer. Na primeira vez, o cliente vai pedir para confiar na pasta e ligar o servidor do jogo; aceite.

A configuração do cliente é feita uma vez só, e cada cliente tem o seu bloco em [Seu cliente de IA](../operation/clients.md). Se algo não conectar, comece por lá.

## Passo 3 · Crie o personagem

Na primeira sessão o mestre começa no modo MESA: fora da ficção, só o necessário para a mesa existir. Ele vai:

1. criar a sua chave de jogador;
2. pedir nome, raça, classe, antecedente, uma história curta e uma descrição física;
3. pedir ao servidor que role os atributos e deixar você distribuir os valores.

A chave é sua. Guarde-a no arquivo `.env` da pasta, que não vai para o Git, com o script do projeto:

```sh
./scripts/save-key.sh
```

No Windows, use `scripts\save-key.ps1`. Nunca cole a chave no chat, em um arquivo versionado ou em uma captura de tela.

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
| "Sem autorização" ou `401` | A chave não foi salva ou o cliente não leu `DMRPG_KEY`. Rode o script de novo e reinicie o cliente. |
| O cliente não encontra as ferramentas do jogo | A configuração MCP não foi aceita. Veja o bloco do seu cliente em [Seu cliente de IA](../operation/clients.md). |
| O mestre diz que algo não pode ser resolvido | O servidor recusou ou está fora. A ação não aconteceu; não insista pedindo o mesmo resultado. |
| Você quer parar no meio da cena | Diga que vai parar. O mestre fecha a cena e guarda o fio da sessão. |

## O que fica guardado

O mundo fica no servidor: o que você comprou, quem está onde, o que os NPCs sabem. A memória da sessão fica ligada à sua chave e volta quando você abrir a mesa em outra máquina. A conversa em si é local e não vira histórico do mundo.

Voltar ao README: [README](../../README.md).
