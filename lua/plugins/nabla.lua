return {
  {
    "jbyuki/nabla.nvim",
    ft = { "tex", "plaintex", "latex", "markdown" }, -- tex + optionally md
    keys = {
      -- toggle inline rendering
      {
        "<leader>nv",
        function()
          local ok, nabla = pcall(require, "nabla")
          if not ok then return end

          -- simple toggle flag
          vim.g.nabla_virt_enabled = not vim.g.nabla_virt_enabled

          if vim.g.nabla_virt_enabled then
            nabla.enable_virt({
              autogen = true, -- regenerate when leaving insert mode
              silent = true,  -- don't spam errors
            })
          else
            nabla.disable_virt()
          end
        end,
        desc = "Nabla: toggle inline math render (virt_lines)",
      },

      -- optional: keep the popup too (cursor on equation, shows preview)
      {
        "<leader>np",
        function()
          local ok, nabla = pcall(require, "nabla")
          if ok then nabla.popup() end
        end,
        desc = "Nabla: popup preview",
      },

      {
        "<leader>nc",
        function()
          if vim.wo.conceallevel == 0 then
            vim.wo.conceallevel = 2
            vim.wo.concealcursor = ""
          else
            vim.wo.conceallevel = 0
            vim.wo.concealcursor = ""
          end
        end,
        desc = "Toggle LaTeX conceal (normal-mode friendly)",
      },
    },
  },
}
