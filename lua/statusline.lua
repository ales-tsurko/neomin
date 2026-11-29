-- Flat, plugin-free statusline. Only the mode and diagnostics carry color.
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
  local left = join { mode(), cwd(), branch(), "%#StatusLineFile#%<%f%( %m%)%##" }
  local right = join { filetype(), vim.diagnostic.status(), "%l:%c" }
  return " " .. left .. "%=" .. right .. " "
end

vim.opt.statusline = "%!v:lua.require'statusline'.render()"
vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE", fg = "Grey" })
vim.api.nvim_set_hl(0, "StatusLineFile", { link = "Normal" })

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

return { render = render }
