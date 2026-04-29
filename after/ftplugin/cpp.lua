-- ~/.config/nvim/after/ftplugin/cpp.lua
local ls = require("luasnip")

-- register cpp snippets (key prevents re-adding duplicates on reload)
ls.add_snippets("cpp", require("luasnip.cpp"), { key = "cpp" })

-- optional: also make them available in .c files
-- ls.add_snippets("c", require("luasnip.cpp"), { key = "c_from_cpp" })
