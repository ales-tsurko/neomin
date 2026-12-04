local dir = vim.fn.stdpath("state") .. "/sessions"
local path = dir .. "/" .. vim.fn.sha256(vim.fn.getcwd()) .. ".vim"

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

    if vim.fn.filereadable(path) == 1 then
      vim.cmd.source(vim.fn.fnameescape(path))
      -- Scope opens missing buffers with :badd. Create them by literal name
      -- first so a hidden filename containing an Ex metacharacter is safe.
      for _, buffers in ipairs(vim.json.decode(vim.g.ScopeState).cache) do
        for _, name in ipairs(buffers) do
          if name ~= "" then vim.fn.bufadd(name) end
        end
      end
      vim.cmd.ScopeLoadState()
    end

    vim.api.nvim_create_autocmd("VimLeavePre", {
      once = true,
      callback = function()
        if vim.v.dying > 0 then return end
        vim.fn.mkdir(dir, "p", 448)
        local tmp = path .. "." .. vim.fn.getpid()
        vim.cmd.ScopeSaveState()
        vim.cmd.mksession({ args = { tmp }, bang = true })
        -- Persist only scope.nvim's global alongside the native layout.
        local assignment = "let g:ScopeState = " .. vim.fn.string(vim.g.ScopeState)
        assert(vim.fn.writefile({ assignment }, tmp, "a") == 0)
        assert(vim.uv.fs_rename(tmp, path))
      end,
    })
  end,
})
