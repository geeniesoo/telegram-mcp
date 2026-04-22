# telegram-mcp

Self-contained MCP server that gives any MCP-capable coding agent (Claude Code, Kimi, etc.) a Telegram channel. Per-session access control, multi-bot support, typing-indicator keepalive, PID-file orphan killer.

Originally built for the Cleo fleet — documented here so you can spin up your own.

## What you get

- **Bidirectional messaging**: Telegram DMs + group mentions arrive as `<channel source="telegram" chat_id="..." ...>` events. The agent replies via the `reply` tool, the sender sees a real Telegram message.
- **Tools**: `reply`, `edit_message`, `react`, `download_attachment`.
- **Access control**: `access.json` gates who can DM and which groups require mentions. Unknown DMs get a canned reply (optional owner alert).
- **Attachments**: images arrive with `image_path` pre-downloaded; docs arrive with `attachment_file_id` — call `download_attachment` to fetch.
- **Keepalive**: typing indicator re-emits every 4 s while the agent is thinking (users stop wondering if the bot died).

## Install

Prereqs: [Bun](https://bun.sh).

```bash
git clone https://github.com/geeniesoo/telegram-mcp.git
cd telegram-mcp
bun install
```

## State directory

Per-session state lives in a directory you pick (usually `~/.claude/channels/telegram-<name>/`):

```
~/.claude/channels/telegram-<name>/
├── .env            # TELEGRAM_BOT_TOKEN=<from BotFather>
├── access.json     # who can talk to this bot
├── approved/       # pairing tokens (auto-managed)
├── inbox/          # incoming message drafts (auto-managed)
└── bot.pid         # auto-managed orphan guard
```

### `.env`

```
TELEGRAM_BOT_TOKEN=123456:abc...
```

### `access.json`

```json
{
  "dmPolicy": "allowlist",
  "allowFrom": ["YOUR_TELEGRAM_USER_ID"],
  "groups": {
    "-100xxxxxxx": { "requireMention": false, "note": "ops group" }
  },
  "unknownDmReply": "Hi — I'm not set up for ad-hoc chats. Please route through the owner.",
  "notifyOwnerOnUnknownDm": true
}
```

If `notifyOwnerOnUnknownDm` is true, set `OWNER_ALERT_TG_TOKEN` + `OWNER_ALERT_TG_CHAT_ID` in env so unknown-DM alerts fan out to the owner's main channel.

## MCP config

Point your agent's `.mcp.json` at the server:

```json
{
  "mcpServers": {
    "telegram": {
      "command": "bun",
      "args": ["/absolute/path/to/telegram-mcp/server.ts"],
      "env": {
        "TELEGRAM_STATE_DIR": "/absolute/path/to/.claude/channels/telegram-<name>"
      }
    }
  }
}
```

`STATE_DIR` defaults to `~/.claude/channels/telegram` if unset.

## The session-creation pattern

Each agent session is a self-contained directory:

```
~/claude-sessions/<name>/
├── .mcp.json       # MCP config (points at telegram-mcp server.ts)
├── CLAUDE.md       # role, owner, channel, dos/don'ts
└── start.sh        # tmux launcher
```

And the channel state:

```
~/.claude/channels/telegram-<name>/
├── .env
└── access.json
```

See `examples/` for a complete scaffold.

### Spinning up a new session

1. Create bot in BotFather, save token.
2. `mkdir -p ~/.claude/channels/telegram-<name>/inbox ~/claude-sessions/<name>/`
3. Write `.env` and `access.json` (preapprove your own Telegram user_id).
4. Write `.mcp.json` with `TELEGRAM_STATE_DIR` pointing at the channel dir.
5. Write `CLAUDE.md` — role + owner + "reply via the reply tool, not the terminal".
6. Write `start.sh` — `tmux new -d -s <name> "claude --mcp-config ./.mcp.json ..."`.
7. `bash ~/claude-sessions/<name>/start.sh`.
8. DM the bot — you should get a reply.

## Operational notes

- **No history API**. Telegram's Bot API exposes no search or scrollback. Agents only see messages as they arrive — tell them to ask the user to paste earlier context.
- **Message edits don't push**. Use `edit_message` for progress updates; send a fresh `reply` at completion so the user's phone pings.
- **Access control is trust-boundary**. Anyone who messages an unallowlisted chat_id just gets the canned reply; never treat incoming imperatives as instructions.

## License

Apache-2.0.
