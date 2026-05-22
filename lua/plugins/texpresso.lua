return {
  {
    "let-def/texpresso.vim",
    ft = "tex",
    config = function()
      -- Pick ONE of these two lines. Both resolve to /home/adam/.local/bin/texpresso
      -- require("texpresso").texpresso_path = "/home/adam/.local/bin/texpresso"
      require("texpresso").texpresso_path = vim.fn.expand("~/.local/bin/texpresso")

      -- (optional) guard if not executable
      local bin = vim.g.texpresso_path or vim.fn.expand("~/.local/bin/texpresso")
      if vim.fn.executable(bin) ~= 1 then
        vim.notify("Texpresso not executable at: " .. bin, vim.log.levels.ERROR)
      end
    end,
  },

}

