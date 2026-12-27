-- Black and white like the rest of the desktop. The colours are in colors/mono.lua,
-- square borders for most popups are set by winborder in config/options.lua.
return {
  { "LazyVim/LazyVim", opts = { colorscheme = "mono" } },

  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local function fg(group)
        return ("#%06x"):format(vim.api.nvim_get_hl(0, { name = group, link = false }).fg or 0xffffff)
      end
      local function bg(group)
        return ("#%06x"):format(vim.api.nvim_get_hl(0, { name = group, link = false }).bg or 0)
      end
      local normal = {
        a = { fg = fg("IncSearch"), bg = bg("IncSearch"), gui = "bold" },
        b = { fg = fg("Pmenu"), bg = bg("Visual") },
        c = { fg = fg("Comment"), bg = "NONE" },
      }
      opts.options.theme = {
        normal = normal,
        inactive = { a = normal.c, b = normal.c, c = normal.c },
      }
      opts.options.section_separators = ""
      opts.options.component_separators = ""
    end,
  },

  -- These two set rounded borders themselves
  {
    "folke/noice.nvim",
    opts = {
      views = {
        cmdline_popup = { border = { style = "single" } },
        cmdline_input = { border = { style = "single" } },
        popupmenu = { border = { style = "single" } },
        cmdline_popupmenu = { border = { style = "single" } },
        confirm = { border = { style = "single" } },
      },
    },
  },
  { "folke/which-key.nvim", opts = { win = { border = "single" } } },
}
