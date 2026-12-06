-- Flat, plugin-free statusline. Color is reserved for the mode, diagnostics,
-- and the LSP button's transient feedback.
local lsp_switch = require "lib.lsp-switch"

local lsp_icons = { on = "\u{f06a5}", off = "\u{f06a6}" }
local lsp_hovered = false
local lsp_pressed = false
local lsp_button_width = 2
  + math.max(vim.fn.strdisplaywidth(lsp_icons.on), vim.fn.strdisplaywidth(lsp_icons.off))

local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

local modes = {
  n = { "N", "DiagnosticOk" },
  i = { "I", "DiagnosticInfo" },
  v = { "V", "DiagnosticWarn" },
  V = { "V", "DiagnosticWarn" },
  ["\22"] = { "V", "DiagnosticWarn" }, -- CTRL-V
  s = { "S", "DiagnosticWarn" },
  S = { "S", "DiagnosticWarn" },
  R = { "R", "DiagnosticError" },
  c = { "C", "DiagnosticHint" },
  t = { "T", "DiagnosticHint" },
  ["!"] = { "!", "DiagnosticError" },
}

local function mode()
  local m = vim.api.nvim_get_mode().mode
  local entry = modes[m:sub(1, 1)]
  local letter, group = m:sub(1, 1):upper(), "DiagnosticWarn"
  if entry then
    letter, group = entry[1], entry[2]
  end
  return "%#" .. group .. "Bold#" .. letter .. "%##"
end

local function cwd()
  local name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
  return "\u{f07b} " .. esc(name ~= "" and name or "/")
end

local function branch()
  local head = vim.b.gitsigns_head
  if not head or head == "" then
    return ""
  end
  return "\u{e725} " .. esc(head)
end

local function filetype()
  local ft = vim.bo.filetype
  if ft == "" then
    ft = vim.bo.buftype
  end
  if ft == "" then
    return ""
  end
  local icon = ""
  local ok, devicons = pcall(require, "nvim-web-devicons")
  if ok then
    local devicon = devicons.get_icon_by_filetype(ft, { default = true })
    if devicon and devicon ~= "" then
      icon = devicon .. " "
    end
  end
  return icon .. esc(ft)
end

local function lsp_icon()
  return lsp_switch.is_enabled() and lsp_icons.on or lsp_icons.off
end

local function lsp_button()
  local group = "StatusLine"
  if lsp_pressed then
    group = "StatusLineLspPress"
  elseif lsp_hovered then
    group = "StatusLineLspHover"
  end
  return ("%%#%s#%%@v:lua.require'lib.statusline'.lsp_click@ %s %%X%%##"):format(group, lsp_icon())
end

local function lsp_click()
  -- Click regions expose no press/release state, so flash a pressed style.
  lsp_pressed = true
  lsp_switch.toggle()
  vim.defer_fn(function()
    lsp_pressed = false
    vim.cmd.redrawstatus()
  end, 100)
end

local function lsp_hover()
  -- The button is the last statusline item, so its position is fixed from the right edge.
  local mouse = vim.fn.getmousepos()
  local over = mouse.screenrow == vim.o.lines - vim.o.cmdheight
    and mouse.screencol >= vim.o.columns - lsp_button_width
    and mouse.screencol < vim.o.columns
  if over ~= lsp_hovered then
    lsp_hovered = over
    vim.cmd.redrawstatus()
  end
end

-- A terminal buffer's name is its full term:// URI, and the filetype already
-- says "terminal", so leave the name out.
local function filename()
  if vim.bo.buftype == "terminal" then
    return ""
  end
  return "%#StatusLineFile#%<%f%( %m%)%##"
end

local function join(parts)
  local out = {}
  for _, part in ipairs(parts) do
    if part ~= "" then
      out[#out + 1] = part
    end
  end
  return table.concat(out, "  ")
end

local function render()
  local left = join { mode(), cwd(), branch(), filename() }
  local right = join { filetype(), vim.diagnostic.status(), "%l:%c", lsp_button() }
  return " " .. left .. "%=" .. right .. " "
end

vim.opt.statusline = "%!v:lua.require'lib.statusline'.render()"
vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE", fg = "Grey" })
-- Terminal windows use StatusLineTerm instead, which the colorscheme leaves opaque.
vim.api.nvim_set_hl(0, "StatusLineTerm", { link = "StatusLine" })
vim.api.nvim_set_hl(0, "StatusLineFile",
  { fg = vim.api.nvim_get_hl(0, { name = "Normal" }).fg, bg = "NONE" })
vim.api.nvim_set_hl(0, "DiffviewStatusLine", { bg = "NONE", fg = "Grey" })
vim.api.nvim_set_hl(0, "DiffviewStatusLineNC", { bg = "NONE", fg = "Grey" })
vim.api.nvim_set_hl(0, "StatusLineLspHover", {
  fg = vim.api.nvim_get_hl(0, { name = "Normal" }).fg,
  bg = vim.api.nvim_get_hl(0, { name = "Visual" }).bg,
})
vim.api.nvim_set_hl(0, "StatusLineLspPress", { reverse = true })

-- Click regions have no hover state; track it from mouse moves. This is an
-- internal statusline hook, so it lives here rather than in keybindings.lua.
vim.keymap.set({ "n", "i", "v" }, "<MouseMove>", lsp_hover,
  { silent = true, desc = "Statusline hover" })

-- Bold copies of the diagnostic groups, used for the mode indicator.
-- Snapshot at startup: restart after changing the colorscheme.
for _, group in ipairs {
  "DiagnosticOk",
  "DiagnosticInfo",
  "DiagnosticWarn",
  "DiagnosticError",
  "DiagnosticHint",
} do
  local hl = vim.api.nvim_get_hl(0, { name = group })
  hl.bold = true
  vim.api.nvim_set_hl(0, group .. "Bold", hl)
end

return { render = render, lsp_click = lsp_click }
