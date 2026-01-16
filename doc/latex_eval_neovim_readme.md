# latex_eval (Neovim) — README

A tiny Neovim + Python helper to evaluate **LaTeX math** inline. Works for **numeric** and **symbolic (LaTeX)** output, driven by SymPy inside your Neovim venv.

---

## What it does
- **Numeric eval**: Parses the math, evaluates it, and inserts a rounded value (default: **3 decimal places**).
- **Symbolic eval**: Simplifies algebra and prints **LaTeX** (e.g., `e^{2 j k \omega}`), using **j** as the imaginary unit (EE-style).
- **Smart LHS capture**: With the cursor after an `=`, it evaluates the **left-hand side segment between the nearest `=` to the left and the previous `=`** (or line start). Result is inserted **at the cursor** (e.g., inside `$...$`).
- **Fallback**: If no `=` to the left, evaluates the **whole line** and appends/updates `= result`.

---

## File layout
- **Lua helper**: `~/.config/nvim/lua/custom/latex_eval.lua`
- **Keybinds (LaTeX only)**: `~/.config/nvim/ftplugin/tex.lua`
- **Python CLI**: `~/.local/bin/latex_eval.py`
- **Neovim Python host** (already set): in `init.lua`
  ```lua
  local py = vim.fn.expand '~/.venvs/nvim/bin/python'
  if vim.fn.executable(py) == 1 then vim.g.python3_host_prog = py end
  ```

---

## Dependencies
- Python packages in **nvim venv**: `sympy`, `antlr4-python3-runtime==4.11.*`
  ```bash
  ~/.venvs/nvim/bin/pip install sympy "antlr4-python3-runtime==4.11.*"
  ```

---

## Keybinds
Put in `ftplugin/tex.lua`:
```lua
-- Numeric: evaluate and insert number (3 dp)
vim.keymap.set({ 'n', 'v' }, '<leader>ev', function()
  require('custom.latex_eval').eval_and_insert('numeric')
end, { buffer = true, desc = 'Evaluate LaTeX (numeric)' })

-- Symbolic: simplify and insert LaTeX
vim.keymap.set({ 'n', 'v' }, '<leader>es', function()
  require('custom.latex_eval').eval_and_insert('symbolic')
end, { buffer = true, desc = 'Evaluate LaTeX (symbolic)' })

-- Optional: both (symbolic then numeric on next line)
-- vim.keymap.set({ 'n', 'v' }, '<leader>eb', function()
--   require('custom.latex_eval').eval_and_insert('both')
-- end, { buffer = true, desc = 'Evaluate LaTeX (both)' })
```

---

## Usage patterns
### 1) Cursor-after-`=` (smart LHS segment)
Inline:
```
$ I_{G}=\frac{50}{32.2}\,(0.6)^2 = ▮ $
```
Press `<leader>ev` → inserts value at ▮ **inside** `$...$`.

Display math:
```
$$
t_b = \tfrac12\Big(\tfrac{30}{32.2}\Big)(10)^2 = ▮
$$
```
Press `<leader>ev` → evaluates only the LHS before that `=` and inserts the result at the cursor.

### 2) No equals on the line
```
E = \tfrac12 m v^2
```
Press `<leader>ev` → appends `= <value>` (or replaces after first `=` if present).

### 3) Visual mode
Select any LaTeX math (e.g., `\frac{(x+1)^2-(x-1)^2}{4x}`) and press `<leader>es` → selection is **replaced** by simplified LaTeX (e.g., `1`).

---

## Behavior details
- **LHS capture**
  - Takes text **up to the cursor**. Finds the **nearest `=`** to the left (call it `eq_k`).
  - Starts from the previous `=` (`eq_{k-1}`) **+ 1** (or start-of-line if none), and **ends at** `eq_k - 1`.
  - Trims whitespace, ignores empty.
- **Insertion point**
  - In normal mode (LHS capture hit): inserts **exactly at cursor** (won’t disturb `$...$`).
  - In fallback (no `=`): updates the current line via `insert_result_on_line` (append/replace).

---

## Python CLI options
- `--mode {numeric,symbolic,both}` (default: `numeric`)
- `--places N` (default: `3`) → decimal **places** for numeric output.

Examples:
```bash
~/.venvs/nvim/bin/python ~/.local/bin/latex_eval.py --mode symbolic <<< "\\frac{e^{j k \\omega}}{e^{-j k \\omega}}"
# -> e^{2 j k \omega}

~/.venvs/nvim/bin/python ~/.local/bin/latex_eval.py --places 4 <<< "\\tfrac12(\\tfrac{20}{32.2})(-10)^2"
# -> 31.0559
```

---

## Implementation notes
### `latex_eval.py`
- Strips surrounding math wrappers: `$...$`, `$$...$$`, `\(...\)`, `\[...\]`.
- If an `=` exists, uses the **RHS** of the string passed in (pairs with the Lua LHS capture so you can still paste whole lines/visual selections and get the right side evaluated).
- Uses `simplify` for symbolic mode and `sympy.printing.latex.latex` to emit **LaTeX**.
- Maps free symbols `j` or `i` → `I` (imaginary unit), then prints as **`j`** in LaTeX.
- Numeric prints are `float(N(expr))` to the configured decimal **places**.

### `latex_eval.lua`
- Visual: replaces selection with tool output.
- Normal: tries `lhs_before_cursor(line, col)`; if found, sends that string to Python and inserts output at the cursor. Else, falls back to whole-line update logic.

---

## Troubleshooting
- **`ModuleNotFoundError: sympy`**: Ensure you installed into the **same venv** Neovim uses.
  ```vim
  :echo g:python3_host_prog
  ```
  ```bash
  ~/.venvs/nvim/bin/pip show sympy
  ```
- **ANTLR version mismatch**: SymPy’s LaTeX parser expects `antlr4-python3-runtime==4.11.*`.
  ```bash
  ~/.venvs/nvim/bin/pip install "antlr4-python3-runtime==4.11.*"
  ```
- **Nothing inserts**: Check that your cursor is **after** an `=` for LHS mode, or try fallback by putting no `=` on the line.

---

## Customization quick hits
- **Rounding**: Change default with `--places` or set a fixed value in `numeric_str`.
- **Imaginary unit**: Keep EE-style `j` (default) or change `use_j=False` in `latex_str`.
- **Algebra style**: Use `factor`, `expand`, or `simplify` depending on your preference.
- **Keybinds**: Rebind to taste in `ftplugin/tex.lua`.
- **Modes per key**: e.g., `<leader>ev` numeric, `<leader>es` symbolic, `<leader>eb` both.

---

## Future ideas
- Treesitter-based nearest math node detection.
- Units support via `sympy.physics.units` or `pint` with a small LaTeX-to-units map.
- Floating preview window for outputs (non-destructive).
- History ring / quickfix list of recent evaluations.

---

## One-liner sanity checks
```bash
# Should print path to your nvim host python
nvim --headless +'echo g:python3_host_prog | q'

# Should show sympy in that venv
~/.venvs/nvim/bin/pip show sympy

# Quick numeric test
~/.venvs/nvim/bin/python - <<'PY'
from sympy.parsing.latex import parse_latex
from sympy import N
print(N(parse_latex(r"\tfrac12(\tfrac{20}{32.2})(-10)^2")))
PY
```

---

Happy typing! 🚀

