-- One session per directory: a native mksession file plus scope.nvim's per-tab
-- buffer lists. Only bare launches are managed; a file argument stays transient.
local state_dir = vim.fn.stdpath("state") .. "/sessions"
local active_dir = vim.fn.getcwd()
local managed = false -- true once this instance owns the active session
local restoring = false
local saving = false
local leaving = false

local function path_for(dir)
  return state_dir .. "/" .. vim.fn.sha256(dir) .. ".vim"
end

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "Session" })
end

local save_timer = vim.uv.new_timer()

local function save_session(dir)
  saving = true
  local path = path_for(dir)
  local tmp = path .. "." .. vim.fn.getpid()
  -- Sessions are keyed by directory, so a stored `cd` can only go stale.
  local sessionoptions = vim.o.sessionoptions
  local options = {}
  for _, option in ipairs(vim.split(sessionoptions, ",")) do
    if option ~= "" and option ~= "curdir" then
      options[#options + 1] = option
    end
  end
  vim.o.sessionoptions = table.concat(options, ",")

  local ok, err = pcall(function()
    vim.fn.mkdir(state_dir, "p", 448)
    vim.cmd.ScopeSaveState()
    vim.cmd.mksession({ args = { tmp }, bang = true })
    -- Persist only scope.nvim's global alongside the native layout.
    local assignment = "let g:ScopeState = " .. vim.fn.string(vim.g.ScopeState)
    assert(vim.fn.writefile({ assignment }, tmp, "a") == 0)
    assert(vim.uv.fs_rename(tmp, path))
  end)

  vim.o.sessionoptions = sessionoptions
  saving = false
  if not ok then
    pcall(vim.fn.delete, tmp)
  end
  return ok, err
end

-- mksession restores windows and tabs. Scope opens missing buffers with :badd,
-- so create them by literal name first: hidden filenames may contain Ex
-- metacharacters.
local function restore_session(path)
  vim.g.ScopeState = nil
  vim.cmd.source(vim.fn.fnameescape(path))
  if type(vim.g.ScopeState) ~= "string" then
    return
  end
  for _, buffers in ipairs(vim.json.decode(vim.g.ScopeState).cache) do
    for _, name in ipairs(buffers) do
      if name ~= "" then
        vim.fn.bufadd(name)
      end
    end
  end
  vim.cmd.ScopeLoadState()
end

local function load_session(dir)
  local path = path_for(dir)
  if vim.fn.filereadable(path) == 0 then
    return false
  end
  save_timer:stop()
  restoring = true
  local ok, err = pcall(restore_session, path)
  restoring = false
  if not ok then
    return nil, err
  end
  active_dir = dir
  managed = true
  return true
end

local function schedule_save()
  if leaving or not managed or restoring or saving then
    return
  end
  save_timer:stop()
  save_timer:start(1500, 0, function()
    vim.schedule(function()
      if leaving or not managed or restoring or saving then
        return
      end
      local ok, err = save_session(active_dir)
      if not ok then
        notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
      end
    end)
  end)
end

-- Structural changes only. ScopeSaveState toggles buflisted, which fires
-- BufAdd/BufDelete; the saving guard keeps that from scheduling another save.
vim.api.nvim_create_autocmd({
  "BufAdd",
  "BufDelete",
  "BufWipeout",
  "BufEnter",
  "BufWinEnter",
  "TabNew",
  "TabClosed",
  "TabEnter",
  "WinNew",
  "WinClosed",
  "WinEnter",
  "WinResized",
}, {
  callback = schedule_save,
  desc = "Save the session after layout changes settle",
})

vim.api.nvim_create_user_command("SessionSave", function()
  save_timer:stop()
  local dir = vim.fn.getcwd()
  local ok, err = save_session(dir)
  if not ok then
    notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
    return
  end
  active_dir = dir
  managed = true
end, { desc = "Save the session for the current directory" })

vim.api.nvim_create_user_command("SessionLoad", function()
  local dir = vim.fn.getcwd()
  if vim.fn.filereadable(path_for(dir)) == 0 then
    notify("No session for " .. dir)
    return
  end
  if managed and active_dir ~= dir then
    local ok, err = save_session(active_dir)
    if not ok then
      notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
  end
  local ok, err = load_session(dir)
  if ok == nil then
    managed = false -- a partial restore must not overwrite a good session
    notify("Could not load session: " .. tostring(err), vim.log.levels.ERROR)
  end
end, { desc = "Save the current session, then load the one for this directory" })

local stdin = false
vim.api.nvim_create_autocmd("StdinReadPre", {
  once = true,
  callback = function() stdin = true end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  nested = true,
  callback = function()
    if stdin or vim.fn.argc() > 0 or vim.v.this_session ~= ""
        or vim.api.nvim_buf_get_name(0) ~= "" or vim.bo.modified or vim.bo.buftype ~= "" then
      return
    end

    local ok, err = load_session(active_dir)
    if ok == nil then
      notify("Could not load session: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    managed = true
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  once = true,
  callback = function()
    leaving = true
    save_timer:stop()
    if vim.v.dying > 0 or not managed then
      return
    end
    local ok, err = save_session(active_dir)
    if not ok then
      notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
    end
  end,
})
