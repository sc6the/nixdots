-- Black and white, on top of Neovim's built-in "quiet". The colours come from the
-- palette in theme.nix (Stylix writes it to /etc/stylix/palette.json on rebuild).
vim.o.background = "dark"
vim.cmd("runtime! colors/quiet.vim colors/quiet.lua")
vim.g.colors_name = "mono"

local file = io.open("/etc/stylix/palette.json")
if not file then
  return -- no Stylix: plain quiet
end
local palette = vim.json.decode(file:read("*a"))
file:close()
local function c(base)
  return "#" .. palette["base" .. base]
end

local dark, grey, mid, light, text, white = c("02"), c("03"), c("04"), c("05"), c("06"), c("07")
local black, darker = c("00"), c("01")
local red, yellow, green, blue = c("08"), c("0A"), c("0B"), c("0D")

local selected = { fg = white, bg = dark, bold = true }
local inverted = { fg = black, bg = white, bold = true }
local match = { fg = white, bold = true, underline = true } -- same as fzf and grep

local groups = {
  -- Text; no background, so the terminal's shows through
  Normal = { fg = text },
  NonText = { fg = grey },
  EndOfBuffer = { fg = grey },
  Comment = { fg = mid },
  LineNr = { fg = grey },
  CursorLineNr = { fg = white, bold = true },
  CursorLine = { bg = darker },
  CursorColumn = { bg = darker },
  ColorColumn = { bg = darker },
  Folded = { fg = mid, bg = darker },
  Title = { fg = white, bold = true },
  Visual = { bg = dark },
  MatchParen = { fg = white, bold = true, underline = true },
  Todo = { fg = white, bold = true },
  Error = { fg = red, bold = true },
  ErrorMsg = { fg = red },
  WarningMsg = { fg = yellow },
  OkMsg = { fg = green },
  WinSeparator = { fg = grey },

  -- Search
  Search = match,
  IncSearch = inverted,
  CurSearch = inverted,
  Substitute = inverted,
  QuickFixLine = selected,
  FlashLabel = inverted,

  -- Popups and menus
  NormalFloat = { fg = text },
  FloatBorder = { fg = grey },
  FloatTitle = { fg = white, bold = true },
  FloatFooter = { fg = mid },
  Pmenu = { fg = light },
  PmenuExtra = { fg = mid },
  PmenuKind = { fg = mid },
  PmenuSel = selected,
  PmenuExtraSel = { fg = light, bg = dark },
  PmenuKindSel = { fg = light, bg = dark },
  PmenuMatch = match,
  PmenuMatchSel = { fg = white, bg = dark, bold = true, underline = true },
  PmenuSbar = { bg = darker },
  PmenuThumb = { bg = grey },
  WildMenu = selected,
  SnacksPickerMatch = match,
  SnacksPickerListCursorLine = selected,

  -- Bars
  StatusLine = { fg = light },
  StatusLineNC = { fg = grey },
  TabLine = { fg = mid },
  TabLineFill = {},
  TabLineSel = { fg = white, bold = true },

  -- Muted colours only where they mean something
  DiagnosticError = { fg = red },
  DiagnosticWarn = { fg = yellow },
  DiagnosticInfo = { fg = blue },
  DiagnosticHint = { fg = mid },
  DiagnosticOk = { fg = green },
  DiagnosticUnderlineError = { sp = red, undercurl = true },
  DiagnosticUnderlineWarn = { sp = yellow, undercurl = true },
  DiagnosticUnderlineInfo = { sp = blue, undercurl = true },
  DiagnosticUnderlineHint = { sp = mid, undercurl = true },
  DiagnosticUnderlineOk = { sp = green, undercurl = true },
  DiagnosticDeprecated = { sp = red, strikethrough = true },
  SpellBad = { sp = red, undercurl = true },
  SpellCap = { sp = blue, undercurl = true },
  SpellLocal = { sp = mid, undercurl = true },
  SpellRare = { sp = mid, undercurl = true },
  DiffAdd = { fg = green, bg = darker },
  DiffChange = { fg = blue, bg = darker },
  DiffDelete = { fg = red, bg = darker },
  DiffText = { fg = white, bg = dark, bold = true },
  Added = { fg = green },
  Changed = { fg = blue },
  Removed = { fg = red },
}

-- File icons in one grey
for _, name in ipairs({ "Azure", "Blue", "Cyan", "Green", "Grey", "Orange", "Purple", "Red", "Yellow" }) do
  groups["MiniIcons" .. name] = { fg = mid }
end

for name, hl in pairs(groups) do
  vim.api.nvim_set_hl(0, name, hl)
end
