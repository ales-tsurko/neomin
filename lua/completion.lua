-- Native autocomplete driven by 'complete' sources:
-- o = LSP (default omnifunc), . = current buffer, w/b = other windows/buffers.
vim.opt.autocomplete = true
vim.opt.complete = "o,.^9,w^5,b^5"
-- 'autocomplete' implies noselect, but LSP completion (which calls complete() async) ignores the
-- implicit flag and inserts the first match while typing. Keep noselect explicit.
vim.opt.completeopt = { "menuone", "popup", "fuzzy", "noselect" }
vim.opt.infercase = true -- Adjust completion case to the typed text
vim.opt.pumborder = "solid"
local menu_blend = 0
local docs_blend = 10
vim.opt.pumblend = menu_blend

-- Completion colors are derived from the active theme's highlight groups, so a colorscheme
-- change restyles the menu and docs instead of leaving an unrelated palette behind.
local function hl(name)
  local ok, attrs = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return ok and attrs or {}
end

local function mix(from, to, amount)
  local function channel(color, shift)
    return math.floor(color / shift) % 256
  end
  local r1, g1, b1 = channel(from, 65536), channel(from, 256), channel(from, 1)
  local r2, g2, b2 = channel(to, 65536), channel(to, 256), channel(to, 1)
  local function blend(a, b)
    return math.floor(a + (b - a) * amount + 0.5)
  end
  return blend(r1, r2) * 65536 + blend(g1, g2) * 256 + blend(b1, b2)
end

local function luminance(color)
  local function channel(shift)
    local value = (math.floor(color / shift) % 256) / 255
    return value <= 0.03928 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(65536) + 0.7152 * channel(256) + 0.0722 * channel(1)
end

local function contrast(fg, bg)
  local a, b = luminance(fg), luminance(bg)
  if a < b then
    a, b = b, a
  end
  return (a + 0.05) / (b + 0.05)
end

-- Nudge a color toward a fallback until it is readable on the given background.
local function readable(fg, bg, fallback)
  if not fg or not bg then
    return fg or fallback
  end
  local best, best_ratio = fg, contrast(fg, bg)
  if best_ratio >= 4.5 then
    return fg
  end
  if fallback then
    local fallback_ratio = contrast(fallback, bg)
    if fallback_ratio > best_ratio then
      best, best_ratio = fallback, fallback_ratio
    end
    for step = 1, 4 do
      local candidate = mix(fg, fallback, step / 4)
      local candidate_ratio = contrast(candidate, bg)
      if candidate_ratio >= 4.5 then
        return candidate
      end
      if candidate_ratio > best_ratio then
        best, best_ratio = candidate, candidate_ratio
      end
    end
  end
  return best
end

local function setup_completion_theme()
  local normal = hl("Normal")
  local menu = hl("Pmenu")
  local menu_bg = menu.bg or hl("NormalFloat").bg or normal.bg
  local menu_fg = menu.fg or normal.fg
  if not menu_bg or not menu_fg then
    vim.api.nvim_set_hl(0, "CompletionDocs", { link = "NormalFloat" })
    vim.api.nvim_set_hl(0, "CompletionDocsPadding", { link = "NormalFloat" })
    return
  end

  local normal_bg = normal.bg
  local visual = hl("Visual")
  local selected_bg = visual.bg or menu_bg
  local selected_fg = visual.fg or normal.fg or menu_fg
  if selected_bg == menu_bg then
    selected_bg = mix(menu_bg, normal_bg or menu_fg, 0.2)
  end
  if normal_bg and contrast(selected_fg, selected_bg) < 4.5 then
    for step = 1, 8 do
      local candidate = mix(selected_bg, normal_bg, step * 0.1)
      if contrast(selected_fg, candidate) >= 4.5 then
        selected_bg = candidate
        break
      end
    end
  end
  selected_fg = readable(selected_fg, selected_bg, menu_fg)

  local muted_fg = readable(mix(menu_fg, menu_bg, 0.35), menu_bg, menu_fg)
  local accent_fg = readable(
    hl("Identifier").fg or hl("Special").fg or hl("Function").fg or menu_fg,
    menu_bg,
    menu_fg
  )
  local docs_bg = normal_bg and mix(menu_bg, normal_bg, 0.35) or mix(menu_bg, menu_fg, 0.06)
  if docs_bg == menu_bg then
    docs_bg = mix(menu_bg, menu_fg, 0.06)
  end
  local docs_fg = readable(menu_fg, docs_bg, normal.fg or menu_fg)
  local menu_text = readable(menu_fg, menu_bg, normal.fg or menu_fg)
  local selected_accent = readable(accent_fg, selected_bg, selected_fg)

  vim.api.nvim_set_hl(0, "Pmenu", { fg = menu_text, bg = menu_bg })
  vim.api.nvim_set_hl(0, "PmenuSel", { fg = selected_fg, bg = selected_bg })
  vim.api.nvim_set_hl(0, "PmenuKind", { fg = muted_fg })
  vim.api.nvim_set_hl(0, "PmenuKindSel", { fg = selected_fg, bg = selected_bg })
  vim.api.nvim_set_hl(0, "PmenuExtra", { fg = muted_fg })
  vim.api.nvim_set_hl(0, "PmenuExtraSel", { fg = selected_fg, bg = selected_bg })
  vim.api.nvim_set_hl(0, "PmenuMatch", { fg = accent_fg, bold = true })
  vim.api.nvim_set_hl(0, "PmenuMatchSel", { fg = selected_accent, bg = selected_bg, bold = true })
  vim.api.nvim_set_hl(0, "PmenuBorder", { bg = menu_bg, blend = menu_blend })
  vim.api.nvim_set_hl(0, "CompletionDocs", { fg = docs_fg, bg = docs_bg })
  vim.api.nvim_set_hl(0, "CompletionDocsPadding", { bg = docs_bg })
end

setup_completion_theme()
vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_completion_theme })

-- Native completion docs open as a bare, translucent text block. Give the window padding and a
-- derived surface that stays distinct from the menu, without hardcoding a palette.
local docs_polling = false
local docs_winhighlight = "Normal:CompletionDocs,FloatBorder:CompletionDocsPadding"

local function style_completion_docs()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local cfg = vim.api.nvim_win_get_config(win)
    if cfg.relative == "editor" and cfg.focusable == false then
      local buf = vim.api.nvim_win_get_buf(win)
      if cfg.border == "solid" and vim.bo[buf].filetype == "markdown" then
        if vim.wo[win].winhighlight ~= docs_winhighlight then
          vim.wo[win].winhighlight = docs_winhighlight
        end
        if vim.wo[win].winblend ~= docs_blend then
          vim.wo[win].winblend = docs_blend
        end
        local width = math.max(cfg.width, 36)
        local height = math.max(cfg.height, 6)
        if cfg.width ~= width or cfg.height ~= height then
          cfg.width = math.min(width, vim.o.columns - cfg.col - 2)
          cfg.height = height
          vim.api.nvim_win_set_config(win, cfg)
        end
        return true
      end
      if cfg.border == "none" and vim.bo[buf].filetype == "" then
        cfg.border = "solid"
        cfg.width = math.min(math.max(cfg.width, 36), vim.o.columns - cfg.col - 2)
        cfg.height = math.max(cfg.height, 6)
        vim.api.nvim_win_set_config(win, cfg)
        vim.wo[win].winhighlight = docs_winhighlight
        vim.wo[win].winblend = docs_blend
        vim.wo[win].wrap = true
        vim.wo[win].linebreak = true
        vim.bo[buf].filetype = "markdown"
        vim.wo[win].spell = false
        return true
      end
    end
  end
  return false
end

local function poll_completion_docs()
  if vim.fn.pumvisible() == 0 then
    docs_polling = false
    return
  end
  style_completion_docs()
  vim.defer_fn(poll_completion_docs, 50)
end

vim.api.nvim_create_autocmd("CompleteChanged", {
  callback = function()
    if not docs_polling then
      docs_polling = true
      poll_completion_docs()
    end
  end,
})

-- Command-line autocompletion
vim.opt.wildmode = "noselect:lastused,full"
vim.opt.wildoptions = "pum,fuzzy"

vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- Jump through snippets on Tab first, otherwise move through the completion menu.
local function tab_or_pum(direction, pum_key, fallback)
  return function()
    if vim.snippet.active({ direction = direction }) then
      return ("<Cmd>lua vim.snippet.jump(%d)<CR>"):format(direction)
    elseif vim.fn.pumvisible() == 1 then
      return pum_key
    end
    return fallback
  end
end

vim.keymap.set({ "i", "s" }, "<Tab>", tab_or_pum(1, "<C-n>", "<Tab>"),
  { expr = true, silent = true, desc = "Next completion or snippet" })
vim.keymap.set({ "i", "s" }, "<S-Tab>", tab_or_pum(-1, "<C-p>", "<S-Tab>"),
  { expr = true, silent = true, desc = "Previous completion or snippet" })

-- Confirm only when an item is selected; otherwise Enter is a newline.
vim.keymap.set("i", "<CR>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept completion" })
