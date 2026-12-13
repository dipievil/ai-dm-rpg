---
description: Configura a mesa contra o servidor oficial e leva o jogador ao início do jogo.
mode: agent
---

<!-- Generated from commands/start.md by tools/build-instructions.sh. Do not edit. -->

# Start the table

Set up the table before the first scene. The player has just typed `/start`.

1. Run the table's start script from the table folder: `scripts/start.sh` on Linux and macOS, `scripts\start.ps1` on Windows.
2. If the table is already configured and the server answers, the script says where and stops: continue in MESA with the character, without reconfiguring anything.
3. Otherwise, read what it prints. If it reports the official server as unavailable, answer exactly this line and then stop:
   Servidor indisponível. Use '/start-local' para configurar uma sessão local
4. If the script reports the key as ready (created or confirmed), tell the player to close and reopen the client so it reloads the key and the address, then continue in MESA with character creation.
5. If the script reports a saved key that does not work, tell the player to delete the `DMRPG_KEY` line from `.env` and type `/start` again.

The script writes the key and the recovery code to the terminal. Never repeat them in the chat, never call `register` yourself, and never put either of them in the story.
