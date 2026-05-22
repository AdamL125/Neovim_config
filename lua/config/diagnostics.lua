-- lua/custom/diagnostics.lua
local M = {}

M._warnings_hidden = false

local function apply_config()
  local min = M._warnings_hidden and vim.diagnostic.severity.ERROR or vim.diagnostic.severity.HINT

  vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { severity = { min = min } },
    signs        = { severity = { min = min } },
    underline    = { severity = { min = min } },
    float        = { severity = { min = min } },
  })
end

function M.toggle_warnings()
  M._warnings_hidden = not M._warnings_hidden
  apply_config()
  vim.notify(
    M._warnings_hidden and "Diagnostics: showing ERRORS only" or "Diagnostics: showing ALL severities",
    vim.log.levels.INFO
  )
end

-- apply once at startup
apply_config()

return M
