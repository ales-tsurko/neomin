-- Global LSP switch: disables auto-start and stops servers, re-enables them on toggle.
local M = {}

local enabled = true
local suspended = {} -- configs disabled by the switch, restored when it turns back on

function M.is_enabled()
  return enabled
end

function M.toggle()
  enabled = not enabled
  if enabled then
    vim.lsp.enable(suspended)
    suspended = {}
  else
    -- Capture names first: disabling removes them from Neovim's enabled configs.
    suspended = vim.tbl_map(function(config)
      return config.name
    end, vim.lsp.get_configs { enabled = true })
    vim.lsp.enable(suspended, false)
  end
  vim.cmd.redrawstatus()
end

vim.api.nvim_create_user_command("LspToggle", M.toggle, { desc = "Toggle language servers" })

-- A server enabled by something else (for example a fresh Mason install) while
-- the switch is off must not stay attached.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    if enabled then
      return
    end
    vim.schedule(function()
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not enabled and client then
        client:stop(true)
      end
    end)
  end,
})

return M
