---
description: Configura a mesa contra um servidor local e leva o jogador ao início do jogo.
mode: agent
---

<!-- Generated from commands/start-local.md by tools/build-instructions.sh. Do not edit. -->

# Start a local table

Set up the table against a server the player runs, instead of the official one.

1. Run `scripts/start.sh --local` on Linux and macOS, or `scripts\start.ps1 -Local` on Windows. When the server is not on this machine, pass its address: `scripts/start.sh --local 192.168.0.10:8787`.
2. Read what it prints. If the server does not answer, say which address failed and stop; do not improvise a table.
3. If the script reports the key as ready (created or confirmed), tell the player to close and reopen the client so it reloads the key and the local address, then continue in MESA with character creation.
4. If the script reports a saved key that does not work, tell the player to delete the `DMRPG_KEY` line from `.env` and type `/start-local` again.

The script writes the local address into the client configuration and the key into `.env`; it prints the recovery code to the terminal. Never repeat the key or the code in the chat, never call `register` yourself, and never put either of them in the story.
