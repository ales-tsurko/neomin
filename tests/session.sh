#!/bin/sh
# Run with sh tests/session.sh after installing Neomin's plugins.
set -eu
export NEOMIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export NVIM_APPNAME=neomin XDG_STATE_HOME="$tmp/state dir" XDG_CACHE_HOME="$tmp/cache"
mkdir "$tmp/one" "$tmp/two"
cd "$tmp/one"
touch 'hidden #1|a' first second third explicit

run() {
  check=$1
  shift
  nvim --headless -u NONE -i NONE --noplugin \
    --cmd 'lua vim.opt.rtp:prepend(vim.env.NEOMIN_ROOT)' \
    --cmd 'packadd scope.nvim' \
    --cmd 'lua require("scope").setup({})' \
    --cmd 'lua require("lib.session")' \
    -c "autocmd VimEnter * ++nested lua local ok, err = pcall(function() $check end); if not ok then print(err); vim.cmd('cquit 1') end; vim.cmd('qa!')" "$@"
}

run "
  vim.cmd.edit(vim.fn.fnameescape('hidden #1|a'))
  vim.cmd.edit('first')
  vim.cmd.tabnew('second')
  vim.cmd.edit('third')
"
run "assert(vim.fn.expand('%:t') == 'explicit')" explicit
printf 'piped\n' | run "assert(vim.fn.getline(1) == 'piped')" -
cd "$tmp/two"
run "assert(vim.fn.tabpagenr('$') == 1 and vim.api.nvim_buf_get_name(0) == '')"
cd "$tmp/one"
run "
  local function listed()
    local names = {}
    for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      table.insert(names, vim.fn.fnamemodify(buf.name, ':t'))
    end
    table.sort(names)
    return names
  end
  assert(vim.fn.tabpagenr() == 2 and vim.fn.expand('%:t') == 'third')
  assert(vim.deep_equal(listed(), {'second', 'third'}))
  vim.cmd.tabfirst()
  assert(vim.fn.expand('%:t') == 'first')
  assert(vim.deep_equal(listed(), {'first', 'hidden #1|a'}))
"
