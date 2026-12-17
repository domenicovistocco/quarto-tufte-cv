// tufte-cv: one column of text and a wide margin for dates, notes and DOIs,
// after the handouts of Edward R. Tufte.
#let short = "$cv-version$" == "short"

#let serif = ("ETBembo", "Libertinus Serif")
#let sans = ("Fira Sans",)
#let gray = luma(95)

// A4: left + text + gap + margin column + right = 21 cm
#let g = if short { (left: 2cm, text: 11.9cm, gap: 0.7cm, note: 4.6cm) } else { (left: 2cm, text: 12.4cm, gap: 0.7cm, note: 4.1cm) }
#let wide = g.text + g.gap + g.note

// Two columns: text and margin always stay aligned
#let row(body, note) = block(
  width: wide, breakable: false, below: 0.8em, above: 0.8em,
  grid(columns: (g.text, g.note), column-gutter: g.gap,
    body,
    { set text(font: sans, size: 7.8pt, fill: gray, number-type: "lining")
      set par(leading: 0.5em)
      v(0.22em)
      note }))

#let present(..x) = x.pos().filter(y => y != none)

// One reference, shared by all publication lists
#let cv-reference(p, with-year: false, bold-volume: false) = {
  p.authors
  if with-year [ (#p.year)]
  [. ]
  if p.type in ("book", "collection") { emph(p.title) } else { p.title }
  if p.type == "article" {
    if not p.title-closed [.]; [ ]; emph(p.venue)
    if p.status != none [, #p.status]
    if p.volume != none { [ ]; if bold-volume { strong(p.volume) } else { p.volume } }
    if p.number != none [ (#p.number)]
    if p.pages != none [, #box(p.pages)]
  } else {
    // books, chapters, proceedings, ...: only what is there
    let venue = if p.venue == none { none } else if p.type == "misc" { emph(p.venue) } else [In #emph(p.venue)]
    let vol = if p.volume != none [vol.~#p.volume]
    let pp = if p.pages != none [pp.~#box(p.pages)]
    let tail = present(venue, vol, p.publisher, pp)
    if tail.len() > 0 { if not p.title-closed [.]; [ ]; tail.join([, ]) }
  }
  // a publisher such as "Ltd." already has its full stop
  if not (p.pages == none and p.closed) [.]
  if p.note != none [ #p.note.]
}

// compact: what, with and where run on in a single paragraph
#let cv-entries(entries, compact: false) = {
  for v in entries {
    row({
      v.what
      let s = present(v.with, v.where)
      if s.len() > 0 {
        if compact { if not v.what-closed [.]; [ ] } else { linebreak() }
        text(fill: gray, style: "italic", s.join([, ]))
      }
    }, {
      if v.when != none { text(size: 9pt, fill: luma(40), v.when) }
      if v.note != none { if v.when != none { linebreak() }; v.note }
    })
  }
}

#let cv-publications(list) = {
  let last = none
  for p in list {
    row(cv-reference(p), {
      // the year appears once per group
      box(width: 3.3em, if p.year != last { text(size: 9pt, fill: luma(40), str(p.year)) })
      if p.doi != none { box(link("https://doi.org/" + p.doi, text(size: if short { 6.6pt } else { 6.1pt }, p.doi))) }
    })
    last = p.year
  }
}

// ------------------------------------------------------------ small graphics
// Timeline: a thin line with a tick at each end, an arrow if the span is still
// open. The axis is the same in the whole CV, so sections can be compared.
// Rows are assigned automatically.
#let cv-timeline-from = $if(cv-timeline-from)$$cv-timeline-from$$else$2000$endif$
#let cv-timeline-to = $if(cv-timeline-to)$$cv-timeline-to$$else$0$endif$
#let month-names = (
  en: ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  it: ("gen", "feb", "mar", "apr", "mag", "giu", "lug", "ago", "set", "ott", "nov", "dic"),
  fr: ("jan", "fév", "mar", "avr", "mai", "jui", "jul", "aoû", "sep", "oct", "nov", "déc"),
  de: ("Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"),
  es: ("ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"),
)

// adjacent: consecutive spans may touch on the same row
// (good for a career, where one position follows the other)
#let cv-timeline(entries, adjacent: false) = context {
  let last = calc.max(datetime.today().year() + 1, cv-timeline-to)
  let months = month-names.at(text.lang, default: month-names.en)
  // a span that ends beyond the axis stays open (arrow);
  // one that starts beyond the axis is not drawn yet
  let entries = entries.map(v => v + (spans: v.spans.filter(t => t.at(0).at(0) < last)
    .map(t => if t.at(1) != none and t.at(1).at(0) > last { (t.at(0), none) } else { t })))
    .filter(v => v.spans.len() > 0)
  let thin = 0.5pt + luma(40)
  let tick = 0.11cm
  let step = if short { 0.9cm } else { 0.97cm }
  let x(a) = (a - cv-timeline-from) / (last - cv-timeline-from) * wide
  let pos(d) = if d == none { wide } else { calc.max(0pt, x(d.at(0) + if d.at(1) != none { (d.at(1) - 1) / 12 } else { 0 })) }
  let name(v) = text(size: 9.5pt, v.label)
  let tiny(t) = text(font: sans, size: 6.6pt, fill: gray, smallcaps(t))

  // space taken by each entry and first free row, from the bottom
  let rows = ()
  let placed = ()
  for v in entries.sorted(key: v => calc.min(..v.spans.map(t => pos(t.at(0)) / 1pt))) {
    let from = calc.min(..v.spans.map(t => pos(t.at(0))))
    let to = calc.max(..v.spans.map(t => pos(t.at(1))))
    let w = measure(name(v)).width
    let lx = calc.max(0pt, calc.min(wide - w, (from + to) / 2 - w / 2))
    let ws = if v.sublabel != none { measure(tiny(v.sublabel)).width } else { 0pt }
    let m = calc.max(w, ws)
    let ls = calc.max(0pt, calc.min(wide - m, (from + to) / 2 - m / 2))
    let space = if adjacent { 0pt } else { 0.3cm }
    let r = rows.position(f => f.line + space <= from + 0.01pt and calc.max(f.line, f.text) + 0.2cm <= ls
      and f.text + 0.1cm <= from)
    let f = (line: to, text: ls + m)
    if r == none { r = rows.len(); rows.push(f) } else { rows.at(r) = f }
    placed.push((v: v, r: r, from: from, to: to, lx: lx))
  }
  let height = rows.len() * step
  let axis = height + 0.25cm

  block(width: wide, height: axis + 0.6cm, above: 1em, below: 1.3em, breakable: false, {
    for m in placed {
      let y = height - m.r * step - 0.42cm
      place(dx: m.lx, dy: y - 0.46cm, name(m.v))
      for t in m.v.spans {
        let (a, b) = (pos(t.at(0)), pos(t.at(1)))
        place(dx: a, dy: y, line(length: b - a, stroke: thin))
        place(dx: a, dy: y - tick, line(angle: 90deg, length: 2 * tick, stroke: thin))
        if t.at(1) == none {
          for s in (-1, 1) { place(dx: b, dy: y, line(end: (-0.11cm, s * 0.07cm), stroke: thin)) }
        } else {
          place(dx: b, dy: y - tick, line(angle: 90deg, length: 2 * tick, stroke: thin))
        }
        for (d, p) in ((t.at(0), a), (t.at(1), b)) {
          if d != none and d.at(1) != none {
            place(dx: p - 0.5cm, dy: y + 0.17cm, box(width: 1cm, align(center, tiny(months.at(d.at(1) - 1)))))
          }
        }
      }
      // dots between interrupted spans
      let o = m.v.spans.sorted(key: t => t.at(0).at(0))
      for i in range(1, o.len()) {
        let (a, b) = (pos(o.at(i - 1).at(1)), pos(o.at(i).at(0)))
        place(dx: a, dy: y, line(length: b - a, stroke: (paint: luma(120), thickness: 0.5pt, dash: "dotted")))
      }
      if m.v.sublabel != none {
        let w = measure(tiny(m.v.sublabel)).width
        let c = calc.max(0pt, calc.min(wide - w, (m.from + m.to) / 2 - w / 2))
        place(dx: c, dy: y + 0.17cm, tiny(m.v.sublabel))
      }
    }
    place(dy: axis, line(length: wide, stroke: thin))
    for a in range(cv-timeline-from, last + 1, step: 2) {
      place(dx: x(a), dy: axis - tick, line(angle: 90deg, length: 2 * tick, stroke: thin))
      let first = a == cv-timeline-from
      place(dx: x(a) - if first { 0cm } else { 0.5cm }, dy: axis + 0.22cm,
        box(width: 1cm, align(if first { left } else { center }, text(size: 8.5pt, str(a)))))
    }
  })
}

// Bars in the margin, next to the paragraph that follows
#let cv-by-year(data, caption) = {
  let m = calc.max(..data.map(d => d.at(1)))
  let w = g.note / data.len()
  let h = 1cm
  let bars = block(width: g.note, height: h + 0.45cm, above: 0.9em, below: 0.5em, {
    for (i, d) in data.enumerate() {
      let b = d.at(1) / m * h
      if d.at(1) > 0 { place(dx: i * w, dy: h - b, rect(width: w * 0.62, height: b, fill: luma(90), stroke: none)) }
    }
    place(dy: h, line(length: g.note, stroke: 0.3pt + luma(150)))
    set text(size: 7pt)
    place(dy: h + 0.12cm, str(data.first().at(0)))
    place(top + right, dy: h + 0.12cm, str(data.last().at(0)))
    let im = data.position(d => d.at(1) == m)
    place(dx: im * w + w * 0.31 - 0.5cm, dy: -0.28cm, box(width: 1cm, align(center, str(m))))
  })
  place(dx: g.text + g.gap, block(width: g.note, {
    set text(font: sans, size: 7.8pt, fill: gray, number-type: "lining")
    set par(leading: 0.5em, justify: false)
    bars
    caption
  }))
}

// ---------------------------------------------------------------- document
#let cv(name: none, role: none, contacts: (), date: none, lang: "en", doc) = {
  set document(title: "Curriculum Vitae", author: "$cv-name$")
  let header = context if counter(page).get().first() > 1 {
    set text(font: sans, size: 8pt, fill: gray, number-type: "lining")
    block(width: wide, { [Curriculum Vitae · #name]; h(1fr); counter(page).display() })
  }
  set page(paper: "a4", header: header, footer: none,
    margin: (left: g.left, right: 21cm - g.left - g.text, top: 2.2cm, bottom: 1.7cm))
  set text(font: serif, size: if short { 10.5pt } else { 10pt }, lang: lang.split("-").first(), fill: luma(25), number-type: "old-style")
  set par(leading: 0.58em, spacing: 0.9em, justify: false)
  set list(indent: 0em, body-indent: 0.6em, marker: [–])
  show heading.where(level: 1): it => block(above: 1.6em, below: 0.8em, sticky: true,
    text(size: 1.4em, weight: 400, style: "italic", it.body))
  show heading.where(level: 2): it => block(above: 1.5em, below: 0.8em, sticky: true,
    text(font: sans, size: 0.78em, weight: 400, tracking: 0.08em, fill: luma(60), upper(it.body)))

  block(width: wide, below: 1.8em, grid(columns: (g.text, g.note), column-gutter: g.gap,
    { text(size: 2.1em, style: "italic", name)
      v(0.1em)
      text(fill: gray, role)
      if date != none { v(0.2em); text(fill: gray, date) } },
    { set text(font: sans, size: 7.8pt, fill: gray, number-type: "lining")
      set par(leading: 0.55em)
      v(0.4em)
      contacts.join(linebreak()) }))
  doc
}
