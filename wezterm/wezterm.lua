-- ~/.config/wezterm/wezterm.lua
--
-- WezTerm acts as a *host* terminal: styling, fonts, and window behavior.
-- tmux (installed separately) owns multiplexing -- panes, windows, sessions,
-- and their navigation -- so this config deliberately avoids leader keys and
-- pane/tab keybindings that would collide with a tmux prefix.
--
-- Everything here also works great standalone until tmux is set up.

local wezterm = require 'wezterm'
local act = wezterm.action

-- config_builder gives clearer error messages and validates field names.
local config = wezterm.config_builder()

-- ============================================================================
-- Appearance / colors
-- ============================================================================

config.color_scheme = 'Catppuccin Mocha'

-- Subtle "glass": slight translucency + strong macOS blur. Tuned so text stays
-- crisp (opacity high, blur does the heavy lifting visually).
config.window_background_opacity = 0.92
config.macos_window_background_blur = 20

-- Frame: draw macOS traffic-light buttons into a slim top strip, no native
-- title bar. Compact + custom while keeping clickable close/minimize/zoom.
config.window_decorations = 'INTEGRATED_BUTTONS | RESIZE'
config.integrated_title_button_style = 'MacOsNative'

-- No WezTerm tab bar / status -- tmux provides the bottom status line. The top
-- strip stays clean (just the window buttons).
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.show_new_tab_button_in_tab_bar = false

-- Breathing room around the text. Extra top padding clears the integrated
-- traffic-light buttons, which float over the first row when the tab bar is
-- hidden (INTEGRATED_BUTTONS draws them into the otherwise-hidden tab strip).
config.window_padding = { left = 14, right = 14, top = 48, bottom = 10 }

-- If you ever do split inside WezTerm, gently dim the inactive pane.
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.75 }

-- ============================================================================
-- Fonts
-- ============================================================================

-- Maple Mono (Nerd Font) with its full personality: ligatures + cursive italic.
-- WezTerm auto-appends its bundled Nerd Font symbols + emoji as fallback.
config.font = wezterm.font_with_fallback {
  { family = 'Maple Mono NF', weight = 'Regular' },
  'Symbols Nerd Font Mono',
}
config.font_size = 14.0
config.line_height = 1.1

-- Ligatures ON (contextual alternates drive Maple's arrows/operators).
config.harfbuzz_features = { 'calt=1', 'clig=1', 'liga=1' }

-- Use Maple's cursive italic for italic text (comments, etc.).
config.font_rules = {
  {
    italic = true,
    intensity = 'Normal',
    font = wezterm.font { family = 'Maple Mono NF', italic = true },
  },
}

-- ============================================================================
-- Cursor
-- ============================================================================

config.default_cursor_style = 'BlinkingBar'
config.cursor_blink_rate = 600
config.cursor_blink_ease_in = 'EaseInOut'
config.cursor_blink_ease_out = 'EaseInOut'
config.animation_fps = 60 -- smooth fade rather than a hard on/off blink

-- ============================================================================
-- Keyboard
-- ============================================================================

-- Left Option behaves as Alt so shell shortcuts fire (Opt+B/F/D, Opt+. , ...).
-- Right Option still composes accented characters (e, n, ...).
config.send_composed_key_when_left_alt_is_pressed = false
config.send_composed_key_when_right_alt_is_pressed = true

-- Keep all WezTerm defaults (Cmd+F search, Cmd+/- font size, Cmd+C/V,
-- Ctrl+Shift+P command palette, ...). Only add explicit Opt+Arrow word-jump so
-- it reliably moves by word in zsh regardless of shell defaults.
config.keys = {
  -- Opt+Left  -> backward-word (ESC b)
  { key = 'LeftArrow', mods = 'OPT', action = act.SendKey { key = 'b', mods = 'ALT' } },
  -- Opt+Right -> forward-word  (ESC f)
  { key = 'RightArrow', mods = 'OPT', action = act.SendKey { key = 'f', mods = 'ALT' } },
  -- Shift+Enter -> insert a newline in TUI apps (Claude Code, REPLs) without
  -- submitting. WezTerm flattens Shift+Enter to a bare CR unless the kitty
  -- keyboard protocol is on, so instead send Meta+Enter (ESC + CR) -- the same
  -- bytes Opt+Enter produces -- which those apps treat as "newline". Passes
  -- straight through tmux as ordinary bytes; no extended-keys plumbing needed.
  { key = 'Enter', mods = 'SHIFT', action = act.SendString '\x1b\r' },
}

-- ============================================================================
-- Behavior
-- ============================================================================

-- Full terminal features (undercurl, styled underlines, accurate truecolor).
-- Requires the wezterm terminfo entry (installed locally; for SSH targets, push
-- it once with:  infocmp -x wezterm | ssh you@host -- tic -x -o '~/.terminfo' - )
config.term = 'wezterm'

-- Quiet: no system beep, just a subtle visual flash on the cursor.
config.audible_bell = 'Disabled'
config.visual_bell = {
  fade_in_function = 'EaseIn',
  fade_in_duration_ms = 75,
  fade_out_function = 'EaseOut',
  fade_out_duration_ms = 150,
  target = 'CursorColor',
}

-- Generous local scrollback (tmux will usually own this once installed).
config.scrollback_lines = 10000

-- Managed via Homebrew -- skip the built-in update check.
config.check_for_updates = false

return config
