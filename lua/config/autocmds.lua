-- in your nvim-cmp setup
-- local cmp = require("cmp")
-- local luasnip = require("luasnip")
-- --
--  --Fallback: scan upwards for nearest unmatched \begin{...}
-- local function fallback_env_name()
--   local row = vim.api.nvim_win_get_cursor(0)[1]
--   for r = row, 1, -1 do
--     local line = vim.api.nvim_buf_get_lines(0, r-1, r, false)[1] or ""
--     if line:match("\\end%s*{%s*[%a%*]+%s*}") then
--       return nil
--     end
--     local m = line:match("\\begin%s*{%s*([%a%*]+)%s*}")
--     if m then return m end
--   end
--   return nil
-- end
--
-- local function current_env_name()
--   local ok, env = pcall(function() return vim.fn["vimtex#env#get"]() end)
--   if ok and type(env) == "table" and env.name and env.name ~= "" then
--     return env.name
--   end
--   return fallback_env_name()
-- end
--
-- local matrix_envs = {
--   matrix=true, pmatrix=true, bmatrix=true, Bmatrix=true,
--   vmatrix=true, Vmatrix=true, smallmatrix=true, array=true,
-- }
--
-- local function in_matrix_env()
--   local name = current_env_name()
--   return name ~= nil and matrix_envs[name] == true
-- end
--
-- local function at_eol_blank()
--   local pos  = vim.api.nvim_win_get_cursor(0) -- {row (1-based), col (0-based)}
--   local line = vim.api.nvim_get_current_line()
--   local tail = line:sub(pos[2] + 2)           -- char after cursor -> EOL
--   return tail:match("^%s*$") ~= nil
-- end
--
-- local function at_eol_blank_or_prev_blank()
--   local pos  = vim.api.nvim_win_get_cursor(0) -- {row (1-based), col (0-based)}
--   local line = vim.api.nvim_get_current_line()
--   local col  = pos[2]
--
--   -- char AFTER cursor (tail)
--   local tail = line:sub(col + 2)
--   local tail_blank = tail:match("^%s*$") ~= nil
--
--   -- char BEFORE cursor
--   -- note: if col == 0, there's no previous character
--   local prev_char_blank = false
--   if col > 0 then
--     local ch = line:sub(col, col)
--     prev_char_blank = ch:match("%s") ~= nil
--   end
--
--   return tail_blank and prev_char_blank
-- end
--  --Non-remapped insert of literal keys
-- local function feed_ins(keys)
--   vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, true, true), "in", true)
-- end
--
--  --Insert " \\ + newline" WITHOUT feeding <CR> (avoids recursive mapping)
-- local function insert_matrix_newrow()
--   local row, col = unpack(vim.api.nvim_win_get_cursor(0))
--   local line = vim.api.nvim_get_current_line()
--   -- write current line up to cursor + " \\"
--   local before = line:sub(1, col)
--   local after  = line:sub(col+1)
--   vim.api.nvim_set_current_line(before .. " \\\\" .. after)
--   -- insert a blank line below and move cursor there (at col 0)
--   vim.api.nvim_buf_set_lines(0, row, row, true, { "" })
--   vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
-- end
--
-- cmp.setup({
--   mapping = {
--     ["<Tab>"] = cmp.mapping(function(fallback)
--       -- Matrix smart-tab: at blank EOL -> insert " & "
--       if in_matrix_env() and at_eol_blank_or_prev_blank() then
--         feed_ins(" & ")
--         return
--       end
--       -- original behavior
--       if cmp.visible() then
--         cmp.select_next_item()
--       elseif luasnip.expand_or_jumpable() then
--         luasnip.expand_or_jump()
--       else
--         fallback()
--       end
--     end, { "i", "s" }),
--
--     ["<S-Tab>"] = cmp.mapping(function(fallback)
--       if cmp.visible() then
--         cmp.select_prev_item()
--       elseif luasnip.jumpable(-1) then
--         luasnip.jump(-1)
--       else
--         fallback()
--       end
--     end, { "i", "s" }),
--
--     ["<CR>"] = cmp.mapping(function(fallback)
--       -- Matrix smart-enter: at blank EOL -> insert " \\" and newline via API (no <CR> fed)
--       if in_matrix_env() and at_eol_blank() then
--         insert_matrix_newrow()
--         return
--       end
--       -- standard confirm or fallback
--       if cmp.visible() then
--         cmp.confirm({ select = false })
--       else
--         fallback()
--       end
--     end, { "i", "s" }),
--   },
-- })
--

-- Spell for prose-ish filetypes
vim.api.nvim_create_augroup("SpellProse", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = "SpellProse",
  pattern = { "markdown", "text", "gitcommit", "tex", "plaintex", "latex" },
  callback = function()
    -- buffer-local options
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "en_gb", "en_ca" } -- <-- set what you want
    vim.opt_local.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"

    -- buffer-local keymaps (insert+normal) for "fix previous typo"
    vim.keymap.set("i", "<C-l>", "<C-g>u<Esc>[S1z=`]a<C-g>u", {
      buffer = true,
      desc = "Fix previous spelling mistake (take 1st suggestion)",
    })
    vim.keymap.set("n", "<C-l>", "[S1z=``", {
      buffer = true,
      desc = "Fix previous spelling mistake (take 1st suggestion)",
    })
  end,
})

-- Make misspellings visually loud (works across colorschemes)
vim.api.nvim_create_augroup("SpellHighlights", { clear = true })
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = "SpellHighlights",
  callback = function()
    -- If you use truecolor, enable it (usually set in options.lua)
    vim.o.termguicolors = true

    -- Pick the colors you like (hex for GUI/truecolor; cterm for 8/16-color terms)
    -- Bad word (red)
    vim.api.nvim_set_hl(0, "SpellBad", { fg = "#ff6b6b", undercurl = true, sp = "#ff6b6b" })
  end,
})
-- Hide local/rare spell markers (keep real mistakes visible)
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = vim.api.nvim_create_augroup("SpellHLTrim", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "SpellLocal", { link = "Normal" }) -- no underline/color
    vim.api.nvim_set_hl(0, "SpellRare", { link = "Normal" })
    -- keep your SpellBad/SpellCap colors as you set earlier
  end,
})
-- === Gradient highlight for the last N typed characters (current line) ===
local recent_ns = vim.api.nvim_create_namespace("RecentTypedNS")
local RECENT_N = 5 -- how many chars to trail
local BASE_HEX = "#6700cf" -- newest char color (purple)
local groups_built = false

-- tiny helpers
local function hex_to_rgb(h)
  local r, g, b = h:match("#?(%x%x)(%x%x)(%x%x)")
  return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
end
local function rgb_to_hex(r, g, b)
  return string.format("#%02x%02x%02x", r, g, b)
end
local function lerp(a, b, t)
  return math.floor(a + (b - a) * t + 0.5)
end

local function build_gradient_groups()
  -- get Normal fg as target to fade toward (fallback to a light fg)
  local ok, normal = pcall(vim.api.nvim_get_hl, 0, { name = "Normal", link = false })
  local tgt = (ok and normal and normal.fg) and string.format("#%06x", normal.fg) or "#d0d0d0"

  local br, bg, bb = hex_to_rgb(BASE_HEX)
  local tr, tg, tb = hex_to_rgb(tgt)

  for i = 1, RECENT_N do
    local t = (i - 1) / (RECENT_N - 1) -- 0 → newest, 1 → oldest
    local r = lerp(br, tr, t)
    local g = lerp(bg, tg, t)
    local b = lerp(bb, tb, t)
    local name = ("RecentTypedGrad%d"):format(i)
    vim.api.nvim_set_hl(0, name, { fg = rgb_to_hex(r, g, b), nocombine = true })
  end
  groups_built = true
end

-- rebuild on colorscheme & first enter
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = vim.api.nvim_create_augroup("RecentTypedGradHL", { clear = true }),
  callback = function()
    vim.o.termguicolors = true
    build_gradient_groups()
  end,
})

-- updater
local function update_recent_typed_grad()
  if vim.api.nvim_get_mode().mode ~= "i" then
    vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)
    return
  end
  if not groups_built then
    build_gradient_groups()
  end

  local pos = vim.api.nvim_win_get_cursor(0) -- {line, col}
  local row, col = pos[1] - 1, pos[2]
  if col <= 0 then
    vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)
    return
  end

  local start_col = math.max(col - RECENT_N, 0)
  vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)

  -- newest char is at col-1 → use Grad1; older ones get Grad2..N
  local count = col - start_col
  for i = 1, count do
    local seg_start = col - i
    local seg_end = seg_start + 1
    local group_idx = i -- 1=newest … count=oldest within window
    local hl = ("RecentTypedGrad%d"):format(math.min(group_idx, RECENT_N))
    vim.api.nvim_buf_set_extmark(0, recent_ns, row, seg_start, {
      end_row = row,
      end_col = seg_end,
      hl_group = hl,
      priority = 200,
    })
  end
end

vim.api.nvim_create_autocmd({ "InsertEnter", "CursorMovedI", "TextChangedI" }, {
  group = vim.api.nvim_create_augroup("RecentTypedGradAuto", { clear = true }),
  callback = update_recent_typed_grad,
})

vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
  group = "RecentTypedGradAuto",
  callback = function()
    vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)
  end,
})

-- Optional: toggle
vim.keymap.set("n", "<leader>rt", function()
  if vim.g._recent_typed_enabled == false then
    vim.g._recent_typed_enabled = true
    update_recent_typed_grad()
    vim.notify("Recent-typed gradient: ON")
  else
    vim.g._recent_typed_enabled = false
    vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)
    vim.notify("Recent-typed gradient: OFF")
  end
end, { desc = "Toggle recent-typed gradient" })

-- respect toggle
do
  local orig = update_recent_typed_grad
  update_recent_typed_grad = function()
    if vim.g._recent_typed_enabled == false then
      vim.api.nvim_buf_clear_namespace(0, recent_ns, 0, -1)
      return
    end
    orig()
  end
end

--
-- in your nvim-cmp setup
--local cmp = require("cmp")
--local luasnip = require("luasnip")
--
--cmp.setup({
--  mapping = {
--    ["<Tab>"] = cmp.mapping(function(fallback)
--      if cmp.visible() then
--        cmp.select_next_item()
--      elseif luasnip.expand_or_jumpable() then
--        luasnip.expand_or_jump()
--      else
--        fallback()
--      end
--    end, { "i", "s" }),
--
--    ["<S-Tab>"] = cmp.mapping(function(fallback)
--      if cmp.visible() then
--        cmp.select_prev_item()
--      elseif luasnip.jumpable(-1) then
--        luasnip.jump(-1)
--      else
--        fallback()
--      end
--    end, { "i", "s" }),
--  },
--})
--
