#!/usr/bin/env bash
# ============================================================================
#  setup.sh — install this terminal environment on a machine.
#
#  Safe to re-run (idempotent). Symlinks configs into their canonical
#  locations, merges the Claude Code hooks into ~/.claude/settings.json
#  (preserving your other settings), and points iTerm2 at the repo's prefs.
#
#  Usage:
#    ./setup.sh              # brew bundle (install tools) + link everything
#    ./setup.sh --no-install # skip brew bundle, just link/merge configs
# ============================================================================
set -euo pipefail

# Resolve the repo dir from this script's own location (works post-clone anywhere).
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
NO_INSTALL=0
[ "${1:-}" = "--no-install" ] && NO_INSTALL=1

info() { printf '  %s\n' "$*"; }
head() { printf '\n\033[1m%s\033[0m\n' "$*"; }

# ----------------------------------------------------------------------------
# link <source-in-repo> <target-path>
#   Idempotent symlink. Backs up an existing real file/dir to *.bak-<stamp>.
#   Skips if the correct symlink already exists.
# ----------------------------------------------------------------------------
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    info "ok    $dst -> already linked"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak-$STAMP"
    info "backup $dst -> $dst.bak-$STAMP"
  fi
  ln -sfn "$src" "$dst"
  info "link  $dst -> $src"
}

# ----------------------------------------------------------------------------
# 1. Install tools (Homebrew)
# ----------------------------------------------------------------------------
head "1. Tools"
if [ "$NO_INSTALL" = 1 ]; then
  info "skipped (--no-install)"
elif command -v brew >/dev/null 2>&1; then
  brew bundle --file="$DOTFILES/Brewfile"
else
  info "Homebrew not found — install from https://brew.sh, then re-run, or use --no-install"
fi

# ----------------------------------------------------------------------------
# 2. Symlink self-contained configs
# ----------------------------------------------------------------------------
head "2. Config symlinks"
link "$DOTFILES/tmux/.tmux.conf"               "$HOME/.tmux.conf"
link "$DOTFILES/wezterm/wezterm.lua"           "$HOME/.config/wezterm/wezterm.lua"
chmod +x "$DOTFILES/claude/tmux-window-status.sh"
link "$DOTFILES/claude/tmux-window-status.sh"  "$HOME/.claude/tmux-window-status.sh"

# ----------------------------------------------------------------------------
# 3. Merge Claude Code hooks into settings.json (NOT a symlink — the file also
#    holds machine/user state like theme + enabledPlugins, which we preserve).
#    The repo fully owns the .hooks block.
# ----------------------------------------------------------------------------
head "3. Claude hooks"
SETTINGS="$HOME/.claude/settings.json"
mkdir -p "$HOME/.claude"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp="$(mktemp)"
jq --slurpfile h "$DOTFILES/claude/hooks.json" '.hooks = $h[0].hooks' "$SETTINGS" > "$tmp"
mv "$tmp" "$SETTINGS"
info "merged hooks into $SETTINGS (other keys preserved)"

# ----------------------------------------------------------------------------
# 4. Point iTerm2 at the repo's prefs folder (macOS only).
#    iTerm reads/writes com.googlecode.iterm2.plist there. You still need to
#    enable "Save changes to folder automatically" once in iTerm (see README).
# ----------------------------------------------------------------------------
head "4. iTerm2 prefs folder"
if [ "$(uname)" = "Darwin" ] && [ -d "$DOTFILES/iterm2" ]; then
  defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES/iterm2"
  defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
  info "iTerm2 -> $DOTFILES/iterm2 (restart iTerm; enable auto-save — see README)"
else
  info "skipped (not macOS or no iterm2/ dir)"
fi

head "Done."
info "Restart tmux (or: tmux source-file ~/.tmux.conf), WezTerm, and iTerm2 to load."
info "Any replaced files were backed up with a .bak-$STAMP suffix."
