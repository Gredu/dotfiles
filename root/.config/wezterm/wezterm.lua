local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.color_scheme = 'Hybrid'
config.colors = {
  cursor_bg = 'orange',
  cursor_border = 'orange'
}

-- MonoLisa on hi-res screens; on low-res ones it blurs, so use the Cozette
-- bitmap font there instead. The choice is made per window from its dpi:
-- macOS reports 144 on Retina and 72 on regular screens, Linux usually 96.
config.font_size = 10.0
config.font = wezterm.font('MonoLisa Nerd Font Mono')
config.line_height = 1.2

local function apply_font_for_dpi(window)
  local dpi = window:get_dimensions().dpi
  local overrides = window:get_config_overrides() or {}
  local font_size = nil
  if dpi < 110 then
    -- Size that renders Cozette at its native 13px (13.0 at 72, 9.75 at 96)
    font_size = 13 * 72 / dpi
  end
  if overrides.font_size == font_size
    and overrides.line_height == (font_size and 1.0 or nil) then
    return
  end
  if font_size then
    overrides.font_size = font_size
    overrides.line_height = 1.0
    overrides.freetype_load_target = 'Light'
    overrides.freetype_render_target = 'Light'
    overrides.font = wezterm.font_with_fallback({
      'Cozette',
      { family = 'Symbols Nerd Font Mono', scale = 0.7 },
      'Noto Color Emoji', -- emojis Cozette doesn't have (e.g. in the gfai chat)
    })
  else
    overrides.font_size = nil
    overrides.line_height = nil
    overrides.freetype_load_target = nil
    overrides.freetype_render_target = nil
    overrides.font = nil
  end
  window:set_config_overrides(overrides)
end

wezterm.on('window-config-reloaded', apply_font_for_dpi)
wezterm.on('window-resized', apply_font_for_dpi)

config.window_decorations = 'RESIZE'
config.use_fancy_tab_bar = false
config.show_new_tab_button_in_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.tab_max_width = 50

config.max_fps = 120

local act = wezterm.action

local is_mac = wezterm.target_triple:find('darwin')
-- On Mac, ALT (Option) types special characters (e.g. ALT+2 = @).
-- Use CMD as the primary modifier on Mac to avoid conflicts.
local mod = is_mac and 'CMD' or 'ALT'

config.keys = {

  { key = 'k', mods = 'ALT', action = act.ActivateTabRelative(-1) },
  { key = 'j', mods = 'ALT', action = act.ActivateTabRelative(1) },

  { key = 'v', mods = 'ALT', action = act.SplitHorizontal{ domain = 'CurrentPaneDomain' } },
  { key = 's', mods = 'ALT', action = act.SplitVertical{ domain = 'CurrentPaneDomain' } },
  { key = 'w', mods = 'ALT', action = act.CloseCurrentPane{ confirm = true } },

  { key = 'o', mods = 'ALT', action = act.TogglePaneZoomState },

  -- Conflicts with Yabai
  -- { key = 'phys:Space', mods = 'SHIFT|CTRL', action = act.QuickSelect },

  { key = 'k', mods = 'SHIFT|CTRL|ALT', action = act.MoveTabRelative(-1) },
  { key = 'j', mods = 'SHIFT|CTRL|ALT', action = act.MoveTabRelative(1) },
  { key = 'u', mods = 'SHIFT|CTRL', action = act.ScrollByPage(-1) },
  { key = 'd', mods = 'SHIFT|CTRL', action = act.ScrollByPage(1) },

  { key = "h", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Left", 5 }), },
  { key = "l", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Right", 5 }), },
  { key = "j", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Down", 5 }), },
  { key = "k", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Up", 5 }), },

  { key = 'l', mods = 'SHIFT|ALT|CTRL|SUPER', action = act.AdjustPaneSize{ 'Right', 1 } },
  { key = 'k', mods = 'SHIFT|ALT|CTRL|SUPER', action = act.AdjustPaneSize{ 'Up', 1 } },
  { key = 'j', mods = 'SHIFT|ALT|CTRL|SUPER', action = act.AdjustPaneSize{ 'Down', 1 } },
  { key = 'h', mods = 'SHIFT|ALT|CTRL|SUPER', action = act.AdjustPaneSize{ 'Left', 1 } },

  { key = 't', mods = 'ALT', action = act.SpawnTab 'CurrentPaneDomain' },

  -- CTRL+Enter or SHIFT+Enter = line break in the gfai chat
  -- (~/Projects/personal/gfai). The chat sets the user var gfai_chat=1 while
  -- running; other apps get the normal key.
  {
    key = 'Enter',
    mods = 'CTRL',
    action = wezterm.action_callback(function(win, pane)
      if pane:get_user_vars().gfai_chat == '1' then
        win:perform_action(act.SendString '\x1b\r', pane)
      else
        win:perform_action(act.SendKey { key = 'Enter', mods = 'CTRL' }, pane)
      end
    end),
  },
  {
    key = 'Enter',
    mods = 'SHIFT',
    action = wezterm.action_callback(function(win, pane)
      if pane:get_user_vars().gfai_chat == '1' then
        win:perform_action(act.SendString '\x1b\r', pane)
      else
        win:perform_action(act.SendKey { key = 'Enter', mods = 'SHIFT' }, pane)
      end
    end),
  },

  -- Label every URL on screen; typing its label opens it in the default browser (like qutebrowser's f)
  {
    key = 'f',
    mods = 'ALT',
    action = act.QuickSelectArgs {
      label = 'open url',
      patterns = { 'https?://\\S+' },
      action = wezterm.action_callback(function(window, pane)
        local url = window:get_selection_text_for_pane(pane)
        wezterm.open_with(url)
      end),
    },
  },
}

-- CTRL+hjkl moves and ALT+arrows resizes across WezTerm panes and Neovim splits.
-- Pairs with smart-splits.nvim + backend-wezterm in Neovim. Must come after config.keys is set.
local smart_splits = wezterm.plugin.require('https://github.com/smart-splits-nvim/backend-wezterm')
smart_splits.apply_to_config(config, {
  direction_keys = {
    move = { 'h', 'j', 'k', 'l' },
    resize = { 'LeftArrow', 'DownArrow', 'UpArrow', 'RightArrow' },
  },
  modifiers = { move = 'CTRL', resize = 'ALT' },
})

-- Jump to tab i; if already on it, toggle back to the previously active tab
for i = 1, 8 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = mod,
    action = wezterm.action_callback(function(win, pane)
      for _, t in ipairs(win:mux_window():tabs_with_info()) do
        if t.is_active and t.index == i - 1 then
          win:perform_action(act.ActivateLastTab, pane)
          return
        end
      end
      win:perform_action(act.ActivateTab(i - 1), pane)
    end),
  })
end

-- Plugins
-- -------

-- Tabline
local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")

tabline.setup({
  options = {
    icons_enabled = true,
    theme = 'Hybrid',
    theme_overrides = {
      tab = {
        active = { fg = '#b6bcba', bg = '#161719' },
        inactive = { fg = '#6491b3', bg = '#30343a' },
      },
    },
    section_separators = '',
    component_separators = '',
    tab_separators = '',
  },
  sections = {
    tabline_a = {{  'mode', fmt = function(str) return str:sub(1,1) end }},
    tabline_b = { '' },
    tabline_c = { '' },
    tab_active = { 'index',
      { 'process', padding = { left = 0, right = 0 } },
      { 'cwd' },
      { 'zoomed', padding = 0, icon = wezterm.nerdfonts.md_square_rounded },
    },
    tab_inactive = { 'index',
      { 'process', padding = { left = 0, right = 0 } },
      { 'cwd' },
      { 'zoomed', padding = 0, icon = wezterm.nerdfonts.md_square_rounded },
    },
    tabline_x = { '' },
    tabline_y = { '' },
    tabline_z = { '' },
  },
  extensions = {},
})

return config
