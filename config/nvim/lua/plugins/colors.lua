-- Colors from the VS Code theme "Agentic Anthracite".
-- The editor background is left clear so Ghostty's color, opacity and blur show through.
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = { sidebars = "transparent", floats = "dark" },
      on_colors = function(c)
        c.bg_dark = "#151719"
        c.bg_float = "#151719"
        c.bg_popup = "#151719"
        c.bg_statusline = "#151719"
        c.bg_highlight = "#24282b"
        c.fg = "#CCDBE3"
        c.blue = "#82AAFF"
        c.green = "#C3E88D"
        c.yellow = "#FFCB6B"
        c.red = "#f07178"
        c.magenta = "#C792EA"
        c.cyan = "#89DDFF"
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
  -- Snacks paints terminals with NormalFloat (solid). Use the clear editor background for Claude.
  {
    "coder/claudecode.nvim",
    opts = {
      terminal = {
        snacks_win_opts = { wo = { winhighlight = "Normal:Normal,NormalNC:NormalNC" } },
      },
    },
  },
}
