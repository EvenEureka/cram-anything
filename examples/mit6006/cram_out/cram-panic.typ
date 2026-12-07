// Cram-Anything last-hours sheet: what to memorise, what to glance at, what to give up.
#import "cram.typ": src, warn, term, example, mnemonic, cjk-fonts

#let _zone(color, en, zh, minutes, body) = block(width: 100%, above: 6pt, below: 6pt, stroke: 0.8pt + color, radius: 3pt, clip: true, {
  block(width: 100%, fill: color, inset: (x: 5pt, y: 3pt), above: 0pt, below: 0pt, sticky: true, context text(fill: white, weight: "bold")[
    #if text.lang == "zh" [#zh] else [#en]
    #if minutes != none [#h(1fr) #minutes #if text.lang == "zh" [分钟] else [min]]])
  block(width: 100%, inset: 5pt, above: 0pt, below: 0pt, body)
})

// Zone 1: worth marks and learnable in the time left. Write the facts out in full.
#let must(minutes: none, body) = _zone(rgb("#dc2626"), "MEMORISE NOW", "现在背下来", minutes, body)
// Zone 2: recognise it if it appears. One line each.
#let skim(minutes: none, body) = _zone(rgb("#d97706"), "GLANCE AT", "看一眼", minutes, body)
// Zone 3: too big for the time left. Name it so the student stops worrying about it.
#let skip(body) = _zone(luma(120), "LET GO", "放弃", none, body)

// Zone 4: five-minute self-test. One line per question, answer after the arrow.
#let check(minutes: none, body) = _zone(rgb("#2563eb"), "LAST CHECK", "最后自测", minutes, body)

#let panic(title: "", minutes: 60, paper: "a4", cols: 2, size: 10pt, lang: "en", body) = {
  let size = if "size" in sys.inputs { float(sys.inputs.size) * 1pt } else { size }
  set page(paper: paper, margin: 1cm, columns: cols)
  set columns(gutter: 8pt)
  set text(size: size, lang: lang, font: cjk-fonts, fallback: true)
  set par(leading: 0.5em, spacing: 0.6em)
  set list(indent: 0pt, body-indent: 3pt, spacing: 0.5em, marker: [•])
  set table(inset: 2.5pt, stroke: 0.3pt + luma(140))
  place(top, scope: "parent", float: true, block(width: 100%, below: 4pt, {
    text(size: 1.5em, weight: "bold", title)
    h(1fr)
    box(fill: rgb("#dc2626"), radius: 3pt, inset: (x: 6pt, y: 3pt), text(fill: white, weight: "bold")[
      #if lang == "zh" [还剩 #minutes 分钟] else [#minutes minutes left]])
  }))
  body
}
