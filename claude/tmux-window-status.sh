#!/usr/bin/env bash
# Mark the tmux window a Claude Code session lives in, so idle/waiting
# windows are visible at a glance in the status bar.
#
# Usage: tmux-window-status.sh <emoji|clear>
#   Invoked from Claude Code hooks (Stop / Notification / UserPromptSubmit).
#   Sets the window-level user option @claude_status, which ~/.tmux.conf
#   renders before the window name (#W) via Catppuccin.
#
# Safe to call outside tmux (no-op). Targets the window by $TMUX_PANE so it
# works regardless of which window/session is currently active.

set -u

[ -z "${TMUX_PANE:-}" ] && exit 0          # not running inside tmux
command -v tmux >/dev/null 2>&1 || exit 0  # tmux not on PATH

arg="${1:-}"

case "$arg" in
  notify)
    # Claude Code's Notification event covers BOTH a blocking permission
    # prompt and the ~60s "waiting for your input" idle nudge. Read the event
    # JSON from stdin and only raise the 🔔 (needs-you-now) flag for a real
    # permission prompt; the idle nudge just means "your turn" → ✅.
    payload="$(cat 2>/dev/null)"
    case "$payload" in
      *permission*) glyph="🔔" ;;
      *)            glyph="✅" ;;
    esac
    tmux set-option -w -t "$TMUX_PANE" @claude_status "$glyph " 2>/dev/null || true
    ;;
  ""|clear)
    tmux set-option -wu -t "$TMUX_PANE" @claude_status 2>/dev/null || true
    ;;
  *)
    tmux set-option -w -t "$TMUX_PANE" @claude_status "$arg " 2>/dev/null || true
    ;;
esac

exit 0
