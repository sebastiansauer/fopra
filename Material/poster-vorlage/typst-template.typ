// Aussehen des Posters. Hier müssen Sie nichts ändern.
// Farben und Schriftgrößen stehen gesammelt am Anfang.

#let blau = rgb("#0072B2")
#let dunkel = rgb("#1A1A1A")
#let grau = rgb("#595959")

#let gross = 80pt        // Kernaussage
#let mittel = 44pt       // Titel und Überschriften
#let klein = 24pt        // Quellen, Fußzeile

#let poster(
  title: none, autoren: none, einrichtung: none, kernaussage: none,
  hinweis: none, qr: none, qr-text: none, quellen: none,
  schriften: ("Arial", "Liberation Sans"), fontsize: 30pt, lang: "de", doc,
) = {
  set document(title: title)
  set page(numbering: none)
  set text(font: schriften, size: fontsize, fill: dunkel, lang: lang)
  set par(justify: false, leading: 0.6em, spacing: 0.95em)
  set list(indent: 0pt, body-indent: 0.5em, spacing: 0.7em)
  set table(stroke: none, inset: 8pt)
  set rect(inset: 0pt)
  show grid: set block(above: 1.1em)

  show heading: it => block(above: 1.3em, below: 0.65em,
    text(size: mittel, weight: "bold", fill: blau, it.body))
  show figure.caption: it => align(left, text(size: 26pt, it.body))

  // Kopf: Titel, Team, Kernaussage
  block(width: 100%, fill: blau, inset: (x: 1.6cm, y: 1.5cm), radius: 6pt, {
    set text(fill: white)
    if title != none { text(size: mittel, title) }
    if kernaussage != none {
      {
        set text(size: gross, weight: "bold")
        set par(leading: 0.45em)
        kernaussage
      }
    }
    text(size: 28pt, [#autoren #if einrichtung != none [ | #einrichtung]])
  })
  if hinweis != none {
    block(width: 100%, stroke: 3pt + dunkel, inset: 0.6cm, radius: 6pt,
      align(center, text(size: 32pt, weight: "bold", hinweis)))
  }

  doc

  // Fuß: Quellen und QR-Code, immer am unteren Rand
  v(1fr)
  line(length: 100%, stroke: 2pt + blau)
  grid(columns: (1fr, auto), column-gutter: 2cm, align: (left + top, center + top),
    text(size: klein, fill: grau, quellen),
    if qr != none { block(width: 8.5cm, {
      image(qr, width: 7cm)
      text(size: klein, fill: grau, qr-text)
    }) })
}
