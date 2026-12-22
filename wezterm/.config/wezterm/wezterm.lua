local wezterm = require("wezterm")
local config = wezterm.config_builder()

local triple = wezterm.target_triple
local is_mac = triple:find("darwin") ~= nil
local is_linux = triple:find("linux") ~= nil
local is_windows = triple:find("windows") ~= nil

-- Use the installed fonts.
config.font = wezterm.font_with_fallback({
    { family = "JetBrainsMono Nerd Font Mono", weight = "Regular" },
    "Noto Color Emoji",
})

if is_mac then
	config.font_size = 14
else
	config.font_size = 10
end

config.line_height = 1.0
config.harfbuzz_features = { "calt=0", "clig=0", "liga=0" }
config.freetype_load_target = "Normal"
config.freetype_render_target = "Normal"

config.color_scheme = 'iceberg-dark'
config.force_reverse_video_cursor = true

config.initial_rows = 45
config.initial_cols = 180
config.window_decorations = "TITLE | RESIZE"
-- GNOME's Blur My Shell supplies the blur behind this translucent background.
config.window_background_opacity = 0.98
config.text_background_opacity = 1.0
config.window_padding = { left = 12, right = 12, top = 12, bottom = 12 }
config.window_close_confirmation = "NeverPrompt"

-- Keep the default renderer and frame timing.
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.show_tab_index_in_tab_bar = false
config.use_fancy_tab_bar = false

-- Standard WezTerm shortcuts include Ctrl+Shift+V to paste.
-- Leave Ctrl+V available to applications running inside the terminal.
-- Keep the header and window controls in sync with the selected theme.
local theme = wezterm.color.get_builtin_schemes()[config.color_scheme]
config.window_frame = {
    active_titlebar_bg = theme.background,
    inactive_titlebar_bg = theme.background,
    active_titlebar_fg = theme.foreground,
    inactive_titlebar_fg = theme.foreground,
    button_bg = theme.background,
    button_fg = theme.foreground,
    button_hover_bg = theme.selection_bg,
    button_hover_fg = theme.selection_fg,
    font = config.font,
    font_size = config.font_size,
}

return config
