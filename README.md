# dotfiles

My terminal environment in one place: tmux, WezTerm, iTerm2, and a Claude Code
window-status notification feature. `setup.sh` installs the tools and links every
config into place, so a new Mac is one clone + one command away from my setup.

## Install (new machine)

```bash
git clone <this-repo-url> ~/dotfiles
~/dotfiles/setup.sh
```

`setup.sh` is idempotent — safe to re-run any time. It will:

1. `brew bundle` the tools in [`Brewfile`](./Brewfile) (skip with `--no-install`).
2. Symlink the configs into their canonical locations (backing up anything already
   there to `*.bak-<timestamp>`).
3. Merge the Claude hooks into `~/.claude/settings.json` **without** touching your
   other Claude settings (theme, plugins, etc.).
4. Point iTerm2 at this repo's prefs folder.

Then restart tmux / WezTerm / iTerm2 to load.

## What's here

| Path | Linked to | Notes |
|------|-----------|-------|
| `tmux/.tmux.conf` | `~/.tmux.conf` | symlink. Plugins auto-install via TPM on first tmux launch. |
| `wezterm/wezterm.lua` | `~/.config/wezterm/wezterm.lua` | symlink. |
| `claude/tmux-window-status.sh` | `~/.claude/tmux-window-status.sh` | symlink. Marks tmux windows by Claude session state. |
| `claude/hooks.json` | merged into `~/.claude/settings.json` | **not** a symlink — only the `hooks` block is managed here. |
| `iterm2/com.googlecode.iterm2.plist` | iTerm "custom prefs folder" | iTerm reads/writes here directly (binary plist). |

## Claude Code window-status feature

Marks each tmux window with a glyph reflecting its Claude session state, so you can
see at a glance which windows need you:

- 🔄 working · ✅ your turn / done (incl. idle) · 🔔 blocked on a permission prompt · (cleared) on session end

Driven by hooks in `~/.claude/settings.json` calling `tmux-window-status.sh`, which
sets a per-window `@claude_status` tmux option that `.tmux.conf` renders before the
window name (Catppuccin `@catppuccin_window_text`).

## iTerm2 — one manual step

iTerm uses a "load preferences from a custom folder" mode (set automatically by
`setup.sh`). For your changes to round-trip back into this repo, enable auto-save **once**:

> iTerm2 → Settings → General → Settings → **Save changes to folder automatically**

Then **quit and reopen iTerm2** so it picks up the custom folder. The plist is binary,
so `git diff` on it won't be human-readable — that's expected.

## Editing

Because configs are symlinked, edit the files **in this repo** and changes take effect
live (reload tmux with `prefix + r`). Commit and push to sync to other machines.
