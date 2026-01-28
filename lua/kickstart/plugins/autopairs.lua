-- kickstart/plugins/autopairs.lua
-- https://github.com/windwp/nvim-autopairs

return {
  'windwp/nvim-autopairs',
  event = 'InsertEnter',
  opts = {
    check_ts = true, -- use treesitter to avoid pairing in strings/comments when possible
    enable_check_bracket_line = true,
    fast_wrap = {},
    disable_filetype = { "tex" },
  },
  config = function(_, opts)
    require('nvim-autopairs').setup(opts)

    -- If you later switch completion engines or add an integration, this is where it'd go.
    -- blink.cmp does not use the nvim-cmp "confirm_done" event, so we keep autopairs standalone.
  end,
}



-- -- autopairs
-- -- https://github.com/windwp/nvim-autopairs
--
-- return {
--   'windwp/nvim-autopairs',
--   event = 'InsertEnter',
--   opts = {},
-- }
--



