-- One shell in a split that keeps running while its window is hidden.
local M = {}

local buf
local win

local function open()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  else
    vim.cmd("botright 12split")
    win = vim.api.nvim_get_current_win()
    if buf and vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_win_set_buf(win, buf)
    else
      vim.cmd("terminal")
      buf = vim.api.nvim_get_current_buf()
      vim.bo[buf].bufhidden = "hide"
      -- A terminal is not a file: keep it out of the buffer line.
      vim.bo[buf].buflisted = false
    end
  end
  vim.cmd.startinsert()
end

function M.toggle()
  if vim.api.nvim_get_mode().mode == "t" then
    vim.cmd.stopinsert()
  end
  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_hide, win)
  else
    open()
  end
end

vim.api.nvim_create_user_command("TerminalToggle", M.toggle, { desc = "Toggle terminal" })

return M
