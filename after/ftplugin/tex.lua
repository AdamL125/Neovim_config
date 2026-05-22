require("config.texpresso").attach()

local autocmd = vim.api.nvim_create_autocmd
autocmd({ "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("texpressoGroup", {}),
  callback = function()
    vim.cmd("TeXpressoSync")
  end,
})

-- Smart image paste for LaTeX
local ok, paste = pcall(require, "luasnip.tex.paste_image")
if ok then
  -- Normal mode: <leader>p to paste image → save → insert \fig / figure env
  vim.keymap.set("n", "<leader>p", paste.smart_paste_or_image, { buffer = true, desc = "Smart paste (image→figure)" })

  -- Insert mode: <C-p> does the same
  vim.keymap.set("i", "<C-p>", paste.smart_paste_or_image, { buffer = true, desc = "Smart paste (image→figure)" })
end

-- Evaluate LaTeX math (line or visual selection) with SymPy and insert result
vim.keymap.set({ "n", "v" }, "<leader>ev", function()
  require("config.latex_eval").eval_and_insert()
end, { buffer = true, desc = "Evaluate LaTeX math (SymPy)" })

-- symbolic (new)
vim.keymap.set({ "n", "v" }, "<leader>es", function()
  require("config.latex_eval").eval_and_insert("symbolic")
end, { buffer = true, desc = "Evaluate LaTeX (symbolic)" })

-- Disable completions that cause snippet issues
vim.b.completion = false
