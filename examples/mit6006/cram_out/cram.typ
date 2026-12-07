// Cram-Anything cheatsheet layout. Import with:  #import "cram.typ": *

// Themes: pass theme: "classic" | "pastel" | "dark" to cheatsheet(), or --theme to build.py.
#let themes = (
  classic: (page: white, ink: black, head: white, soft: luma(240), cite: luma(115), warn: rgb("#b91c1c"), line: luma(140),
    palette: (rgb("#1d4ed8"), rgb("#b91c1c"), rgb("#047857"), rgb("#b45309"), rgb("#6d28d9"), rgb("#0e7490"))),
  pastel: (page: rgb("#fffdf8"), ink: rgb("#1f2937"), head: rgb("#1f2937"), soft: rgb("#f4efe6"), cite: luma(125), warn: rgb("#be123c"), line: luma(170),
    palette: (rgb("#bfdbfe"), rgb("#fecdd3"), rgb("#bbf7d0"), rgb("#fde68a"), rgb("#ddd6fe"), rgb("#a5f3fc"))),
  dark: (page: rgb("#0f172a"), ink: rgb("#e2e8f0"), head: rgb("#0f172a"), soft: rgb("#1e293b"), cite: rgb("#94a3b8"), warn: rgb("#fca5a5"), line: rgb("#475569"),
    palette: (rgb("#60a5fa"), rgb("#f87171"), rgb("#34d399"), rgb("#fbbf24"), rgb("#a78bfa"), rgb("#22d3ee"))),
)
#let _theme = state("cram-theme", "classic")
#let _t() = themes.at(_theme.get())
#let cjk-fonts = (
  "Libertinus Serif", "Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei",
  "Source Han Sans SC", "Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "SimSun",
  "Droid Sans Fallback",
)
#let _topic = counter("cram-topic")

// Source citation: #src("L3 p2") or #src("L3 p2-4", "L5 p1")
#let src(..refs) = context text(size: 0.72em, fill: _t().cite, refs.pos().map(r => box[\[#r\]]).join[ ])

// Things the exam punishes: conditions, sign conventions, classic mistakes.
#let warn(body) = context text(fill: _t().warn)[*!* #body]

// A term being defined.
#let term(body) = text(weight: "bold", body)

// One coloured block per topic. Colours cycle automatically.
#let topic(title, body) = {
  _topic.step()
  context {
    let t = _t()
    let c = t.palette.at(calc.rem(_topic.get().first() - 1, t.palette.len()))
    block(width: 100%, above: 3pt, below: 3pt, stroke: 0.5pt + c, {
      block(width: 100%, fill: c, inset: (x: 2.5pt, y: 1.6pt), above: 0pt, below: 0pt, sticky: true,
        text(fill: t.head, weight: "bold", title))
      block(width: 100%, inset: 2.5pt, above: 0pt, below: 0pt, body)
    })
  }
}

// Worked mini-example inside a topic.
#let example(body) = context block(width: 100%, fill: _t().soft, inset: 2pt, above: 2.5pt, below: 2.5pt)[*Ex.* #body]

// A memory hook you made up (rhyme, acronym, 口诀). Cite the page of the facts it encodes.
#let mnemonic(body) = context block(width: 100%, fill: _t().soft, stroke: (left: 1.5pt + rgb("#8b5cf6")), inset: (x: 3pt, y: 2pt), above: 2.5pt, below: 2.5pt)[
  #text(fill: rgb("#8b5cf6"), weight: "bold")[#if text.lang == "zh" [口诀] else [Mnemonic]] #body]

#let cheatsheet(
  title: "",
  cols: 4,
  paper: "us-letter",
  flipped: true,
  size: 6.5pt,
  margin: 0.55cm,
  lang: "en",
  theme: "classic",
  body,
) = {
  let theme = sys.inputs.at("theme", default: theme)
  _theme.update(theme)
  let t = themes.at(theme)
  // build.py searches for the largest size that fits and passes it here.
  let size = if "size" in sys.inputs { float(sys.inputs.size) * 1pt } else { size }
  set page(paper: paper, flipped: flipped, margin: margin, columns: cols, fill: t.page)
  set columns(gutter: 4pt)
  set text(size: size, lang: lang, font: cjk-fonts, fallback: true, fill: t.ink)
  set par(leading: 0.42em, spacing: 0.5em, justify: false)
  set list(indent: 0pt, body-indent: 2pt, spacing: 0.42em, marker: [•])
  set enum(indent: 0pt, body-indent: 2pt, spacing: 0.42em)
  set table(inset: 1.6pt, stroke: 0.3pt + t.line)
  show raw: set text(size: 0.92em)
  show math.equation.where(block: true): set block(above: 0.45em, below: 0.45em)
  if title != "" { block(below: 3pt, text(size: 1.25em, weight: "bold", title)) }
  body
}
