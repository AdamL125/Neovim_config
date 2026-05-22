-- ~/.config/nvim/LuaSnip/snippets/tex/math.lua
local ls = require 'luasnip'
local s, t, i, fmt = ls.snippet, ls.text_node, ls.insert_node, require('luasnip.extras.fmt').fmt
local fmta = require('luasnip.extras.fmt').fmta
local rep = require('luasnip.extras').rep
local cond = require 'luasnip.tex.utils.conditions'

local function visual_or_insert(pos)
  return d(pos, function(_, snip)
    local sel = snip.env.SELECT_RAW
    if sel and #sel > 0 then
      return sn(nil, t(sel))
    else
      return sn(nil, i(1))
    end
  end)
end

-- New Auto Fraction Attempt

-- Helper: extract a smart numerator from "line_before_slash"
local function compute_numerator(line_before)
  -- Trim only trailing whitespace right before '/'
  line_before = line_before:gsub('%s+$', '')

  -- If the tail already looks like a fraction head, don't expand
  if line_before:match '\\frac%s*$' then
    return nil
  end

  -- ---- Case A: trailing balanced group right at the end ( ... ) /  or  ...] /  or  ...} /
  do
    local close = line_before:sub(-1)
    local open_for = { [')'] = '(', [']'] = '['}
    local open = open_for[close]
    if open then
      local depth = 0
      for pos = #line_before, 1, -1 do
        local ch = line_before:sub(pos, pos)
        if ch == close then
          depth = depth + 1
        elseif ch == open then
          depth = depth - 1
          if depth == 0 then
            local candidate = line_before:sub(pos) -- from matching opener to end
            local boundary = line_before:sub(1, pos - 1)
            -- Do not absorb if we'd include a prior \frac in the candidate
            -- if candidate:find('\\frac', 1, true) then
            -- 	break -- fall through to Case B
            -- end
            -- Also avoid jumping across top-level + - = while not nested
            -- (cheap guard: if boundary ends with one of them, we still allow)
            return boundary, candidate
          end
        elseif (ch == '+' or ch == '-' or ch == '=') and depth == 0 then
          -- Hitting a hard stop before we close => don't treat as Case A
          break
        end
      end
      -- If we didn't find a match, fall through to Case B
    end
  end

  -- ---- Case B: bracket-aware backward scan for a space-inclusive run
  -- Only stop at + - = $ when not nested; do not cross unmatched left bracket of current scope.
  local stop_at = { ['+'] = true, ['-'] = true, ['='] = true, ['$'] = true }

  local idx = #line_before
  if idx == 0 then
    return nil
  end

  local depth_par, depth_brk, depth_brc = 0, 0, 0

  while idx > 0 do
    local ch = line_before:sub(idx, idx)

    -- Track nesting first
    if ch == ')' then
      depth_par = depth_par + 1
    elseif ch == '(' then
      if depth_par > 0 then
        depth_par = depth_par - 1
      else
        -- Unmatched '(' for current scope: we're inside (...) → do not cross it
        -- idx = idx - 1
        break
      end
    elseif ch == ']' then
      depth_brk = depth_brk + 1
    elseif ch == '[' then
      if depth_brk > 0 then
        depth_brk = depth_brk - 1
      else
        -- idx = idx - 1
        break
      end
      elseif ch == '}' then
        depth_brc = depth_brc + 1
      elseif ch == '{' then
        if depth_brc > 0 then
          depth_brc = depth_brc - 1
        else
          -- idx = idx - 1
          break
        end
    end

    -- Only honor hard stops at top level
    if depth_par == 0 and depth_brk == 0 and depth_brc == 0 then
      if stop_at[ch] then
        break -- do not include the stop token
      end
    end

    idx = idx - 1
  end

  local boundary = line_before:sub(1, idx)
  local run = line_before:sub(idx + 1)

  -- If empty or only spaces, cancel
  run = run:gsub('^%s+', '')
  if run == '' then
    return nil
  end

  -- Do not absorb if the run already contains a \frac
  if run:find('\\frac', 1, true) then
    return nil
  end

  return boundary, run
end
--
-- -- Helper: extract a smart numerator from "line_before_slash"
-- local function compute_numerator(line_before)
--   -- Rule 0: If there's already a trailing whitespace, trim just the tail (keeps inner spaces)
--   line_before = line_before:gsub('%s+$', '')
--
--   -- If the last char is ')', try to find the matching '(' (balanced, unlimited depth)
--   if line_before:sub(-1) == ')' then
--     local depth = 0
--     for pos = #line_before, 1, -1 do
--       local ch = line_before:sub(pos, pos)
--       if ch == ')' then
--         depth = depth + 1
--       elseif ch == '(' then
--         depth = depth - 1
--         if depth == 0 then
--           local candidate = line_before:sub(pos) -- from matching '(' to end ( ... )
--           local boundary = line_before:sub(1, pos - 1) -- keep everything before '('
--           -- Safety: don’t cross a prior \frac
--           -- if candidate:find('\\frac', 1, true) then
--           --   return nil -- cancel
--           -- end
--           return boundary, candidate
--         end
--       end
--       -- Do not cross + - = going backwards while looking for '('
--       if (ch == '+' or ch == '-' or ch == '=') and depth == 0 then
--         break
--       end
--     end
--     -- If we failed to balance, fall through to token-run logic
--   end
--
--   -- Otherwise: collect a token run that may include spaces and TeX commands
--   -- We scan backward until start-of-line or one of the hard stop tokens: + - =
--   -- But we also abort if the run would cross a prior \frac (your rule).
--   local stop_at = { ['+'] = true, ['-'] = true, ['='] = true, ['$'] = true }
--   local idx = #line_before
--   if idx == 0 then
--     return nil
--   end
--
--   -- First, refuse if the tail already looks like a fraction head (avoid nesting surprises)
--   if line_before:match '\\frac%s*$' then
--     return nil
--   end
--
--   -- Walk left until a stop token or start
--   while idx > 0 do
--     local ch = line_before:sub(idx, idx)
--     if stop_at[ch] then
--       break
--     end
--     idx = idx - 1
--   end
--
--   local boundary = line_before:sub(1, idx)
--   local run = line_before:sub(idx + 1)
--   if run == '' then
--     return nil
--   end
--
--   -- If the run contains a full \frac{...} already, don’t absorb it
--   if run:find('\\frac', 1, true) then
--     return nil
--   end
--
--   -- Trim leading spaces in the run (but keep internal spaces like "x \\cdot 15")
--   run = run:gsub('^%s+', '')
--   if run == '' then
--     return nil
--   end
--
--   return boundary, run
-- end
--
-- helper to pull visual selection (standard LuaSnip pattern) Note: did this a different way
local function get_visual(_, parent)
  if not parent then
    return ls.text_node {}
  end
  local text = parent.snippet.env.SELECT_RAW or ''
  return ls.snippet_node(nil, ls.text_node(text))
end

return {

  -- Spacing helpers
  s({ trig = 'qs', snippetType = 'autosnippet' }, fmt('\\quad {}', { i(1) }), { condition = cond.in_mathzone }),

  s({ trig = 'qqs', snippetType = 'autosnippet' }, fmt('\\qquad {}', { i(1) }), { condition = cond.in_mathzone }),
  s({ trig = 'quad', snippetType = 'autosnippet' }, t '\\quad', { condition = cond.in_mathzone }),

  s({ trig = 'qquad', snippetType = 'autosnippet' }, t '\\qquad', { condition = cond.in_mathzone }),

  s({ trig = ';;', snippetType = 'autosnippet' }, t '\\;', { condition = cond.in_mathzone }),

  --------------------------------------------------------------------
  -- 🏛 Greek letters
  --------------------------------------------------------------------
  s({ trig = ';a', wordTrig = false, snippetType = 'autosnippet', desc = '\\alpha' }, t '\\alpha', { condition = cond.in_mathzone }),
  s({ trig = ';b', wordTrig = false, snippetType = 'autosnippet' }, t '\\beta', { condition = cond.in_mathzone }),
  s({ trig = ';g', wordTrig = false, snippetType = 'autosnippet' }, t '\\gamma', { condition = cond.in_mathzone }),
  s({ trig = ';G', wordTrig = false, snippetType = 'autosnippet' }, t '\\Gamma', { condition = cond.in_mathzone }),
  s({ trig = ';d', wordTrig = false, snippetType = 'autosnippet' }, t '\\delta', { condition = cond.in_mathzone }),
  s({ trig = ';D', wordTrig = false, snippetType = 'autosnippet' }, t '\\Delta', { condition = cond.in_mathzone }),
  s({ trig = ':e', wordTrig = false, snippetType = 'autosnippet' }, t '\\epsilon', { condition = cond.in_mathzone }),
  s({ trig = ';e', wordTrig = false, snippetType = 'autosnippet' }, t '\\varepsilon', { condition = cond.in_mathzone }),
  s({ trig = ';z', wordTrig = false, snippetType = 'autosnippet' }, t '\\zeta', { condition = cond.in_mathzone }),
  s({ trig = ';t', wordTrig = false, snippetType = 'autosnippet' }, t '\\theta', { condition = cond.in_mathzone }),
  s({ trig = ';T', wordTrig = false, snippetType = 'autosnippet' }, t '\\Theta', { condition = cond.in_mathzone }),
  s({ trig = ':t', snippetType = 'autosnippet' }, t '\\vartheta', { condition = cond.in_mathzone }),
  s({ trig = ';i', wordTrig = false, snippetType = 'autosnippet' }, t '\\iota', { condition = cond.in_mathzone }),
  s({ trig = ';k', wordTrig = false, snippetType = 'autosnippet' }, t '\\kappa', { condition = cond.in_mathzone }),
  s({ trig = ';l', wordTrig = false, snippetType = 'autosnippet' }, t '\\lambda', { condition = cond.in_mathzone }),
  s({ trig = ';L', wordTrig = false, snippetType = 'autosnippet' }, t '\\Lambda', { condition = cond.in_mathzone }),
  s({ trig = ';s', wordTrig = false, snippetType = 'autosnippet' }, t '\\sigma', { condition = cond.in_mathzone }),
  s({ trig = ';S', wordTrig = false, snippetType = 'autosnippet' }, t '\\Sigma', { condition = cond.in_mathzone }),
  s({ trig = ';u', wordTrig = false, snippetType = 'autosnippet' }, t '\\upsilon', { condition = cond.in_mathzone }),
  s({ trig = ';U', wordTrig = false, snippetType = 'autosnippet' }, t '\\Upsilon', { condition = cond.in_mathzone }),
  s({ trig = ';o', wordTrig = false, snippetType = 'autosnippet' }, t '\\omega', { condition = cond.in_mathzone }),
  s({ trig = ';O', wordTrig = false, snippetType = 'autosnippet' }, t '\\Omega', { condition = cond.in_mathzone }),
  s({ trig = 'ome', wordTrig = false, snippetType = 'autosnippet' }, t '\\omega', { condition = cond.in_mathzone }),
  s({ trig = 'Ome', wordTrig = false, snippetType = 'autosnippet' }, t '\\Omega', { condition = cond.in_mathzone }),
  s({ trig = 'tau', wordTrig = false, snippetType = 'autosnippet' }, t '\\tau', { condition = cond.in_mathzone }),
  s({ trig = 'Tau', wordTrig = false, snippetType = 'autosnippet' }, t '\\Tau', { condition = cond.in_mathzone }),
  s({ trig = 'mu', wordTrig = false, snippetType = 'autosnippet' }, t '\\mu', { condition = cond.in_mathzone }),
  s({ trig = 'nu', wordTrig = false, snippetType = 'autosnippet' }, t '\\nu', { condition = cond.in_mathzone }),

  s({ trig = 'rho', wordTrig = false, snippetType = 'autosnippet' }, t '\\rho', { condition = cond.in_mathzone }),
  s({ trig = 'eta', wordTrig = false, snippetType = 'autosnippet' }, t '\\eta', { condition = cond.in_mathzone }),

  -- Boolean Operators --
  s({ trig = 'xor', wordTrig = false, snippetType = 'autosnippet' }, t '\\oplus', { condition = cond.in_mathzone }),

  -- Insert a space after Greek letter if immediately followed by a letter 
  s(
    {
      trig = '(alpha|beta|gamma|Gamma|delta|Delta|epsilon|varepsilon|zeta|theta|Theta|vartheta|iota|kappa|lambda|Lambda|sigma|Sigma|upsilon|Upsilon|omega|Omega|tau|Tau|mu|rho|phi)([A-Za-z])',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 12 },
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return snip.captures[1] .. ' ' .. snip.captures[2]
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '(alpha|beta|gamma|Gamma|delta|Delta|epsilon|varepsilon|zeta|theta|Theta|vartheta|iota|kappa|lambda|Lambda|sigma|Sigma|upsilon|Upsilon|omega|Omega|tau|Tau|mu|rho|phi)(\\d)',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 5 }, -- optional perf guard
      snippetType = 'autosnippet',
      priority = 1,
      desc = 'Auto Greek letter subscript with negative lookbehind',
    },
    f(function(_, snip)
      local letter, digit = snip.captures[1], snip.captures[2]
      return letter .. '_{' .. digit .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),



  --------------------------------------------------------------------
  -- 🔣 Math symbols and relations
  --------------------------------------------------------------------
  s({ trig = 'ooo', wordTrig = false, snippetType = 'autosnippet' }, t '\\infty ', { condition = cond.in_mathzone }),
  s({ trig = 'pi', wordTrig = false, snippetType = 'autosnippet' }, t '\\pi ', { condition = cond.in_mathzone }),
  s({ trig = 'phi', wordTrig = false, snippetType = 'autosnippet' }, t '\\phi', { condition = cond.in_mathzone }),
  s({ trig = ';p', wordTrig = false, snippetType = 'autosnippet' }, t '\\phi', { condition = cond.in_mathzone }),
  s({ trig = 'sum', snippetType = 'autosnippet', priority = -1 }, t '\\sum', { condition = cond.in_mathzone }),
  s({ trig = 'prod', snippetType = 'autosnippet', priority = -1 }, t '\\prod', { condition = cond.in_mathzone }),

  -- Summation: \sum_{i=1}^{n}
  s(
    { trig = '\\sum', desc = 'Summation symbol with limits', wordTrig = false },
    fmt('\\sum_{{ {} = {} }}^{{ {} }} {}', {
      i(1, 'i'), -- index variable
      i(2, '1'), -- lower limit
      i(3, 'n'), -- upper limit
      i(4), -- summand
    }),
    { condition = cond.in_mathzone }
  ),

  -- Product: \prod_{k=1}^{n}
  s(
    { trig = '\\prod', desc = 'Product symbol with limits', wordTrig = false },
    fmt('\\prod_{{ {} = {} }}^{{ {} }} {}', {
      i(1, 'k'), -- index variable
      i(2, '1'), -- lower limit
      i(3, 'n'), -- upper limit
      i(4), -- term
    }),
    { condition = cond.in_mathzone }
  ),
  s({ trig = 'lim', snippetType = 'autosnippet' }, fmt('\\lim_{{ {} \\to {} }} {}', { i(1, 'n'), i(2, '\\infty'), i(3) }), { condition = cond.in_mathzone }),
  s({ trig = '+-', wordTrig = false, snippetType = 'autosnippet' }, t '\\pm ', { condition = cond.in_mathzone }),
  s({ trig = '-+', wordTrig = false, snippetType = 'autosnippet' }, t '\\mp ', { condition = cond.in_mathzone }),
  s({ trig = '...', snippetType = 'autosnippet' }, t '\\dots ', { condition = cond.in_mathzone }),
  s({ trig = 'nabl', snippetType = 'autosnippet' }, t '\\nabla ', { condition = cond.in_mathzone }),
  s({ trig = 'del', snippetType = 'autosnippet' }, t '\\nabla', { condition = cond.in_mathzone }),
  s({ trig = 'xx', wordTrig = false, snippetType = 'autosnippet' }, t '\\times ', { condition = cond.in_mathzone }),
  s({ trig = '**', wordTrig = false, snippetType = 'autosnippet' }, t '\\cdot ', { condition = cond.in_mathzone }),
  s({ trig = 'para', snippetType = 'autosnippet' }, t '\\parallel ', { condition = cond.in_mathzone }),
  s({ trig = 'perp', snippetType = 'autosnippet' }, t '\\perp ', { condition = cond.in_mathzone }),
  s({ trig = '===', snippetType = 'autosnippet' }, t '\\equiv ', { condition = cond.in_mathzone }),
  s({ trig = '!=', wordTrig = false, snippetType = 'autosnippet' }, t '\\neq ', { condition = cond.in_mathzone }),
  s({ trig = 'neq', wordTrig = false, snippetType = 'autosnippet' }, t '\\neq ', { condition = cond.in_mathzone }),
  s({ trig = '>=', wordTrig = false, snippetType = 'autosnippet' }, t '\\geq ', { condition = cond.in_mathzone }),
  s({ trig = '<=', wordTrig = false, snippetType = 'autosnippet' }, t '\\leq ', { condition = cond.in_mathzone }),
  s({ trig = '>>', wordTrig = false, snippetType = 'autosnippet' }, t '\\gg ', { condition = cond.in_mathzone }),
  s({ trig = '<<', wordTrig = false, snippetType = 'autosnippet' }, t '\\ll ', { condition = cond.in_mathzone }),
  s({ trig = 'simm', snippetType = 'autosnippet' }, t '\\sim ', { condition = cond.in_mathzone }),
  s({ trig = 'sim=', snippetType = 'autosnippet' }, t '\\simeq ', { condition = cond.in_mathzone }),
  s({ trig = 'prop', wordTrig = false, snippetType = 'autosnippet' }, t '\\propto ', { condition = cond.in_mathzone }),
  s({ trig = '<->', wordTrig = false, snippetType = 'autosnippet' }, t '\\leftrightarrow ', { condition = cond.in_mathzone }),
  s({ trig = '->', wordTrig = false, snippetType = 'autosnippet' }, t '\\to ', { condition = cond.in_mathzone }),
  s({ trig = ';>', wordTrig = false, snippetType = 'autosnippet' }, t '\\mapsto ', { condition = cond.in_mathzone }),
  s({ trig = 'mapsto', wordTrig = false, snippetType = 'autosnippet' }, t '\\mapsto ', { condition = cond.in_mathzone }),
  s({ trig = '=>', wordTrig = false, snippetType = 'autosnippet' }, t '\\implies ', { condition = cond.in_mathzone }),
  s({ trig = '=< ', wordTrig = false, snippetType = 'autosnippet' }, t '\\impliedby ', { condition = cond.in_mathzone }),
  s({ trig = 'forall', wordTrig = false, snippetType = 'autosnippet' }, t '\\forall ', { condition = cond.in_mathzone }),
  s({ trig = 'approx', wordTrig = false, snippetType = 'autosnippet' }, t '\\approx ', { condition = cond.in_mathzone }),
  s({ trig = 'div', wordTrig = false, snippetType = 'autosnippet' }, t '\\div ', { condition = cond.in_mathzone }),
  s({ trig = 'curl', wordTrig = false, snippetType = 'autosnippet' }, t '\\curl ', { condition = cond.in_mathzone }),
  s({ trig = 'angle', wordTrig = false, snippetType = 'autosnippet' }, t '\\angle ', { condition = cond.in_mathzone }),
  s({ trig = 'check', wordTrig = false, snippetType = 'autosnippet' }, t '\\quad \\checkmark ', { condition = cond.in_mathzone }),













  -- Set and logic
  s({ trig = 'and', snippetType = 'autosnippet' }, t '\\cap ', { condition = cond.in_mathzone }),
  s({ trig = 'orr', snippetType = 'autosnippet' }, t '\\cup ', { condition = cond.in_mathzone }),
  s({ trig = 'inn', snippetType = 'autosnippet' }, t '\\in ', { condition = cond.in_mathzone }),
  s({ trig = 'notin', snippetType = 'autosnippet' }, t '\\not\\in ', { condition = cond.in_mathzone }),
  s({ trig = 'sub' }, t '\\subset ', { condition = cond.in_mathzone }),
  s({ trig = 'sup=', snippetType = 'autosnippet' }, t '\\supseteq ', { condition = cond.in_mathzone }),
  s({ trig = 'eset', snippetType = 'autosnippet' }, t '\\emptyset ', { condition = cond.in_mathzone }),
  s({ trig = 'set', wordTrig = false, snippetType = 'autosnippet' }, fmt('\\{{ {} \\}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- Blackboard / calligraphic letters
  s({ trig = 'LL', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathcal{L}', { condition = cond.in_mathzone }),
  s({ trig = 'HH', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathcal{H}', { condition = cond.in_mathzone }),
  s({ trig = 'CC', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathbb{C}', { condition = cond.in_mathzone }),
  s({ trig = 'RR', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathbb{R}', { condition = cond.in_mathzone }),
  s({ trig = 'NN', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathbb{N}', { condition = cond.in_mathzone }),
  s({ trig = 'JJ', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathcal{J}', { condition = cond.in_mathzone }),
  s({ trig = 'ZZ', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathcal{Z}', { condition = cond.in_mathzone }),
  s({ trig = 'FF', wordTrig = false, snippetType = 'autosnippet' }, t '\\mathcal{F}', { condition = cond.in_mathzone }),

  -- ── Basic operations (sr, cb, rd, _, sts, sqrt, frac, exp, inverse)
  s({ trig = 'sr', snippetType = 'autosnippet', wordTrig = false }, t '^{2}', { condition = cond.in_mathzone }),
  s({ trig = 'cb', snippetType = 'autosnippet', wordTrig = false }, t '^{3}', { condition = cond.in_mathzone }),
  s({ trig = 'rd', snippetType = 'autosnippet', wordTrig = false }, fmt('^{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = '_', snippetType = 'autosnippet', wordTrig = false }, fmt('_{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),

  s({ trig = 'sq', snippetType = 'autosnippet', wordTrig = false }, fmt('\\sqrt{{ {} }}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'ee', snippetType = 'autosnippet', wordTrig = false }, fmt('e^{{ {} }}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'invs', snippetType = 'autosnippet', wordTrig = false }, t '^{-1}', { condition = cond.in_mathzone }),
  s(
    { trig = 'sts', snippetType = 'autosnippet', wordTrig = false, desc = '_{\\text{…}}' },
    fmta('_{\\text{<>}} <>', { i(1), i(2) }),
    { condition = cond.in_mathzone }
  ),

  -- Auto Fraction New Attempt
  s({
    -- greedy capture of everything before the slash; we’ll compute boundary+numerator in Lua
    trig = '(.+)/',
    regTrig = true,
    trigEngine = 'ecma',
    trigEngineOpts = { max_len = 200 }, -- allow longer LHS
    snippetType = 'autosnippet',
    desc = 'Auto fraction: balanced parens or space-aware numerator',
    -- Only in math zones
  }, {
    -- Build everything (boundary + \frac{numerator}{) in one function node
    f(function(_, snip)
      local before = snip.captures[1] or ''
      local boundary, numerator = compute_numerator(before)
      if not boundary or not numerator then
        -- Cancel: put text back exactly as typed (no expansion)
        return before .. '/'
      end
      return boundary .. '\\frac{' .. numerator .. '}{'
    end),
    i(1),
    t '}',
    i(0),
  }, { condition = cond.in_mathzone }),

  s(
    { trig = 'frac', snippetType = 'autosnippet', wordTrig = false },
    fmta('\\frac{<>}{<>} <> ', { i(1, 'x'), i(2, 'y'), i(3) }),
    { condition = cond.in_mathzone }
  ),

  --  ( ... )/  →  \frac{( ... )}{<cursor>} <jump>
  -- s({
  --   trig = '(\\((?:[^()]+|\\([^()]*\\))*\\))/(?!/)', -- match  -- (...) with optional one-level nested (..), then a single '/'
  --   regTrig = true,
  --   trigEngine = 'ecma',
  --   trigEngineOpts = { max_len = 10 },
  --   snippetType = 'autosnippet',
  --   desc = 'Auto fraction: parenthesized numerator',
  -- }, {
  --   f(function(_, snip)
  --     return '\\frac{' .. snip.captures[1] .. '}{'
  --   end),
  --   i(1),
  --   t '}',
  --   i(0),
  -- }, { condition = cond.in_mathzone }),
  --
  -- Auto-frac with command-aware boundary:
  -- matches:  (^ | [+ - = or space] | \SomeCmd<spaces>) <token> /
  -- result:   <boundary>\frac{<token>}{<cursor>}
  -- s({
  --   trig = '((?:^|[+\\-=\\s]|\\\\[A-Za-z]+\\s+))([A-Za-z0-9_\\\\{}\\[\\]\\(\\)\\.^]+)/',
  --   regTrig = true,
  --   trigEngine = 'ecma',
  --   trigEngineOpts = { max_len = 10 },
  --   snippetType = 'autosnippet',
  --   desc = 'Auto fraction with command-aware boundary',
  -- }, {
  --   -- put the exact boundary back as-typed
  --   f(function(_, snip)
  --     return snip.captures[1]
  --   end),
  --   -- build \frac{token}{...}
  --   f(function(_, snip)
  --     return '\\frac{' .. snip.captures[2] .. '}{'
  --   end),
  --   i(1),
  --   t '}',
  --   i(0),
  -- }, { condition = cond.in_mathzone }),

  -- Auto letter subscript: "A2" -> "A_{2}", but only if NOT preceded by a letter or backslash.
  s(
    {
      trig = '(?<![A-Za-z\\\\])([A-Za-z])(\\d)',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 5 }, -- optional perf guard
      snippetType = 'autosnippet',
      priority = 1,
      desc = 'Auto letter subscript with negative lookbehind',
    },
    f(function(_, snip)
      local letter, digit = snip.captures[1], snip.captures[2]
      return letter .. '_{' .. digit .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),

  -- ── Trigonometric helpers (backslash + spacing rules)
  -- Add backslash for bare trig names: /([^\\])(sin|cos|...)/ → \sin
  s(
    {
      trig = '(?<!\\\\)(arcsin|sin|arccos|cos|arctan|tan|csc|sec|cot|det|log|ln|sum|div|curl|iint|iiint|oint)',
      wordTrig = false,
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 8 },
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\' .. snip.captures[1]
    end, {}),
    { condition = cond.in_mathzone }
  ),

  -- Insert a space after trig function if immediately followed by a letter (skip 'h' to allow sinh, cosh)
  s(
    {
      trig = '(arcsin|sin|arccos|cos|arctan|tan|csc|sec|cot|log|ln|sum|div|curl|int|iint|iiint|oint)([A-Za-gi-z])',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 8 },
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return snip.captures[1] .. ' ' .. snip.captures[2]
    end, {}),
    { condition = cond.in_mathzone }
  ),

  -- Hyperbolic trig spacing
  s(
    {
      trig = '(sinh|cosh|tanh|coth)([A-Za-z])',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 8 },
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return snip.captures[1] .. ' ' .. snip.captures[2]
    end, {}),
    { condition = cond.in_mathzone }
  ),

  -- conj, Re, Im, bf, rm
  s({ trig = 'conj', snippetType = 'autosnippet' }, t '^{*}', { condition = cond.in_mathzone }),
  s({ trig = 'Re', snippetType = 'autosnippet' }, t '\\mathrm{Re}', { condition = cond.in_mathzone }),
  s({ trig = 'Im', snippetType = 'autosnippet' }, t '\\mathrm{Im}', { condition = cond.in_mathzone }),
  s({ trig = 'bf', snippetType = 'autosnippet' }, fmt('\\mathbf{{{}}}', { i(1) }), { condition = cond.in_mathzone }),
  s({ trig = 'rm', snippetType = 'autosnippet' }, fmt('\\mathrm{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- Linear algebra: (handled det in trig snippet) trace → \mathrm{Tr}
  s({ trig = 'trace', snippetType = 'autosnippet' }, t '\\mathrm{Tr}', { condition = cond.in_mathzone }),

  -- Specific conveniences
  s({ trig = 'xnn', snippetType = 'autosnippet' }, t 'x_{n}', { condition = cond.in_mathzone }),
  s({ trig = 'xii', snippetType = 'autosnippet', priority = 1 }, t 'x_{i}', { condition = cond.in_mathzone }),
  s({ trig = 'xjj', snippetType = 'autosnippet' }, t 'x_{j}', { condition = cond.in_mathzone }),
  s({ trig = 'xp1', snippetType = 'autosnippet' }, t 'x_{n+1}', { condition = cond.in_mathzone }),
  s({ trig = 'ynn', snippetType = 'autosnippet' }, t 'y_{n}', { condition = cond.in_mathzone }),
  s({ trig = 'yii', snippetType = 'autosnippet' }, t 'y_{i}', { condition = cond.in_mathzone }),
  s({ trig = 'yjj', snippetType = 'autosnippet' }, t 'y_{j}', { condition = cond.in_mathzone }),

  -- ── Decorators (hat/bar/dot/ddot/tilde/underline/vec) on preceding single letter
  s(
    {
      trig = '([A-Za-z])hat',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\hat{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])bar',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\bar{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])ddot',
      regTrig = true,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
      priority = 1,
    },
    f(function(_, snip)
      return '\\ddot{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])dot',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
      priority = -1,
    },
    f(function(_, snip)
      return '\\dot{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])tilde',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\tilde{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])und',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\underline{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])vec',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\vec{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])vv',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\vec{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = '([A-Za-z])bb',
      regTrig = true,
      wordTrig = false,
      trigEngine = 'pattern',
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\mathbf{' .. snip.captures[1] .. '}'
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
  {
    trig = '|(Bigg|bigg|Big|big)',
    regTrig = true,
    trigEngine = 'pattern',
    wordTrig = false,
    snippetType = 'autosnippet',
  },
  f(function(_, snip)
    local sizes = { big='\\big', Big='\\Big', bigg='\\bigg', Bigg='\\Bigg' }
    return sizes[snip.captures[2]] .. snip.captures[1]
  end, {}),
  { condition = cond.in_mathzone }
  ),

  -- Standalone decorators (your direct forms)
  s({ trig = 'hat', snippetType = 'autosnippet' }, fmt('\\hat{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'bar', snippetType = 'autosnippet' }, fmt('\\bar{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'ddot', snippetType = 'autosnippet' }, fmt('\\ddot{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'dot', snippetType = 'autosnippet' }, fmt('\\dot{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'tilde', snippetType = 'autosnippet' }, fmt('\\tilde{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'und', snippetType = 'autosnippet' }, fmt('\\underline{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'vec', snippetType = 'autosnippet' }, fmt('\\vec{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'bold', snippetType = 'autosnippet' }, fmt('\\mathbf{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'bb', snippetType = 'autosnippet' }, fmt('\\mathbf{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),


  -- arrows
  s({ trig = 'rarrow', snippetType = 'autosnippet' }, t '\\rightarrow ', { condition = cond.in_mathzone }),
  s({ trig = 'larrow', snippetType = 'autosnippet' }, t '\\leftarrow ', { condition = cond.in_mathzone }),
  s({ trig = 'darrow', snippetType = 'autosnippet' }, t '\\downarrow ', { condition = cond.in_mathzone }),
  s({ trig = 'uarrow', snippetType = 'autosnippet' }, t '\\uparrow ', { condition = cond.in_mathzone }),

  -- ── Integrals (+ helpers that mirror your Obsidian rules)
  -- Add backslash for bare "int"  ( /([^\\])int/  →  \int )
  s(
    {
      trig = '(?<!\\\\)(int)',
      regTrig = true,
      trigEngine = 'ecma',
      trigEngineOpts = { max_len = 8 },
      snippetType = 'autosnippet',
    },
    f(function(_, snip)
      return '\\' .. snip.captures[1]
    end, {}),
    { condition = cond.in_mathzone }
  ),

  -- \int … d(...)
  s({ trig = '\\int', wordTrig = false, desc = 'Integral with d…' }, fmt('\\int {} \\, d{} {}', { i(1), i(2, 'x'), i(3) }), { condition = cond.in_mathzone }),
  s(
    { trig = 'dint', snippetType = 'autosnippet' },
    fmt('\\int_{{{}}}^{{{}}} {} \\, d{} {}', { i(1, '0'), i(2, '1'), i(3), i(4, 'x'), i(5) }),
    { condition = cond.in_mathzone }
  ),
  s({ trig = 'oint', snippetType = 'autosnippet' }, t '\\oint', { condition = cond.in_mathzone }),
  s({ trig = 'iint', snippetType = 'autosnippet' }, t '\\iint', { condition = cond.in_mathzone }),
  s({ trig = 'iiint', snippetType = 'autosnippet' }, t '\\iiint', { condition = cond.in_mathzone }),
  s({ trig = 'oinf', snippetType = 'autosnippet' }, fmt('\\int_{{0}}^{{\\infty}} {} \\, d{} {}', { i(1), i(2, 'x'), i(3) }), { condition = cond.in_mathzone }),
  s(
    { trig = 'infi', snippetType = 'autosnippet' },
    fmt('\\int_{{-\\infty}}^{{\\infty}} {} \\, d{} {}', { i(1), i(2, 'x'), i(3) }),
    { condition = cond.in_mathzone }
  ),

  -- ── Derivatives
  s({ trig = 'dd[A-Za-z]',regTrig = true, trigEngine = 'pattern'}, t '\\frac{d}{dt} ', { condition = cond.in_mathzone }),
  s(
    {
      trig = 'dd([A-Za-z])([A-Za-z])',
      regTrig = true,
      trigEngine = 'pattern',
      desc = 'd(cap1)/d(cap2)',
    },
    f(function(_, snip)
      local A, B = snip.captures[1], snip.captures[2]
      return '\\frac{ d ' .. A .. ' }{ d ' .. B .. ' } '
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = 'dd2([A-Za-z])([A-Za-z])',
      regTrig = true,
      trigEngine = 'pattern',
      desc = 'd(cap1)/d(cap2)',
    },
    f(function(_, snip)
      local A, B = snip.captures[1], snip.captures[2]
      return '\\frac{ d^{2} ' .. A .. ' }{ d ' .. B .. '^{2}} '
    end, {}),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'par', desc = '∂y/∂x' },
    fmt('\\frac{{ \\partial {} }}{{ \\partial {} }} {}', { i(1, 'y'), i(2, 'x'), i(3) }),
    { condition = cond.in_mathzone }
  ),
  -- paAB → ∂A/∂B  (regex pa([A-Za-z])([A-Za-z]))
  s(
    {
      trig = 'pa([A-Za-z])([A-Za-z])',
      regTrig = true,
      trigEngine = 'pattern',
      desc = '∂(cap1)/∂(cap2)',
    },
    f(function(_, snip)
      local A, B = snip.captures[1], snip.captures[2]
      return '\\frac{ \\partial ' .. A .. ' }{ \\partial ' .. B .. ' } '
    end, {}),
    { condition = cond.in_mathzone }
  ),
  s(
    {
      trig = 'pa2([A-Za-z])([A-Za-z])',
      regTrig = true,
      trigEngine = 'pattern',
      desc = '∂(cap1)/∂(cap2)',
    },
    f(function(_, snip)
      local A, B = snip.captures[1], snip.captures[2]
      return '\\frac{ \\partial ^{2}' .. A .. ' }{ \\partial ' .. B .. '^{2} } '
    end, {}),
    { condition = cond.in_mathzone }
  ),


  -- Text
  s({ trig = 'text', snippetType = 'autosnippet' }, fmt('\\text{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = '"', wordTrig = false, snippetType = 'autosnippet' }, fmt('\\text{{{}}}{}', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- ⟨avg⟩
  s({ trig = 'avg', snippetType = 'autosnippet' }, fmta('\\langle <> \\rangle <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- |norm| and ‖Norm‖ (priority = 1)
  s({ trig = 'norm', snippetType = 'autosnippet', priority = 1 }, fmta('\\lvert <> \\rvert <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'Norm', snippetType = 'autosnippet', priority = 1 }, fmta('\\lVert <> \\rVert <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- ⌈ceil⌉ and ⌊floor⌋
  s({ trig = 'ceil', snippetType = 'autosnippet' }, fmta('\\lceil <> \\rceil <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'floor', snippetType = 'autosnippet' }, fmta('\\lfloor <> \\rfloor <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- mod → |x| y
  s({ trig = 'mod', snippetType = 'autosnippet' }, fmta('|<>|<>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  -- Physics
  s({ trig = 'kbt', snippetType = 'autosnippet', desc = 'k_B T' }, t 'k_{B}T', { condition = cond.in_mathzone }),

  s({ trig = 'msun', snippetType = 'autosnippet', desc = 'Solar mass M_\\odot' }, t 'M_{\\odot}', { condition = cond.in_mathzone }),

  -- Quantum Mechanics
  s({ trig = 'dag', snippetType = 'autosnippet', desc = '^{\\dagger}' }, t '^{\\dagger}', { condition = cond.in_mathzone }),

  s({ trig = 'o+', snippetType = 'autosnippet', desc = '\\oplus ' }, t '\\oplus ', { condition = cond.in_mathzone }),
  -- If you later want \\otimes:
  -- s({ trig = "ox", snippetType = "autosnippet" }, t("\\otimes "), { condition = cond.in_mathzone }),

  s({ trig = 'bra', snippetType = 'autosnippet', desc = '\\bra{…} …' }, fmta('\\bra{<>} <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  s({ trig = 'ket', snippetType = 'autosnippet', desc = '\\ket{…} …' }, fmta('\\ket{<>} <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  s(
    { trig = 'brk', snippetType = 'autosnippet', desc = '\\braket{ a | b } …' },
    fmta('\\braket{ <> | <> } <>', { i(1), i(2), i(3) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'outer', snippetType = 'autosnippet', desc = '\\ket{ψ}\\bra{ψ} …' },
    fmta('\\ket{<>} \\bra{<>} <>', { i(1, '\\psi'), rep(1), i(2) }),
    { condition = cond.in_mathzone }
  ),

  -- Chemistry
  s({ trig = 'pu', snippetType = 'autosnippet', desc = '\\pu{ ... }' }, fmta('\\pu{ <> }', { i(1) }), { condition = cond.in_mathzone }),

  s({ trig = 'cee', snippetType = 'autosnippet', desc = '\\ce{ ... }' }, fmta('\\ce{ <> }', { i(1) }), { condition = cond.in_mathzone }),

  s({ trig = 'he4', snippetType = 'autosnippet', desc = '{}^{4}_{2}He' }, t '{}^{4}_{2}He ', { condition = cond.in_mathzone }),

  s({ trig = 'he3', snippetType = 'autosnippet', desc = '{}^{3}_{2}He' }, t '{}^{3}_{2}He ', { condition = cond.in_mathzone }),

  s(
    { trig = 'iso', snippetType = 'autosnippet', desc = '{}^{A}_{Z}Element' },
    fmta('{}^{<>}_{<>}<>', { i(1, '4'), i(2, '2'), i(3, 'He') }),
    { condition = cond.in_mathzone }
  ),

  -- VISUAL wrappers: if there’s a selection, wrap it; else put an insert node.

  --    s(
  --  { trig = "wr(", snippetType = "autosnippet", wordTrig = false, desc = "Wrap with ( ... )" },
  --  { t("("), visual_or_insert(1), t(")"), i(0) }
  --),
  --
  --    s({ trig = "(", wordTrig=false, snippetType = "autosnippet", desc = "Wrap (...) or insert ($0)$1" },
  --      { t("("), visual_or_insert(1), t(")"), i(0) },
  --      { condition = cond.in_mathzone }),
  --
  --    s({ trig = "[", wordTrig=false, snippetType = "autosnippet", desc = "Wrap [...] or insert [$0]$1" },
  --      { t("["), visual_or_insert(1), t("]"), i(0) },
  --      { condition = cond.in_mathzone }),
  --
  --    s({ trig = "{",wordTrig=false, snippetType = "autosnippet", desc = "Wrap {...} or insert {$0}$1" },
  --      { t("{"), visual_or_insert(1), t("}"), i(0) },
  --      { condition = cond.in_mathzone }),
  --

  -- Non-VISUAL explicit versions (your second set)
  s(
    { trig = '(', snippetType = 'autosnippet', wordTrig = false, priority = -1, desc = '($0)$1' },
    fmta('(<>)<>', { i(1), i(2) })
    --{ condition = cond.in_mathzone }
  ),
  s({ trig = '{', snippetType = 'autosnippet', priority = -1, desc = '{ $0 }$1' }, fmta('\\{<>\\}<>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = '[', snippetType = 'autosnippet', wordTrig = false, priority = -1, desc = '[ $0 ]$1' }, fmta('[<>]<>', { i(1), i(2) })
		-- , { condition = cond.in_mathzone }
	),
  s({ trig = '|', snippetType = 'autosnippet', priority = -1, desc = '| $0 |$1' }, fmta('|<>|<>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'abs', snippetType = 'autosnippet', priority = -1, desc = '| $0 |$1' }, fmta('|<>|<>', { i(1), i(2) }), { condition = cond.in_mathzone }),



  s(
    { trig = 'angb', wordTrig = false, priority = -1, desc = '($0)$1' },
    fmta('\\langle<>\\rangle<>', { i(1), i(2) }),
    { condition = cond.in_mathzone }
  ),

  -- \left...\right... families
  s({ trig = 'lr(', snippetType = 'autosnippet' }, fmta('\\left( <> \\right) <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'lr{', snippetType = 'autosnippet' }, fmta('\\left\\{ <> \\right\\} <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'lr[', snippetType = 'autosnippet' }, fmta('\\left[ <> \\right] <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'lr|', snippetType = 'autosnippet' }, fmta('\\left| <> \\right| <>', { i(1), i(2) }), { condition = cond.in_mathzone }),
  s({ trig = 'lravg', snippetType = 'autosnippet' }, fmta('\\left\\langle <> \\right\\rangle <>', { i(1), i(2) }), { condition = cond.in_mathzone }),

  -- ── Matrix-style envs (multiline)
  s(
    { trig = 'pmat', snippetType = 'autosnippet', desc = 'pmatrix (multiline)' },
    fmta('\\begin{pmatrix}\n<>\n\\end{pmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'bmat', snippetType = 'autosnippet', desc = 'bmatrix (multiline)' },
    fmta('\\begin{bmatrix}\n<>\n\\end{bmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'Bmat', snippetType = 'autosnippet', desc = 'Bmatrix (multiline)' },
    fmta('\\begin{Bmatrix}\n<>\n\\end{Bmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'vmat', snippetType = 'autosnippet', desc = 'vmatrix (multiline)' },
    fmta('\\begin{vmatrix}\n<>\n\\end{vmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'Vmat', snippetType = 'autosnippet', desc = 'Vmatrix (multiline)' },
    fmta('\\begin{Vmatrix}\n<>\n\\end{Vmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'matrix', snippetType = 'autosnippet', desc = 'matrix (multiline)' },
    fmta('\\begin{matrix}\n<>\n\\end{matrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  -- ── Matrix-style envs (inline, lower priority so multiline wins by default)
  s(
    { trig = 'pmat', snippetType = 'autosnippet', priority = -1, desc = 'pmatrix (inline)' },
    fmta('\\begin{pmatrix}<>\\end{pmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'bmat', snippetType = 'autosnippet', priority = -1, desc = 'bmatrix (inline)' },
    fmta('\\begin{bmatrix}<>\\end{bmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'Bmat', snippetType = 'autosnippet', priority = -1, desc = 'Bmatrix (inline)' },
    fmta('\\begin{Bmatrix}<>\\end{Bmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'vmat', snippetType = 'autosnippet', priority = -1, desc = 'vmatrix (inline)' },
    fmta('\\begin{vmatrix}<>\\end{vmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'Vmat', snippetType = 'autosnippet', priority = -1, desc = 'Vmatrix (inline)' },
    fmta('\\begin{Vmatrix}<>\\end{Vmatrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'matrix', snippetType = 'autosnippet', priority = -1, desc = 'matrix (inline)' },
    fmta('\\begin{matrix}<>\\end{matrix}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  -- ── Other envs
  s(
    { trig = 'cases', snippetType = 'autosnippet', desc = 'cases (multiline)' },
    fmta('\\begin{cases}\n<>\n\\end{cases}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'aligned', snippetType = 'autosnippet', desc = 'align (multiline)' },
    fmta('\\begin{aligned}\n<>\n\\end{aligned}', { i(0) }),
    { condition = cond.in_mathzone }
  ),

  s(
    { trig = 'array', snippetType = 'autosnippet', desc = 'array (multiline)' },
    fmta('\\begin{array}\n<>\n\\end{array}', { i(0) }),
    { condition = cond.in_mathzone }
  ),
}
