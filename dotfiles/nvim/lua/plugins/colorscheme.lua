-- Neovim's built-in monochrome "quiet" on the terminal's black background
return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        vim.o.background = "dark"
        vim.cmd.colorscheme("quiet")
        for _, group in ipairs({ "Normal", "NonText", "EndOfBuffer" }) do
          vim.cmd.highlight(group .. " guibg=NONE ctermbg=NONE")
        end
      end,
    },
  },
}
