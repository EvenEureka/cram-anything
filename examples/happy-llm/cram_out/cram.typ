// Cram-Anything cheatsheet layout. Import with:  #import "cram.typ": *

#let palette = (
  rgb("#1d4ed8"), rgb("#b91c1c"), rgb("#047857"),
  rgb("#b45309"), rgb("#6d28d9"), rgb("#0e7490"),
)
#let cjk-fonts = (
  "Libertinus Serif", "Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei",
  "Source Han Sans SC", "Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "SimSun",
  "Droid Sans Fallback",
)
#let _topic = counter("cram-topic")

// Source citation: #src("L3 p2") or #src("L3 p2-4", "L5 p1")
#let src(..refs) = text(size: 0.72em, fill: luma(115))[\[#refs.pos().join(", ")\]]

// Things the exam punishes: conditions, sign conventions, classic mistakes.
#let warn(body) = text(fill: rgb("#b91c1c"))[*!* #body]

// A term being defined.
#let term(body) = text(weight: "bold", body)

// One coloured block per topic. Colours cycle automatically.
#let topic(title, body) = {
  _topic.step()
  context {
    let c = palette.at(calc.rem(_topic.get().first() - 1, palette.len()))
    block(width: 100%, above: 3pt, below: 3pt, stroke: 0.5pt + c, {
      block(width: 100%, fill: c, inset: (x: 2.5pt, y: 1.6pt), above: 0pt, below: 0pt,
        text(fill: white, weight: "bold", title))
      block(width: 100%, inset: 2.5pt, above: 0pt, below: 0pt, body)
    })
  }
}

// Worked mini-example inside a topic.
#let example(body) = block(width: 100%, fill: luma(240), inset: 2pt, above: 2.5pt, below: 2.5pt)[*Ex.* #body]

#let cheatsheet(
  title: "",
  cols: 4,
  paper: "us-letter",
  flipped: true,
  size: 6.5pt,
  margin: 0.55cm,
  lang: "en",
  body,
) = {
  // build.py searches for the largest size that fits and passes it here.
  let size = if "size" in sys.inputs { float(sys.inputs.size) * 1pt } else { size }
  set page(paper: paper, flipped: flipped, margin: margin, columns: cols)
  set columns(gutter: 4pt)
  set text(size: size, lang: lang, font: cjk-fonts, fallback: true)
  set par(leading: 0.42em, spacing: 0.5em, justify: false)
  set list(indent: 0pt, body-indent: 2pt, spacing: 0.42em, marker: [•])
  set enum(indent: 0pt, body-indent: 2pt, spacing: 0.42em)
  set table(inset: 1.6pt, stroke: 0.3pt + luma(140))
  show raw: set text(size: 0.92em)
  show math.equation.where(block: true): set block(above: 0.45em, below: 0.45em)
  if title != "" { block(below: 3pt, text(size: 1.25em, weight: "bold", title)) }
  body
}
