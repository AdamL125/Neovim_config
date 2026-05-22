return {
  "L3MON4D3/LuaSnip",
  version = "v2.*",
  build = "make install_jsregexp",
  event = "InsertEnter",
  config = function()
    local ls = require("luasnip")

    require("luasnip.loaders.from_lua").lazy_load({
      paths = vim.fn.stdpath("config") .. "/lua/luasnip",
    })

    ls.setup({
      update_events = { "TextChanged", "TextChangedI" },
      enable_autosnippets = true,
    })

    vim.keymap.set({ "i", "s" }, "<Tab>", function()
      if ls.expand_or_locally_jumpable() then
        vim.schedule(function()
          ls.expand_or_jump()
        end)
        return ""
      end
      return "<Tab>"
    end, { expr = true, silent = true, desc = "LuaSnip expand or jump" })

    vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
      if ls.locally_jumpable(-1) then
        vim.schedule(function()
          ls.jump(-1)
        end)
        return ""
      end
      return "<S-Tab>"
    end, { expr = true, silent = true, desc = "LuaSnip jump back" })

    vim.keymap.set({ "i", "s" }, "<C-e>", function()
      if ls.choice_active() then
        ls.change_choice(1)
      end
    end, { silent = true, desc = "LuaSnip change choice" })
  end,
}
