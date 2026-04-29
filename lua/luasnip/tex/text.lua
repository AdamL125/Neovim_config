-- ~/.config/nvim/LuaSnip/snippets/tex/text.lua
local ls = require 'luasnip'
local s, t, i, fmt = ls.snippet, ls.text_node, ls.insert_node, require('luasnip.extras.fmt').fmt
local fmta = require('luasnip.extras.fmt').fmta
local rep = require('luasnip.extras').rep
local cond = require 'luasnip.tex.utils.conditions'
local sn = ls.snippet_node
local d  = ls.dynamic_node


return {

  -- Inline math delimiters: mk → $...$
  s({ trig = 'mk', snippetType = 'autosnippet', priority = -1, desc = 'Inline math: $...$' }, fmt('${}$', { i(1) }), { condition = cond.in_text }),

  -- Display math delimiters: dm → $$  (Need work tab out doesn't work as intended)
  s({ trig = 'dm', snippetType = 'autosnippet', priority = -1, desc = 'Display math: $$...$$' }, fmt('$$\n{}\n$$', { i(1) }), { condition = cond.in_text }),

  -- Environment wrapper: beg → \begin{}...\end{}
  s(
    { trig = 'beg', snippetType = 'autosnippet', priority = -1, desc = '\\begin{env} ... \\end{env}' },
    fmt('\\begin{{{}}}\n{}\n\\end{{{}}}', { i(1), i(2), rep(1) })  ),

  -- New University Lecture Document
  s(
    { trig = 'unilec', desc = 'New University Lecture LaTeX document template (full preamble)', wordTrig = true },
    fmta(
      [[
\documentclass[11pt]{article}

% ---------- Page + typography ----------
\usepackage[margin=1in]{geometry}
\usepackage{microtype}
\usepackage[autostyle=true]{csquotes}

% ---------- Math & symbols ----------
\usepackage{amsmath,amssymb,amsfonts,mathtools}
\usepackage{bm}
\usepackage{siunitx}
\usepackage{physics}

% ---------- Figures, tables, floats ----------
\usepackage{graphicx}
\usepackage{caption}
\usepackage{subcaption}
\usepackage{booktabs}
\usepackage{float}
\usepackage{placeins}
% ---------- Lists ----------
\usepackage{enumitem}

% ---------- TikZ / PGFPlots ----------
\usepackage{tikz}
\usepackage{pgfplots}
\pgfplotsset{compat=1.18}

% ---------- Hyperlinks & refs ----------
\usepackage[hidelinks]{hyperref}
\usepackage[nameinlink,capitalize]{cleveref}

% ---------- Code (choose one) ----------
% \usepackage{minted}   % requires -shell-escape on compile
\usepackage{listings}

% ---------- Bibliography (optional) ----------
% \usepackage[backend=biber,style=ieee]{biblatex}
% \addbibresource{refs.bib}

% ---------------Inkscape-figures------------
\usepackage{import}
\usepackage{pdfpages}
\usepackage{transparent}
\usepackage{xcolor}

\newcommand{\incfig}[2][1]{%
    \def\svgwidth{#1\columnwidth}
    \import{./figures/}{#2.pdf_tex}
}

\pdfsuppresswarningpagegroup=1
% ---------- Course metadata macros ----------
\newcommand{\university}{<>}
\newcommand{\coursename}{<>}
\newcommand{\courseterm}{<>}
\newcommand{\lecturename}{<>}
\newcommand{\lectureno}{<>}
\newcommand{\instructor}{<>}
\newcommand{\thedate}{<>}

% ---------- Header / Footer ----------
\usepackage{fancyhdr}
\pagestyle{fancy}
\fancyhf{}
\lhead{\coursename}
\chead{Lecture \lectureno: \lecturename}
\rhead{\thedate}
\cfoot{\thepage}
% ---------- Title ----------
\title{\coursename \\ \large Lecture \lectureno: \lecturename}
\author{Adam Lund}
\date{\thedate}

\begin{document}
\maketitle

\noindent \textbf{University:} \university \\
\textbf{Term:} \courseterm

\tableofcontents
\bigskip

\section{Overview}
<>

\section{Key Definitions}
\begin{itemize}[leftmargin=1.25em]
  \item <>
\end{itemize}

\section{Examples}
<>

\section{Notes / References}
<>

% \printbibliography  % uncomment if using biblatex

\end{document}
    ]],
      {
        i(1, 'University of Alberta'), -- \university
        i(2, 'MEC E 230 — Thermodynamics I'), -- \coursename
        i(3, 'Fall 2025'), -- \courseterm
        i(4, 'Lecture Content'), -- \lecturename
        i(5, '#'), -- \lectureno
        i(6, 'Adam Lund'), -- \Your Name
        i(7, '\\today'), -- \thedate (keep \today or set fixed)
        i(8, 'Brief overview text goes here.'), -- Overview
        i(9, 'Definition 1; Definition 2; ...'), -- First key definition item
        i(10, 'Add worked examples here.'), -- Examples
        i(11, 'Citations / links / reminders.'), -- Notes
      }
    ),
    { condition = cond.in_text }
  ),

  -- New University Lecture Document
  s(
    { trig = 'barebones', desc = 'BareBones Note Taking', wordTrig = true },
    fmta(
      [[
\documentclass[11pt]{article}

% ---------- Page + typography ----------
\usepackage[margin=1in]{geometry}
\usepackage{microtype}
\usepackage[autostyle=true]{csquotes}

% ---------- Math & symbols ----------
\usepackage{amsmath,amssymb,amsfonts,mathtools}
\usepackage{bm}
\usepackage{siunitx}
\usepackage{physics}

% ---------- Figures, tables, floats ----------
\usepackage{graphicx}
\usepackage{caption}
\usepackage{subcaption}
\usepackage{booktabs}
\usepackage{float}
\usepackage{placeins}
% ---------- Lists ----------
\usepackage{enumitem}
\usepackage{multicol}

% ---------- TikZ / PGFPlots ----------
\usepackage{tikz}
\usepackage{pgfplots}
\pgfplotsset{compat=1.18}

% ---------- Hyperlinks & refs ----------
\usepackage[hidelinks]{hyperref}
\usepackage[nameinlink,capitalize]{cleveref}

% ---------- Code (choose one) ----------
\usepackage{listings}

% ---------- Course metadata macros ----------
\newcommand{\coursename}{<>}
\newcommand{\topic}{<>}
\newcommand{\thedate}{<>}

% ---------------Inkscape-figures------------
\usepackage{import}
\usepackage{pdfpages}
\usepackage{transparent}
\usepackage{xcolor}

\newcommand{\incfig}[2][1]{%
    \def\svgwidth{#1\columnwidth}
    \import{./figures/}{#2.pdf_tex}
}

% ---------- Handy macros ----------
\newcommand{\bx}[1]{\fbox{\parbox{\linewidth}{#1}}}
\newcommand{\tbf}[1]{\textbf{#1}}
\newcommand{\eqbox}[1]{\boxed{\displaystyle #1}}

% ---------- Header / Footer ----------
\usepackage{fancyhdr}
\pagestyle{fancy}
\fancyhf{}
\lhead{\coursename}
\chead{Topic: \topic}
\rhead{Adam Lund \thedate}
\cfoot{\thepage}
% ---------- Title ----------
\title{\coursename \\ \large \topic  }
\author{Adam Lund } \date{\thedate} 

\begin{document}

\maketitle

\tableofcontents
\bigskip

\section{<>}
<>











\end{document}
    ]],
      {
        i(1, 'Course'), -- \coursename
        i(2, 'Overview'),
        i(3, '\\today'), -- \thedate (keep \today or set fixed)
        i(4, '\\topic'), -- \topic
        i(5, 'Write Here'), -- Overview
      }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'concept', desc = 'Insert Concept Mastery Sheet template (text mode)' },
    fmta(
      [[
% --- Concept Mastery Sheet ---
\section*{<>}
\addcontentsline{toc}{section}{<>}

\subsection*{Context}
<> % Where does it appear? Why does it matter?

\subsection*{Core Intuition}
<> % Plain-language/physical intuition; link to what you already know.

\subsection*{Formal Definition / Equations}
<> % State the exact definition or key equations.
\begin{itemize}
  \item <> % Symbol/term explanation
  \item <> % Symbol/term explanation
\end{itemize}

\subsection*{Assumptions \& Conditions}
\begin{itemize}
  \item <>
  \item <>
\end{itemize}

\subsection*{Worked Example}
\paragraph{Problem.} <>
\paragraph{Why this applies.} <>
\paragraph{Solution (annotated).}
\begin{align*}
  <> & <> \\
  <> & <>
\end{align*}
\emph{Key pattern: } <>

\subsection*{Common Variations \& Pitfalls}
\begin{itemize}
  \item <>
  \item <>
\end{itemize}

\subsection*{Connections}
\begin{itemize}
  \item \textbf{Builds on:} <>
  \item \textbf{Used by:} <>
\end{itemize}

\subsection*{Self-Check}
\begin{enumerate}
  \item Can I explain it out loud without notes? <>
  \item Can I derive the main equation? <>
  \item Can I solve a novel problem with it? <>
  \item Can I identify when \emph{not} to use it? <>
\end{enumerate}
]],
      {
        i(1, 'Concept Name'),
        i(2, 'Concept Name (TOC)'),

        i(3, 'Where it shows up; why it matters.'),

        i(4, 'Core mental model / analogy.'),

        i(5, 'Precise statement / equations.'),
        i(6, 'Symbol 1: meaning'),
        i(7, 'Symbol 2: meaning'),

        i(8, 'Assumption/condition 1'),
        i(9, 'Assumption/condition 2'),

        i(10, 'State the problem clearly.'),
        i(11, 'Which principle applies and why.'),
        i(12, 'First step / transformation'),
        i(13, 'Rationale/result'),
        i(14, 'Next step'),
        i(15, 'Rationale/result'),
        i(16, 'What pattern mattered?'),

        i(17, 'Variation/pitfall 1'),
        i(18, 'Variation/pitfall 2'),

        i(19, 'Prerequisites it builds on'),
        i(20, 'Later topics that use this'),

        i(21, 'My answer / confidence note'),
        i(22, 'My answer / derivation plan'),
        i(23, 'What problem did I try?'),
        i(24, 'When not to use / edge cases'),
      }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'ConceptTemplate', desc = 'Standalone Concept Mastery Sheet (full .tex file)' },
    fmta(
      [[
\documentclass[11pt]{article}

% ---------- Packages ----------
\usepackage[margin=1in]{geometry}
\usepackage{amsmath, amssymb, mathtools}
\usepackage{microtype}
\usepackage[T1]{fontenc}
\usepackage{lmodern}
\usepackage{enumitem}
\usepackage{xcolor}
\usepackage{hyperref}
\usepackage[nameinlink,noabbrev]{cleveref}
\usepackage{parskip} % no paragraph indent

% ---------- Metadata ----------
\newcommand{\ConceptName}{<>}
\newcommand{\Course}{<>}
\newcommand{\AuthorName}{<>}
\newcommand{\ConceptDate}{\today}

% ---------- Hyperref ----------
\hypersetup{
  colorlinks=true,
  linkcolor=blue,
  citecolor=blue,
  urlcolor=blue,
  pdfauthor={\AuthorName},
  pdftitle={\ConceptName},
  pdfsubject={\Course}
}

% ---------- Helpers ----------
\newcommand{\sym}[1]{\textbf{#1}: }
\newcommand{\todo}[1]{\textcolor{gray}{\textit{[#1]}}}

% ---------- Title ----------
\title{\ConceptName}
\author{\AuthorName \quad|\quad \Course}
\date{\ConceptDate}

\begin{document}
\maketitle
% \tableofcontents

\section*{Context}
<>

\section*{Core Intuition}
<>

\section*{Formal Definition / Key Equations}
<>

\[
  <>
\]

\begin{itemize}[leftmargin=1.25em]
  \item \sym{Symbol 1} <>
  \item \sym{Symbol 2} <>
  \item \sym{Parameters} <>
\end{itemize}

\section*{Assumptions \& Conditions}
\begin{itemize}[leftmargin=1.25em]
  <>\item <>
  \item <>
\end{itemize}

\section*{Worked Example}
\paragraph{Problem.} <>

\paragraph{Why this applies.} <>

\paragraph{Solution (annotated).}
\begin{align*}
  <> & \quad <> \\
  <> & \quad <> \\
  <> & \quad <>
\end{align*}

\emph{Key pattern:} <>

\section*{Common Variations \& Pitfalls}
\begin{itemize}[leftmargin=1.25em]
  \item <>
  \item <>
  \item <>
\end{itemize}

\section*{Connections}
\begin{itemize}[leftmargin=1.25em]
  \item \textbf{Builds on:} <>
  \item \textbf{Used by:} <>
  \item \textbf{Related tools:} <>
\end{itemize}

\section*{Self-Check}
\begin{enumerate}[leftmargin=1.25em]
  \item <>
  \item <>
  \item <>
  \item <>
\end{enumerate}

\end{document}
]],
      {
        -- Metadata
        i(1, [[<Concept Name>]]),
        i(2, [[<Course / Context>]]),
        i(3, [[<Your Name>]]),

        -- Context
        i(4, [[\todo{Where does this appear? Why is it useful? What problems does it solve?}]]),

        -- Core Intuition
        i(5, [[\todo{Plain/physical/visual model. Connect to prior knowledge.}]]),

        -- Formal def / equations (paragraph)
        i(6, [[\todo{State the exact definition or equations. Then annotate symbols.}]]),

        -- Main displayed equation(s)
        i(7, [[\todo{Write main equation(s) here}]]),

        -- Symbol explanations
        i(8, [[\todo{Meaning/units/role}]]),
        i(9, [[\todo{Meaning/units/role}]]),
        i(10, [[\todo{Ranges, special cases, limits}]]),

        -- Assumptions & Conditions (first line allows adding a bullet easily)
        i(11, [[\item \todo{Assumption/condition 1}]]),
        i(12, [[\todo{Assumption/condition 2}]]),
        i(13, [[\todo{What fails if assumptions are broken?}]]),

        -- Worked Example
        i(14, [[\todo{State the problem with givens/asks.}]]),
        i(15, [[\todo{Which principle/formula applies and why.}]]),

        -- Annotated solution lines
        i(16, [[\todo{Step 1 / transformation}]]),
        i(17, [[\todo{Reason/result}]]),
        i(18, [[\todo{Step 2}]]),
        i(19, [[\todo{Reason/result}]]),
        i(20, [[\todo{Conclude}]]),
        i(21, [[\todo{Answer with units + sanity check}]]),

        -- Key pattern
        i(22, [[\todo{What reasoning/structure made this work?}]]),

        -- Variations & pitfalls
        i(23, [[\todo{Variation 1 (how it appears in disguise)}]]),
        i(24, [[\todo{Pitfall 1 (frequent mistake)}]]),
        i(25, [[\todo{Edge cases / exceptions}]]),

        -- Connections
        i(26, [[\todo{Prerequisites}]]),
        i(27, [[\todo{Later topics/projects}]]),
        i(28, [[\todo{Alternative methods; when to prefer each}]]),

        -- Self-check
        i(29, [[\todo{Explain it aloud without notes.}]]),
        i(30, [[\todo{Derive the main equation from first principles.}]]),
        i(31, [[\todo{Solve a novel problem; identify cues that triggered this concept.}]]),
        i(32, [[\todo{Name situations where not to use it; identify failure modes.}]]),
      }
    ),
    { condition = cond.in_text }
  ),

  --------------------------------------------------------------------
  -- Inline formatting
  --------------------------------------------------------------------
  s(
    { trig = 'bb', desc = '\\textbf{...}', wordTrig = true, snippetType = 'autosnippet' },
    fmta('\\textbf{<>}', { i(1, 'bold text') }),
    { condition = cond.in_text }
  ),

  s(
    { trig = ';it', desc = '\\emph{...}', wordTrig = true, snippetType = 'autosnippet' },
    fmta('\\emph{<>}', { i(1, 'emphasized text') }),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'tt', desc = '\\texttt{...}', wordTrig = true, snippetType = 'autosnippet' },
    fmta('\\texttt{<>}', { i(1, 'monospace') }),
    { condition = cond.in_text }
  ),

  s({ trig = 'verb', desc = '\\verb|...|', wordTrig = true }, fmta('\\verb|<>|', { i(1, 'inline code') }), { condition = cond.in_text }),

  s({ trig = 'qte', desc = '“smart quotes”', wordTrig = true }, fmta("``<>''", { i(1, 'quoted text') }), { condition = cond.in_text }),

  s({ trig = 'fn', desc = '\\footnote{...}', wordTrig = true }, fmta('\\footnote{<>}', { i(1, 'footnote text') }), { condition = cond.in_text }),

  s(
    { trig = 'vs', desc = '\\vspace{...}', wordTrig = true },
    fmta('\\vspace{<>em}\n\n<>', {
      i(1, '2'),
      i(2),
    }),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'huge', desc = '\\Huge{...}', wordTrig = true },
    fmta('\\Huge <> \\normalsize <>', {
      i(1),
      i(2),
    }),
    { condition = cond.in_text }
  ),

  s({ trig = 'nind', desc = '\\noindent', wordTrig = true }, fmta('\\noindent <>', { i(1) }), { condition = cond.i_text }),

  s({ trig = 'np', desc = '\\newpage', wordTrig = true }, fmta('\\newpage <>', { i(1) }), { condition = cond.in_text }),
  --------------------------------------------------------------------
  -- Sectioning
  --------------------------------------------------------------------
  s(
    { trig = 'sec', desc = '\\section{...} + label', wordTrig = true },
    fmta('\\section{<>}\n\\label{sec:<>}\n<>', {
      i(1, 'Section Title'),
      i(2, 'label'),
      i(3),
    }),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'ssec', desc = '\\subsection{...} + label', wordTrig = true },
    fmta('\\subsection{<>}\n\\label{subsec:<>}\n<>', {
      i(1, 'Subsection Title'),
      i(2, 'label'),
      i(3),
    }),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'sssec', desc = '\\subsubsection{...} + label', wordTrig = true },
    fmta('\\subsubsection{<>}\n\\label{subsubsec:<>}\n<>', {
      i(1, 'Subsubsection Title'),
      i(2, 'label'),
      i(3),
    }),
    { condition = cond.in_text }
  ),

  s({ trig = 'par', desc = '\\paragraph{...}', wordTrig = true }, fmta('\\paragraph{<>} <>', { i(1, 'Paragraph head'), i(2) }), { condition = cond.in_text }),

  s({ trig = 'tbf', desc = '\\tbf{...}', wordTrig = true }, fmta('\\tbf{<>} <>', { i(1, 'text'), i(2) }), { condition = cond.in_text }),

  s({ trig = 'eqbox', desc = '\\eqbox{...}', wordTrig = true }, 
  fmta(
	  [[
	  \eqbox{
	$$
	<>
	$$
	  } 
	  <>
	  ]], 
	  { i(1, 'text'), i(2) }), { condition = cond.in_text }),

  --------------------------------------------------------------------
  -- Lists
  --------------------------------------------------------------------
  s(
    { trig = 'itm', desc = 'itemize skeleton', wordTrig = true },
    fmta(
      [[
\begin{itemize}[leftmargin=1.25em]
  \item <>
\end{itemize}
]],
      { i(1, 'first item') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'enum', desc = 'enumerate skeleton', wordTrig = true },
    fmta(
      [[
\begin{enumerate}[leftmargin=1.25em,label=\arabic*.]
  \item <>
\end{enumerate}
]],
      { i(1, 'first item') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'desc', desc = 'description list', wordTrig = true },
    fmta(
      [[
\begin{description}[leftmargin=1.75em,style=nextline]
  \item[<>] <>
\end{description}
]],
      { i(1, 'term'), i(2, 'definition') }
    ),
    { condition = cond.in_text }
  ),

  --------------------------------------------------------------------
  -- Figures & Tables
  --------------------------------------------------------------------
  s(
    { trig = 'fig', desc = 'figure environment', wordTrig = true },
    fmta(
      [[
\begin{figure}[htbp]
  \centering
  \includegraphics[width=<>]{<>}
  \caption{<>}
  \label{fig:<>}
\end{figure}
\FloatBarrier
]],
      { i(1, '\\linewidth'), i(2, 'figures/filename'), i(3, 'Caption text'), i(4, 'label') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'subfig', desc = 'subfigure pair (subcaption pkg)', wordTrig = true },
    fmta(
      [[
\begin{figure}[htbp]
  \centering
  \begin{subfigure}{0.48\linewidth}
    \centering
    \includegraphics[width=\linewidth]{<>}
    \caption*{<>}
    \label{fig:<>a}
  \end{subfigure}
  \begin{subfigure}{0.48\linewidth}
    \centering
    \includegraphics[width=\linewidth]{<>}
    \caption*{<>}
    \label{fig:<>b}
  \end{subfigure}
  \caption{<>}
  \label{fig:<>}
\end{figure}
]],
      {
        i(1, 'figures/a'),
        i(2, 'Left caption'),
        i(3, 'label'),
        i(4, 'figures/b'),
        i(5, 'Right caption'),
        i(6, 'label'),
        i(7, 'Overall caption'),
        i(8, 'label'),
      }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'tbl', desc = 'table with booktabs', wordTrig = true },
    fmta(
      [[
\begin{table}[htbp]
  \centering
  \caption{<>}
  \label{tab:<>}
  \begin{tabular}{<>}
    \toprule
    <> \\
    \midrule
    <> \\
    \bottomrule
  \end{tabular}
\end{table}
]],
      { i(1, 'Caption text'), i(2, 'label'), i(3, 'l c r'), i(4, 'Header1 & Header2 & Header3'), i(5, 'a & b & c') }
    ),
    { condition = cond.in_text }
  ),

-- Karnaugh Maps

  s(
    { trig = "karn(%d)", regTrig = true },
    d(1, function(_, snip)

      local n = tonumber(snip.captures[1])
      local nodes = {}
      local idx = 1

      local function cell(default)
        local node = i(idx, default)
        idx = idx + 1
        return node
      end

      if n == 2 then

        nodes = {
          t({"\\[",
             "\\begin{array}{c|cc}",
             "   & B=0 & B=1\\\\ \\hline",
             "A=0 & "}),
             cell("m_0"), t(" & "), cell("m_1"), t({"\\\\",
             "A=1 & "}),
             cell("m_2"), t(" & "), cell("m_3"), t({"",
             "\\end{array}",
             "\\]"}),
        }
	elseif n == 3 then
	  -- 3-variable K-map (BC rows in Gray order 00,01,11,10; A columns 0,1)
	  nodes = {
	    t({"\\[",
	       "\\begin{array}{c|cc}",
	       "BC\\backslash A & 0 & 1\\\\ \\hline",
	       "00 & "}),
	       cell("m_0"), t(" & "), cell("m_4"), t({"\\\\",
	       "01 & "}),
	       cell("m_1"), t(" & "), cell("m_5"), t({"\\\\",
	       "11 & "}),
	       cell("m_3"), t(" & "), cell("m_7"), t({"\\\\",
	       "10 & "}),
	       cell("m_2"), t(" & "), cell("m_6"), t({"",
	       "\\end{array}",
	       "\\]"}),
	  }
            elseif n == 4 then

        nodes = {
          t({"\\[",
             "\\begin{array}{c|cccc}",
             "AB\\backslash CD & 00 & 01 & 11 & 10\\\\ \\hline",
             "00 & "}),
             cell("m_0"),  t(" & "), cell("m_1"),  t(" & "),
             cell("m_3"),  t(" & "), cell("m_2"),  t({"\\\\",
             "01 & "}),
             cell("m_4"),  t(" & "), cell("m_5"),  t(" & "),
             cell("m_7"),  t(" & "), cell("m_6"),  t({"\\\\",
             "11 & "}),
             cell("m_{12}"), t(" & "), cell("m_{13}"), t(" & "),
             cell("m_{15}"), t(" & "), cell("m_{14}"), t({"\\\\",
             "10 & "}),
             cell("m_8"),  t(" & "), cell("m_9"),  t(" & "),
             cell("m_{11}"), t(" & "), cell("m_{10}"), t({"",
             "\\end{array}",
             "\\]"}),
        }

      else
        nodes = { t("% Use karn2, karn3, or karn4") }
      end

      return sn(nil, nodes)

    end)
  ),






  --------------------------------------------------------------------
  -- Cross-refs & citations
  --------------------------------------------------------------------
  s({ trig = 'lbl', desc = '\\label{...}', wordTrig = true }, fmta('\\label{<>:<>}', { i(1, 'type'), i(2, 'key') }), { condition = cond.in_text }),

  s({ trig = 'cref', desc = '\\cref{...}', wordTrig = true }, fmta('\\cref{<>}', { i(1, 'key') }), { condition = cond.in_text }),

  s({ trig = 'Cref', desc = '\\Cref{...}', wordTrig = true }, fmta('\\Cref{<>}', { i(1, 'key') }), { condition = cond.in_text }),

  s({ trig = 'cite', desc = '\\cite{...}', wordTrig = true }, fmta('\\cite{<>}', { i(1, 'key') }), { condition = cond.in_text }),

  --------------------------------------------------------------------
  -- Code blocks (listings or minted)
  --------------------------------------------------------------------
  s(
    { trig = 'lst', desc = 'listings code block', wordTrig = true },
    fmta(
      [[
\begin{lstlisting}[language=<>]
<>
\end{lstlisting}
]],
      { i(1, 'Python'), i(2, '# code here') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'mint', desc = 'minted code block (needs -shell-escape)', wordTrig = true },
    fmta(
      [[
\begin{minted}[fontsize=\small]{<>}
<>
\end{minted}
]],
      { i(1, 'python'), i(2, '# code here') }
    ),
    { condition = cond.in_text }
  ),

  --------------------------------------------------------------------
  -- Blocks & environments
  --------------------------------------------------------------------
  s(
    { trig = 'blk', desc = 'centered block', wordTrig = true },
    fmta(
      [[
\begin{center}
<>
\end{center}
]],
      { i(1, 'Centered text') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'quote', desc = 'quote environment', wordTrig = true },
    fmta(
      [[
\begin{quote}
<>
\end{quote}
]],
      { i(1, 'Quoted passage') }
    ),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'multicol', desc = 'multicolumns', wordTrig = true },
    fmta(
      [[
\begin{multicols}{<>}
<>

\columnbreak

<>

\end{multicols}
]],
      { i(1, '2'), i(2, " "), i(3, " ") }
    ),
    { condition = cond.in_text }
  ),
  --------------------------------------------------------------------
  -- URLs & todo
  --------------------------------------------------------------------
  s({ trig = 'url', desc = '\\url{...}', wordTrig = true }, fmta('\\url{<>}', { i(1, 'https://example.com') }), { condition = cond.in_text }),

  s(
    { trig = 'href', desc = '\\href{url}{text}', wordTrig = true },
    fmta('\\href{<>}{<>}', { i(1, 'https://example.com'), i(2, 'link text') }),
    { condition = cond.in_text }
  ),

  s(
    { trig = 'todo', desc = '\\textbf{TODO: ...}', wordTrig = true },
    fmta('\\textbf{TODO:} <>', { i(1, 'finish this section') }),
    { condition = cond.in_text }
  ),

  --------------------------------------------------------------------
  -- Date helpers
  --------------------------------------------------------------------
  s({ trig = 'today', desc = '\\today', wordTrig = true }, fmta('\\today', {}), { condition = cond.in_text }),
}
