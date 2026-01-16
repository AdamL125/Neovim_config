return {
    {
    "micangl/cmp-vimtex",
    ft = "tex",
    config = function()
        require('cmp_vimtex').setup({})
    end,
    },
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-buffer",--autocomplete on the buffer
            "hrsh7th/cmp-path",--autocomplete path variables
            "hrsh7th/cmp-cmdline",
            "saadparwaiz1/cmp_luasnip",--autocomplete from luasnip
  	    "hrsh7th/cmp-nvim-lsp", -- new 
            "L3MON4D3/LuaSnip",
        },

        config = function()
            local luasnip = require("luasnip")
            local cmp = require("cmp")
            cmp.setup({
                performance = { debounce = 60, throttle = 30, fetching_timeout = 200 },
                snippet = {
                    expand = function(args)
                        require('luasnip').lsp_expand(args.body)
                    end,
                },
                mapping = {
                    ['<CR>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            if luasnip.expandable() then
                                luasnip.expand()
                            else
                                cmp.confirm({
                                    select = true,
                                })
                            end
                        else
                            fallback()
                        end
                    end),
            

                    ["`"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            if #cmp.get_entries() == 1 then
                                cmp.confirm({select =true})
                            else
                                cmp.select_next_item()
                            end
                        elseif luasnip.locally_jumpable(1) then
                            luasnip.jump(1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.locally_jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    ['<C-g>'] = cmp.mapping(cmp.mapping.scroll_docs(-4), { 'i', 'c' }),
                    ['<C-f>'] = cmp.mapping(cmp.mapping.scroll_docs(4), { 'i', 'c' }),
                    ['<C-Space>'] = cmp.mapping(cmp.mapping.complete(), { 'i', 'c' }),
                    ['<C-y>'] = cmp.config.disable,
                    ['<C-e>'] = cmp.mapping({
                        i = cmp.mapping.abort(),
                        c = cmp.mapping.close(),
                    }),
                },
                sources = cmp.config.sources({
		    { name = 'nvim_lsp' },
                    { name = 'luasnip' },
                    { name = 'buffer'},
		    { name = 'path'},
                }),
            })
            cmp.setup.cmdline({ '/', '?' }, {
                mapping = cmp.mapping.preset.cmdline(),
                sources = {
                    { name = 'buffer' }
                }
            })
            cmp.setup.cmdline(':', {
                mapping = cmp.mapping.preset.cmdline(),
                sources = cmp.config.sources({
                    { name = 'path', option = {trailing_slash = true}, }
                }, {
                        { name = 'cmdline' , option = {treat_trailing_slash =false}}
                    }),
                matching = { disallow_symbol_nonprefix_matching = false }
            })
            cmp.setup.filetype("tex", {
                  completion = { autocomplete = false }, -- disables auto-popup
                  enabled = function()
                    local ok, in_math = pcall(function()
                      return vim.fn["vimtex#syntax#in_mathzone"]() == 1
                    end)
                    -- If vimtex is present: disable cmp in math; otherwise leave cmp on.
                    return not (ok and in_math)
                  end,
                  sources = {
                    { name = 'vimtex' },
                    { name = 'luasnip' },
                    { name = 'buffer' },

                },
            })
        end
    }
}
