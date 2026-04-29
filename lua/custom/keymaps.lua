vim.cmd [[
" Use Tab to expand and jump through snippets
imap <silent><expr> <Tab> luasnip#expand_or_jumpable() ? '<Plug>luasnip-expand-or-jump' : '<Tab>'
smap <silent><expr> <Tab> luasnip#jumpable(1) ? '<Plug>luasnip-jump-next' : '<Tab>'

" Use Shift-Tab to jump backwards through snippets
imap <silent><expr> <S-Tab> luasnip#jumpable(-1) ? '<Plug>luasnip-jump-prev' : '<S-Tab>'
smap <silent><expr> <S-Tab> luasnip#jumpable(-1) ? '<Plug>luasnip-jump-prev' : '<S-Tab>'



augroup InkscapeFiguresTex
  autocmd!
  " Insert-mode: start watcher (once) in cwd, then create
  autocmd FileType tex inoremap <buffer> <C-f> <Esc>:<C-u>silent call <SID>InkscapeWatchCwd()<CR>:silent exec '.!inkscape-figures create "'.getline('.').'" "'.b:vimtex.root.'/figures/"'<CR><CR>:w<CR>

  " Normal-mode: start watcher (once) in cwd, then edit
  autocmd FileType tex nnoremap <buffer> <C-f> :<C-u>silent call <SID>InkscapeWatchCwd()<CR>:silent exec '!inkscape-figures edit "'.b:vimtex.root.'/figures/" > /dev/null 2>&1 &'<CR><CR>:redraw!<CR>
augroup END

" Buffer-local helper: start inkscape-figures watch once (per buffer) in the current cwd
function! s:InkscapeWatchCwd() abort
  if exists('b:inkscape_figures_watch_started') && b:inkscape_figures_watch_started
    return
  endif
  let b:inkscape_figures_watch_started = 1

  " Run watch in the current working directory
  " (cd ... && inkscape-figures watch) with output silenced, backgrounded
  silent execute '!cd ' . shellescape(getcwd()) . ' && inkscape-figures watch > /dev/null 2>&1 &'
endfunction

]]

-- Smart backspace: if cursor is between a pair like (), [], {}, "" etc.,
-- delete both; otherwise behave like a normal backspace.
local function smart_bs()
  local col = vim.fn.col '.' -- 1-indexed
  if col <= 1 then
    return '<BS>'
  end -- start of line: just backspace

  local line = vim.fn.getline '.'
  local left = line:sub(col - 1, col - 1)
  local right = line:sub(col, col)

  local pairs = { ['('] = ')', ['['] = ']', ['{'] = '}', ['"'] = '"', ["'"] = "'", ['`'] = '`' }
  if pairs[left] and pairs[left] == right then
    -- remove both sides of the empty pair
    return '<BS><Del>'
  else
    return '<BS>'
  end
end

-- Global (all filetypes)
vim.keymap.set('i', '<BS>', smart_bs, { expr = true, silent = true })

-- If you prefer TeX-only, comment the global map above and use this instead:
-- vim.api.nvim_create_autocmd('FileType', {
--   pattern = { 'tex', 'plaintex', 'latex' },
--   callback = function()
--     vim.keymap.set('i', '<BS>', smart_bs, { buffer = true, expr = true, silent = true })
--   end,
-- })




-- NOTE: This is for the VScode Integration Only 
--
--
-- -- Keep track of our python terminal
-- local pyterm = {
--   job_id = nil,
--   win    = nil,
--   buf    = nil,
-- }
--
-- local function open_python_terminal()
--   -- If it already exists and the window is still valid, just jump to it
--   if pyterm.win and vim.api.nvim_win_is_valid(pyterm.win) then
--     vim.api.nvim_set_current_win(pyterm.win)
--     return
--   end
--
--   -- Otherwise, create a new terminal split
--   vim.cmd("botright vsplit term://bash")
--
--   pyterm.win    = vim.api.nvim_get_current_win()
--   pyterm.buf    = vim.api.nvim_get_current_buf()
--   pyterm.job_id = vim.b.terminal_job_id
--
--   -- Go back to previous window (your python file)
--   vim.cmd("wincmd p")
-- end
--
-- local function close_python_terminal()
--   if pyterm.win and vim.api.nvim_win_is_valid(pyterm.win) then
--     -- If we're currently IN the terminal window, move to another window first
--     if vim.api.nvim_get_current_win() == pyterm.win then
--       -- Move cursor left or right (whatever exists)
--       -- Try left first
--       local ok = pcall(vim.cmd, "wincmd h")
--       if not ok then
--         -- try right
--         pcall(vim.cmd, "wincmd l")
--       end
--     end
--
--     -- Now safe to close terminal window
--     vim.api.nvim_win_close(pyterm.win, true)
--   end
--
--   -- Delete buffer if it still exists
--   if pyterm.buf and vim.api.nvim_buf_is_valid(pyterm.buf) then
--     vim.api.nvim_buf_delete(pyterm.buf, { force = true })
--   end
--
--   -- Reset tracking vars
--   pyterm.win    = nil
--   pyterm.buf    = nil
--   pyterm.job_id = nil
-- end
--
-- -- vim.api.nvim_create_autocmd("FileType", {
-- --   pattern = "python",
-- --   callback = function()
-- --     -- Open (or focus) terminal
-- --     vim.keymap.set('n', '<leader>t', function()
-- --       open_python_terminal()
-- --     end, { buffer = true, desc = "Open Python terminal" })
-- --
-- --     -- Close/remove terminal
-- --     vim.keymap.set('n', '<leader>T', function()
-- --       close_python_terminal()
-- --     end, { buffer = true, desc = "Close Python terminal" })
-- --
-- --     -- Run current file in that terminal
-- --     vim.keymap.set('n', '<leader>p', function()
-- --       if not pyterm.job_id then
-- --         open_python_terminal()
-- --       end
-- --
-- --       local file = vim.fn.expand("%:p")
-- --       vim.fn.chansend(pyterm.job_id, "python3 " .. file .. "\n")
-- --     end, { buffer = true, desc = "Run python in terminal" })
-- --   end,
-- -- })
-- --
--
-- -- GLOBAL: close terminal from anywhere (python window OR terminal)
-- vim.keymap.set('n', '<leader>T', close_python_terminal, { desc = "Close Python terminal" })
--
-- -- PYTHON-ONLY: open / toggle & run
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "python",
--   callback = function()
--     -- Toggle terminal: open if missing, close if it exists
--     vim.keymap.set('n', '<leader>tt', function()
--       if pyterm.win and vim.api.nvim_win_is_valid(pyterm.win) then
--         -- Terminal exists → close it
--         close_python_terminal()
--       else
--         -- No terminal yet → open one
--         open_python_terminal()
--       end
--     end, { buffer = true, desc = "Toggle Python terminal" })
--
--     -- Run current file in that terminal (auto-opens if needed)
--     vim.keymap.set('n', '<leader>r', function()
--       if not pyterm.job_id then
--         open_python_terminal()
--       end
--
--       local file = vim.fn.expand("%:p")
--       vim.fn.chansend(pyterm.job_id, "python3 " .. file .. "\n")
--     end, { buffer = true, desc = "Run python in terminal" })
--   end,
-- })
--
--
-- -- Keymap to toggle linter warnings off and on for python 
-- vim.keymap.set("n", "<leader>tw", function()
--   require("custom.diagnostics").toggle_warnings()
-- end, { desc = "Toggle diagnostics warnings" })
--
--
--
--
--
--
--
--
--
--
--
-- -- =========================
-- -- C++: persistent terminal + build/run (buffer-local)
-- -- =========================
--
-- local cppterm = {
--   win = nil,
--   buf = nil,
--   job_id = nil,
-- }
--
-- local function open_cpp_terminal()
--   -- If terminal is already open and valid, just focus it
--   if cppterm.win and vim.api.nvim_win_is_valid(cppterm.win) then
--     vim.api.nvim_set_current_win(cppterm.win)
--     return
--   end
--
--   -- Reuse existing terminal buffer if it still exists
--   if cppterm.buf and vim.api.nvim_buf_is_valid(cppterm.buf) then
--     vim.cmd("botright vsplit")
--     cppterm.win = vim.api.nvim_get_current_win()
--     vim.api.nvim_win_set_width(cppterm.win, 50)
--     vim.api.nvim_win_set_buf(cppterm.win, cppterm.buf)
--     vim.cmd("startinsert")
--     return
--   end
--
--   -- Create a new terminal split (RIGHT SIDE)
--   vim.cmd("botright vsplit | terminal")
--   cppterm.win = vim.api.nvim_get_current_win()
--   vim.api.nvim_win_set_width(cppterm.win, 50)
--   cppterm.buf = vim.api.nvim_get_current_buf()
--   cppterm.job_id = vim.b.terminal_job_id
--   vim.cmd("startinsert")
-- end
-- --
-- -- local function open_cpp_terminal()
-- --   -- If terminal is already open and valid, just focus it
-- --   if cppterm.win and vim.api.nvim_win_is_valid(cppterm.win) then
-- --     vim.api.nvim_set_current_win(cppterm.win)
-- --     return
-- --   end
-- --
-- --   -- Reuse existing terminal buffer if it still exists
-- --   if cppterm.buf and vim.api.nvim_buf_is_valid(cppterm.buf) then
-- --     vim.cmd("botright 12split")
-- --     cppterm.win = vim.api.nvim_get_current_win()
-- --     vim.api.nvim_win_set_buf(cppterm.win, cppterm.buf)
-- --     vim.cmd("startinsert")
-- --     return
-- --   end
-- --
-- --   -- Create a new terminal split
-- --   vim.cmd("botright 12split | terminal")
-- --   cppterm.win = vim.api.nvim_get_current_win()
-- --   cppterm.buf = vim.api.nvim_get_current_buf()
-- --   cppterm.job_id = vim.b.terminal_job_id
-- --   vim.cmd("startinsert")
-- -- end
-- --
-- local function close_cpp_terminal()
--   if cppterm.win and vim.api.nvim_win_is_valid(cppterm.win) then
--     vim.api.nvim_win_close(cppterm.win, true)
--   end
--   cppterm.win = nil
--   -- keep buf/job_id so re-opening reuses the same terminal session if buffer survives
-- end
--
-- local function cpp_build_and_run_in_term()
--   if vim.bo.modified then vim.cmd("write") end
--   if not cppterm.job_id then
--     open_cpp_terminal()
--   end
--
--   local file = vim.fn.expand("%:p")      -- full path to current file
--   local out  = vim.fn.expand("%:p:r")    -- same path, no extension
--
--   -- Build + run (in the SAME terminal)
--   local cmd = string.format(
--     'clear; g++ -std=c++20 -O2 -Wall -Wextra -Wpedantic -g "%s" -o "%s" && "%s"\n',
--     file, out, out
--   )
--
--   vim.fn.chansend(cppterm.job_id, cmd)
-- end
--
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = { "cpp", "cxx", "cc", "c", "objc", "objcpp" }, -- adjust if you want only cpp
--   callback = function()
--     -- Toggle terminal: open if missing, close if it exists
--     vim.keymap.set("n", "<leader>tt", function()
--       if cppterm.win and vim.api.nvim_win_is_valid(cppterm.win) then
--         close_cpp_terminal()
--       else
--         open_cpp_terminal()
--       end
--     end, { buffer = true, desc = "Toggle C++ terminal" })
--
--     -- Build + run current file in that terminal (auto-opens if needed)
--     vim.keymap.set("n", "<leader>r", function()
--       cpp_build_and_run_in_term()
--     end, { buffer = true, desc = "C++: build+run in terminal" })
--   end,
-- })
--
--



