// Cram-Anything study-notes layout. build.py writes the .typ that imports this.
#import "cram.typ": src, warn, term, example, cjk-fonts

#let notes(title: "", lang: "en", paper: "a4", body) = {
  set page(paper: paper, margin: (x: 2cm, y: 1.8cm), numbering: "1")
  set text(size: 10pt, lang: lang, font: cjk-fonts, fallback: true)
  set par(leading: 0.62em, spacing: 0.8em)
  set list(indent: 0.4em, body-indent: 0.4em, spacing: 0.6em)
  set table(inset: 4pt, stroke: 0.4pt + luma(140))
  show heading.where(level: 1): it => block(above: 1.3em, below: 0.6em, width: 100%,
    stroke: (bottom: 1.2pt + rgb("#1d4ed8")), inset: (bottom: 3pt), text(size: 1.25em, fill: rgb("#1d4ed8"), it.body))
  show heading.where(level: 2): it => block(above: 1em, below: 0.4em, text(size: 1.08em, it.body))
  show heading.where(level: 3): it => block(above: 0.8em, below: 0.3em, text(size: 1em, fill: luma(60), it.body))
  if title != "" { align(center, text(size: 1.7em, weight: "bold", title)); v(0.4em) }
  body
}
