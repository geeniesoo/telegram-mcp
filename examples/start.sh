#!/bin/bash
# Example session launcher. Adjust NAME, paths, and the `claude` CLI flags
# for your agent. This uses Claude Code — for Kimi or others, replace the
# launch command accordingly.
export PATH="/opt/homebrew/bin:$HOME/.local/bin:$HOME/.bun/bin:$PATH"

NAME="myagent"
SESSION_DIR="$HOME/claude-sessions/$NAME"

tmux kill-session -t "$NAME" 2>/dev/null
tmux new-session -d -s "$NAME" -c "$SESSION_DIR" \
    "claude --strict-mcp-config --mcp-config ./.mcp.json --dangerously-load-development-channels server:telegram; bash"

sleep 3
tmux send-keys -t "$NAME" Enter
