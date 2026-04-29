-- ~/.config/nvim/lua/luasnip/cpp/std.lua
local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local fmt = require("luasnip.extras.fmt").fmt

return {
  s({ trig = "cin ", priority = -1, desc = "std::cin" },
    fmt("std::cin >> {};", { i(1, " ") })
  ),

  s({ trig = "cout ", priority = -1, desc = "std::cout" },
    fmt("std::cout << {};", { i(1, " ") })
  ),
}
