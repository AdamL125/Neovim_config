-- ~/.config/nvim/lua/luasnip/cpp/init.lua
local M = {}

-- each module returns a list of snippets; merge them
vim.list_extend(M, require("luasnip.cpp.std"))



local ls = require("luasnip")

vim.api.nvim_create_autocmd({ "TextChangedI", "TextChangedP" }, {
  callback = function()
    -- If luasnip is not ready or errors, don't break typing
    pcall(function()
      ls.expand_auto()
    end)
  end,
})
return M

