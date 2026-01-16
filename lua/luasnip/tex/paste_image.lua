local M = {}

-- ====== CONFIG ======
-- Choose how the LaTeX is inserted:
-- "fig_macro" inserts: \fig{path}{Caption}{fig:label}
-- "figure_env" inserts a full figure environment.
local insert_mode = "figure_env"  -- "fig_macro" | "figure_env"

-- Default width option for figure_env path:
local default_graphics_width = "\\linewidth"

-- If you use a different macro signature, edit this:
local function build_fig_macro(relpath)
  local label = "fig:" .. vim.fn.fnamemodify(relpath, ":t:r")
  return string.format("\\fig{%s}{%s}{%s}", relpath, "Caption", label)
end

local function build_figure_env(relpath)
  local label = "fig:" .. vim.fn.fnamemodify(relpath, ":t:r")
  return table.concat({
    "\\begin{figure}[htbp]",
    "  \\centering",
    string.format("  \\includegraphics[width=%s]{%s}", default_graphics_width, relpath),
    "  \\caption{Caption}",
    "  \\label{" .. label .. "}",
    "\\end{figure}",
    "\\FloatBarrier",
    ""
  }, "\n")
end
-- ====== /CONFIG ======

local function has_exec(cmd)
  return vim.fn.executable(cmd) == 1
end

local function now_stamp()
  return os.date("%Y%m%d_%H%M%S")
end

local function ensure_dir(path)
  if vim.fn.isdirectory(path) == 0 then
    vim.fn.mkdir(path, "p")
  end
end

local function current_tex_info()
  local bufname = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.fnamemodify(bufname, ":h")
  local base = vim.fn.fnamemodify(bufname, ":t:r") -- filename without ext
  return dir, base
end

local function detect_wayland_types()
  if not has_exec("wl-paste") then return {} end
  local out = vim.fn.systemlist({ "wl-paste", "-l" })
  if vim.v.shell_error ~= 0 then return {} end
  return out
end

local function detect_xclip_targets()
  if not has_exec("xclip") then return {} end
  local out = vim.fn.systemlist({ "xclip", "-selection", "clipboard", "-t", "TARGETS", "-o" })
  if vim.v.shell_error ~= 0 then return {} end
  return out
end

local function clipboard_has_image()
  -- Prefer Wayland if available
  local wl_types = detect_wayland_types()
  for _, t in ipairs(wl_types) do
    if t:match("^image/") then
      if t:find("png") then return true, "png" end
      if t:find("jpeg") or t:find("jpg") then return true, "jpg" end
      -- default to png if unknown image type
      return true, "png"
    end
  end

  -- Otherwise try X11 via xclip
  local xc_types = detect_xclip_targets()
  for _, t in ipairs(xc_types) do
    if t:match("^image/") then
      if t:find("png") then return true, "png" end
      if t:find("jpeg") or t:find("jpg") then return true, "jpg" end
      return true, "png"
    end
  end

  return false, nil
end

local function save_clipboard_image(dst_path, ext)

  if has_exec("xclip") then
    local mime = (ext == "png") and "image/png" or "image/jpeg"
    local cmd = { "sh", "-c", string.format("xclip -selection clipboard -t %q -o > %q", mime, dst_path) }
    vim.fn.system(cmd)
    return vim.v.shell_error == 0
  end


  if has_exec("wl-paste") then
    -- Try Wayland first
    local mime = (ext == "png") and "image/png" or "image/jpeg"
    -- write file
    local cmd = { "sh", "-c", string.format("wl-paste --type %q > %q", mime, dst_path) }
    vim.fn.system(cmd)
    return vim.v.shell_error == 0
  end

  return false
end

local function insert_latex_for(relpath)
  local text
  if insert_mode == "fig_macro" then
    text = build_fig_macro(relpath)                 -- single-line string
    vim.api.nvim_put({ text }, "", true, true)
  else
    text = build_figure_env(relpath)                -- multi-line string
    local lines = vim.split(text, "\n", { plain = true })
    -- Insert *below* the cursor like normal `o` behavior:
    vim.api.nvim_put(lines, "", true, true)
  end
end


function M.smart_paste_or_image()
  local ok, ext = clipboard_has_image()
  if not ok then
    -- No image: do a normal paste (respect mode)
    local mode = vim.api.nvim_get_mode().mode
    if mode:match("^i") then
      -- insert-mode: behave like <C-r>+ (paste from clipboard)
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-r>+", true, false, true), "i", false)
    else
      -- normal/visual: plain 'p'
      vim.api.nvim_feedkeys("p", "n", false)
    end
    return
  end

  -- We have an image: build folder + filename
  local dir, base = current_tex_info()
  if dir == "" or base == "" then
    vim.notify("No current TeX file path—cannot derive figures folder.", vim.log.levels.ERROR)
    return
  end

  local fig_dir = dir .. "/" .. base .. "_figures"
  ensure_dir(fig_dir)

  local fname = string.format("fig_%s.%s", now_stamp(), ext)
  local fullpath = fig_dir .. "/" .. fname

  local saved = save_clipboard_image(fullpath, ext)
  if not saved then
    vim.notify("Failed to save clipboard image. (Need wl-paste or xclip)", vim.log.levels.ERROR)
    return
  end

  -- Make path relative to TeX file dir for LaTeX
  local relpath = base .. "_figures/" .. fname
  insert_latex_for(relpath)
  vim.notify("Inserted figure: " .. relpath, vim.log.levels.INFO)
end

return M

