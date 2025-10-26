# mc-chat-to-discord

Watch a Minecraft server log file for chat lines and relay them to Discord via webhook, preserving the Minecraft username as the Discord webhook username.

## How it works
- Follows a pre-existing log file for appended lines.
- Watches for chat lines shaped like:
  `[25Oct2025 16:50:09.151] [Server thread/INFO] [net.minecraft.server.MinecraftServer/]: <User> message`
- Extracts `User` and `message`, posts to `DISCORD_WEBHOOK_URL`.

## Run with Docker (pulling GHCR image)
```bash
# Prepare .env
cp .env.example .env
# Edit .env with your paths and webhook
nano .env
# Start the service
docker compose up -d
```
