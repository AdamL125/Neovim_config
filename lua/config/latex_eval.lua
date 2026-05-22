local M = {}

local function get_visual_selection()
  local mode = vim.fn.mode()
  if not (mode == "v" or mode == "V" or mode == "\22") then
    return nil
  end
  local srow, scol = unpack(vim.api.nvim_buf_get_mark(0, "<"))
  local erow, ecol = unpack(vim.api.nvim_buf_get_mark(0, ">"))
  local lines = vim.api.nvim_buf_get_text(0, srow - 1, scol, erow - 1, ecol + 1, {})
  return table.concat(lines, "\n")
end

vim.keymap.set("v", "<leader>ei", function()
  local input = get_visual_selection()
  local script = vim.fn.expand("~/.local/bin/latex-eval.py") -- change path
  local cmd = { script, "--mode", "isolate", "--wrap", "dollar" }

  local out = vim.fn.system(cmd, input)
  if vim.v.shell_error ~= 0 then
    vim.notify(out, vim.log.levels.ERROR)
    return
  end

  -- trim trailing whitespace
  out = out:gsub("%s+$", "")

  -- load into registers so normal `p` works
  vim.fn.setreg('"', out)
  vim.fn.setreg("+", out)

  vim.notify("Isolated → register", vim.log.levels.INFO)
end, { desc = "Isolate LaTeX (auto var) → register" })

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function current_line()
  return vim.api.nvim_get_current_line()
end

local function run_python(input_str, mode)
  local script = vim.fn.expand("~/.local/bin/latex_eval.py")
  local cmd = { script, "--mode", mode or "numeric" }

  local result = vim.system(cmd, { stdin = input_str, text = true }):wait()

  if result.code ~= 0 then
    vim.notify(result.stderr ~= "" and result.stderr or "latex-eval failed", vim.log.levels.ERROR)
    return nil
  end

  return (result.stdout or ""):gsub("%s+$", "")
end
-- local function run_python(input_str, mode)
--   local py = vim.g.python3_host_prog or "python3"
--   local cmd = { py, vim.fn.expand("~/.local/bin/latex_eval.py"), "--mode", mode or "numeric" }
--   local result = vim.system(cmd, { stdin = input_str, text = true }):wait()
--   if result.code ~= 0 then
--     vim.notify(result.stderr ~= "" and result.stderr or "latex-eval failed", vim.log.levels.ERROR)
--     return nil
--   end
--   return (result.stdout or ""):gsub("%s+$", "")
-- end

-- Find the LHS expression immediately before the nearest '=' to the left of the cursor.
-- Stops at the previous '=' (if any) or the start of the line.
local function lhs_before_cursor(line, col0)
  -- col0 is 0-based byte index; take text up to cursor (exclusive)
  local prefix = line:sub(1, col0)

  -- last '=' in prefix
  local last_eq
  local i = 1
  while true do
    local j = prefix:find("=", i, true)
    if not j then
      break
    end
    last_eq = j
    i = j + 1
  end
  if not last_eq then
    return nil
  end

  -- previous '=' before last_eq
  local prev_eq
  i = 1
  local before = prefix:sub(1, last_eq - 1)
  while true do
    local j = before:find("=", i, true)
    if not j then
      break
    end
    prev_eq = j
    i = j + 1
  end

  local start_idx = (prev_eq or 0) + 1
  local expr = before:sub(start_idx, #before)
  expr = trim(expr)
  if expr == "" then
    return nil
  end
  return expr
end

local function insert_result_on_line(line, result)
  local eq_pos = line:find("=%s*$") or line:find("=%s+%s*$")
  if eq_pos then
    return line .. " " .. result
  end
  local first_eq = line:find("=")
  if first_eq then
    local left = line:sub(1, first_eq)
    return left .. " " .. result
  end
  return line .. " = " .. result
end

-- mode: "numeric" | "symbolic" | "both"
function M.eval_and_insert(mode)
  local sel = get_visual_selection()
  local row, col0 = unpack(vim.api.nvim_win_get_cursor(0)) -- row 1-based, col 0-based
  local line = current_line()

  if sel then
    -- Visual: evaluate selection and replace it (unchanged from before)
    local out = run_python(sel, mode or "numeric")
    if not out then
      return
    end
    vim.api.nvim_paste(out, true, -1)
    vim.notify(((mode or "numeric") .. ": ") .. out, vim.log.levels.INFO, { title = "latex-eval" })
    return
  end

  -- Normal mode: try LHS-before-cursor behavior
  local lhs = lhs_before_cursor(line, col0)
  if lhs then
    local out = run_python(lhs, mode or "numeric")
    if not out then
      return
    end
    -- Insert exactly at cursor (keeps you inside $...$ if your cursor is before the closing $)
    vim.api.nvim_buf_set_text(0, row - 1, col0, row - 1, col0, { out })
    vim.notify(((mode or "numeric") .. ": ") .. out, vim.log.levels.INFO, { title = "latex-eval" })
    return
  end

  -- Backup: no '=' to the left – evaluate whole line and append/replace like before

  local out = run_python(line, mode or "numeric")

  if not out then
    return
  end

  local updated = insert_result_on_line(line, out)

  vim.api.nvim_buf_set_lines(0, row - 1, row, false, { updated })

  vim.notify(((mode or "numeric") .. ": ") .. out, vim.log.levels.INFO, { title = "latex-eval" })
end

return M
