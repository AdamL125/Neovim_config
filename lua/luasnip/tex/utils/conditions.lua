


-- ~/.config/nvim-kick/lua/luasnip/utils/conditions.lua

local M = {}
 --Math Mode Check
function M.in_mathzone()
  local ok, vimtex = pcall(function() return vim.fn["vimtex#syntax#in_mathzone"]() end)
  return ok and vimtex == 1
end

function M.in_text()
  return not M.in_mathzone()
end

return M

