return {
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    cmd = { "VenvSelect", "VenvSelectCached" },
    opts = {
      -- minimal setup usually “just works”; add paths if you keep venvs elsewhere
      search = { -- examples:
        -- venvs = { "~/.venvs", "~/.virtualenvs", "~/Documents/Uni/CourseWork"},
		workspace = false
      },
    },
    keys = {
      { "<leader>vs", "<cmd>VenvSelect<cr>", desc = "Select Python venv" },
      { "<leader>vc", "<cmd>VenvSelectCached<cr>", desc = "Re-select last venv" },
    },
    init = function()
      -- Make Neovim use the chosen venv for :python3 provider and help LSPs notice
      vim.api.nvim_create_autocmd("User", {
        pattern = "VenvActivated",
        callback = function()
          local venv = os.getenv("VIRTUAL_ENV")
          if venv then
            local py = venv .. "/bin/python"
            if vim.fn.executable(py) == 1 then
              vim.g.python3_host_prog = py
            end
          end
          -- Nudge Python LSPs to re-read the environment
          pcall(vim.cmd.LspRestart)
        end,
      })
    end,
  },
}
