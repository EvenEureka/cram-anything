// Cram-Anything mock exam layout. Import with:  #import "cram-exam.typ": *
// The same file compiles twice: once as the paper, once with the answer key.

#let show-answers = sys.inputs.at("answers", default: "false") == "true"
#let _q = counter("cram-question")
#let cjk-fonts = (
  "Libertinus Serif", "Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei",
  "Source Han Sans SC", "Noto Serif CJK SC", "Source Han Serif SC", "Songti SC", "SimSun",
  "Droid Sans Fallback",
)

// #question(points: 6, answer: [...], src: ("L3 p2",))[Question text]
#let question(points: none, answer: none, src: (), space: 0cm, body) = {
  _q.step()
  let refs = if type(src) == str { (src,) } else { src }
  block(width: 100%, above: 1.1em, below: 0.6em, breakable: false, {
    context [*#_q.get().first().*]
    if points != none { context if text.lang == "zh" [（#points 分）] else [ _(#points pts)_] }
    [ #body]
    if show-answers {
      block(width: 100%, fill: rgb("#ecfdf5"), stroke: (left: 2pt + rgb("#047857")), inset: 6pt, above: 0.6em, {
        context if text.lang == "zh" [*答案：*#answer] else [*Answer.* #answer]
        if refs.len() > 0 { text(size: 0.8em, fill: luma(100), context if text.lang == "zh" [ \[回看：#refs.join("、")\]] else [ \[review: #refs.join(", ")\]]) }
      })
    } else if space > 0cm { v(space) }
  })
}

// Multiple-choice options: #choices[first][second][third][fourth]
#let choices(..opts) = enum(numbering: "A.", indent: 1em, spacing: 0.5em, ..opts.pos())

#let section(title) = block(above: 1.4em, below: 0.4em, text(size: 1.1em, weight: "bold", title))

#let exam(title: "Mock Exam", course: "", minutes: 60, paper: "us-letter", lang: "en", body) = {
  set page(paper: paper, margin: 2cm, numbering: "1 / 1")
  set text(size: 10.5pt, lang: lang, font: cjk-fonts, fallback: true)
  set par(leading: 0.6em)
  align(center)[
    #text(size: 1.5em, weight: "bold", title) #if show-answers [#text(fill: rgb("#047857"), size: 1.5em)[ · #if lang == "zh" [答案] else [Answer key]]] \
    #course #h(1em) #if lang == "zh" [#minutes 分钟] else [#minutes minutes]
  ]
  line(length: 100%, stroke: 0.5pt)
  body
}
