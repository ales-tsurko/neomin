#!/bin/sh
# Run with sh tests/session.sh after installing Neomin's plugins.
set -eu
export NEOMIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export NVIM_APPNAME=neomin XDG_STATE_HOME="$tmp/state dir" XDG_CACHE_HOME="$tmp/cache"

session() {
  key=$(printf %s "$(cd "$1" && pwd -P)" | shasum -a 256 | cut -d' ' -f1)
  printf '%s/state dir/neomin/sessions/%s.vim' "$tmp" "$key"
}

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

mkdir "$tmp/one" "$tmp/two"
cd "$tmp/one"
touch 'hidden #1|a' first second third explicit

run "
  vim.cmd.edit(vim.fn.fnameescape('hidden #1|a'))
  vim.cmd.edit('first')
  vim.cmd.tabnew('second')
  vim.cmd.edit('third')
"

one_session=$(session "$tmp/one")
[ -f "$one_session" ] || { echo "session was not saved"; exit 1; }
cp "$one_session" "$tmp/one.before"

run "assert(vim.fn.expand('%:t') == 'explicit')" explicit
cmp -s "$one_session" "$tmp/one.before" || { echo "file-arg launch changed the session"; exit 1; }

printf 'piped\n' | run "assert(vim.fn.getline(1) == 'piped')" -
cmp -s "$one_session" "$tmp/one.before" || { echo "stdin launch changed the session"; exit 1; }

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

mkdir "$tmp/three"
cd "$tmp/three"
touch manual
run "
  local path = vim.fn.stdpath('state') .. '/sessions/' .. vim.fn.sha256(vim.fn.getcwd()) .. '.vim'
  assert(vim.fn.filereadable(path) == 0)
  vim.cmd.edit('manual')
  vim.cmd.SessionSave()
  assert(vim.fn.filereadable(path) == 1)
  assert(vim.fn.match(table.concat(vim.fn.readfile(path), ' '), 'manual') >= 0)
  vim.cmd.tabnew('manual')
  assert(vim.fn.tabpagenr('$') == 2)
  vim.cmd.SessionLoad()
  assert(vim.fn.tabpagenr('$') == 1)
"

mkdir "$tmp/four"
cd "$tmp/four"
touch transient
run "
  local four = vim.fn.stdpath('state') .. '/sessions/' .. vim.fn.sha256(vim.fn.getcwd()) .. '.vim'
  vim.cmd.edit('transient')
  vim.cmd('cd ' .. vim.fn.fnameescape('$tmp/three'))
  vim.cmd.SessionLoad()
  assert(vim.fn.expand('%:t') == 'manual', vim.fn.expand('%:t'))
  local body = vim.fn.readfile(four)
  assert(vim.fn.match(table.concat(body, ' '), 'transient') >= 0, vim.inspect(body))
  for _, line in ipairs(body) do
    assert(line:sub(1, 3) ~= 'cd ', line)
  end
"

mkdir "$tmp/five" "$tmp/six"
cd "$tmp/five"
touch stay
run "
  vim.cmd.edit('stay')
  vim.cmd('cd ' .. vim.fn.fnameescape('$tmp/six'))
  vim.wait(2500)
"
[ -f "$(session "$tmp/five")" ] || { echo "active session was not saved"; exit 1; }
grep -q 'stay' "$(session "$tmp/five")" || { echo "active session lost its buffer"; exit 1; }
[ ! -f "$(session "$tmp/six")" ] || { echo ":cd overwrote the target session"; exit 1; }

mkdir "$tmp/seven"
cd "$tmp/seven"
touch auto1 auto2
run "
  local path = vim.fn.stdpath('state') .. '/sessions/' .. vim.fn.sha256(vim.fn.getcwd()) .. '.vim'
  vim.cmd.edit('auto1')
  vim.cmd.edit('auto2')
  assert(vim.fn.filereadable(path) == 0, 'saved before the debounce')
  vim.wait(2500, function() return vim.fn.filereadable(path) == 1 end)
  assert(vim.fn.filereadable(path) == 1, 'autosave did not run')
  local body = table.concat(vim.fn.readfile(path), ' ')
  assert(vim.fn.match(body, 'auto1') >= 0, body)
  assert(vim.fn.match(body, 'auto2') >= 0, body)
"

mkdir "$tmp/nine"
cd "$tmp/nine"
touch n1 n2 n3
run "
  vim.cmd.edit('n1'); vim.cmd.edit('n2')
  vim.cmd.tabnew('n3')
"
run "
  local function cache()
    vim.cmd.ScopeSaveState()
    local out = {}
    for i, tab in ipairs(vim.json.decode(vim.g.ScopeState).cache) do
      local names = {}
      for _, name in ipairs(tab) do names[#names + 1] = vim.fn.fnamemodify(name, ':t') end
      table.sort(names)
      out[i] = table.concat(names, ',')
    end
    return table.concat(out, ' | ')
  end
  assert(cache() == 'n1,n2 | n3', cache())
  -- Simulate :restart: a plain mksession, then source it back as the UI does.
  local plain = '$tmp/nine/plain.vim'
  vim.cmd.mksession({ args = { plain }, bang = true })
  local body = table.concat(vim.fn.readfile(plain), ' ')
  assert(vim.fn.match(body, 'let g:ScopeState = ') >= 0, 'foreign session not stamped')
  vim.cmd.source(plain)
  vim.wait(500)
  assert(cache() == 'n1,n2 | n3', cache())
"
grep -q '/n1' "$(session "$tmp/nine")" || { echo "restart-style source lost hidden buffer"; exit 1; }
[ "$(grep -c 'let g:ScopeState' "$(session "$tmp/nine")")" = 1 ] || { echo "per-dir session stamped twice"; exit 1; }

mkdir "$tmp/eight"
cd "$tmp/eight"
touch nothing
run "vim.notify = function() end; vim.cmd.SessionLoad()" nothing
[ ! -f "$(session "$tmp/eight")" ] || { echo "missing session created a file"; exit 1; }
