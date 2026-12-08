// Layout functions for the academic CV. Content lives in _data/cv.yml.

// ---- Measurements --------------------------------------------------------
#let body-size = 11pt
#let small-size = 10pt
#let entry-indent = 0.15in // entries sit slightly inside the section rule
#let right-gap = 0.075in // right-aligned column stops short of the rule
#let sub-indent = 2em // "| ..." lines under a paper title
#let entry-gap = 1em // space between entries

// ---- Markdown subset -------------------------------------------------------
// Data fields may use **bold**, *italic*, [text](url) and ~subscript~.
#let md-pattern = regex("\[([^\]]+)\]\(([^)\s]+)\)|\*\*(.+?)\*\*|\*([^*]+)\*|~([^~]+)~")

#let md(s) = {
  if s == none { return [] }
  let s = str(s)
  let out = []
  let pos = 0
  for m in s.matches(md-pattern) {
    if m.start > pos { out += s.slice(pos, m.start) }
    let (link-text, url, bold, ital, sub-text) = m.captures
    out += if link-text != none {
      link(url, underline(md(link-text)))
    } else if bold != none {
      strong(md(bold))
    } else if ital != none {
      emph(md(ital))
    } else {
      sub(sub-text)
    }
    pos = m.end
  }
  if pos < s.len() { out += s.slice(pos) }
  out
}

// Is the field empty? (YAML null or blank string)
#let blank(x) = x == none or str(x).trim() == ""

// "A", "A and B", "A, B, and C"; with et-al: "A, B and others"
#let join-names(names, et-al: false) = {
  if et-al { names.join(", ") + " and others" } else if names.len() <= 2 { names.join(" and ") } else {
    names.slice(0, -1).join(", ") + ", and " + names.last()
  }
}

// ---- Page and document -----------------------------------------------------
#let cv-doc(profile, body) = {
  set document(
    title: profile.name + " – Curriculum Vitae",
    author: profile.name,
    keywords: ("CV", "curriculum vitae", "economics"),
  )
  set page(
    paper: "us-letter",
    margin: (x: 0.5in, top: 0.6in, bottom: 0.6in),
  )
  set text(font: "New Computer Modern", size: body-size, lang: "en", region: "GB")
  set par(justify: false, leading: 0.5em, spacing: 0.6em)
  set list(indent: 0.19in, body-indent: 0.6em, spacing: 0.55em, marker: [•])

  // Header: centred name and contact line
  align(center)[
    #text(size: 24.88pt, weight: "bold", profile.name)
    #v(0.55em, weak: true)
    #{
      // written as name[at]domain and not linked, so scrapers don't pick it up
      let parts = (profile.email.replace("@", "[at]"),)
      parts.push(link(profile.website.url, profile.website.label))
      for l in profile.at("links", default: ()) { parts.push(link(l.url, l.label)) }
      parts.join([ | ])
    }
  ]
  v(0.4em)
  body
}

// Section title: small caps with a full-width rule underneath
#let section(title) = {
  v(1.5em, weak: true)
  block(sticky: true, below: 0.75em)[
    #text(size: 12pt, smallcaps(title))
    #v(-0.4em)
    #line(length: 100%, stroke: 0.4pt)
  ]
}

// A row with content on the left and on the right
#let lr-row(l, r) = grid(
  columns: (1fr, auto),
  column-gutter: 1em,
  l, align(right, r),
)

#let indented(body) = pad(left: entry-indent, right: right-gap, body)

// ---- Entry types -------------------------------------------------------------

// Two-line heading: bold title | dates, italic place | italic location,
// then an optional summary paragraph and bullet items.
#let entry(title, dates, place, location, summary: none, items: ()) = {
  // kept on one page: entries are short, and a split heading reads badly
  block(breakable: false, above: entry-gap, below: 0pt, {
    indented({
      lr-row(strong(md(title)), md(dates))
      v(0.45em, weak: true)
      text(size: small-size, lr-row(emph(md(place)), emph(md(location))))
    })
    if not blank(summary) {
      block(above: 0.75em, below: 0pt, pad(left: entry-indent, text(size: small-size, md(summary))))
    }
    let items = items.filter(i => not blank(i))
    if items.len() > 0 {
      block(above: 0.6em, below: 0pt, pad(left: entry-indent, text(
        size: small-size,
        list(..items.map(md)),
      )))
    }
  })
}

// ---- Research items (data/research.yml, the website's format) -------------

#let field(p, key) = p.at(key, default: none)
#let cv-title(p) = if blank(field(p, "cv_title")) { p.title } else { p.cv_title }

// A paper: bold quoted title, then "| ..." lines. Published papers and reports link the
// title to `url` and show "Venue, issue" after it.
#let paper(p) = {
  let published = p.section in ("published", "report")
  let title-text = strong["#cv-title(p)"]
  if published and not blank(field(p, "url")) { title-text = link(p.url, title-text) }
  let head = title-text
  if published and not blank(field(p, "venue")) {
    head += [ ] + p.venue + if not blank(field(p, "issue")) { ", " + str(p.issue) }
  }

  let lines = ()
  let others = if field(p, "coauthors") != none { p.coauthors } else if field(p, "authors") != none {
    p.authors.filter(a => not a.at("me", default: false))
  } else { () }
  if others.len() > 0 {
    lines.push(emph[With #join-names(others.map(a => a.name), et-al: field(p, "et_al") == true)])
  }
  if field(p, "cv_lines") != none {
    lines += p.cv_lines.map(md)
  } else {
    if not published and not blank(field(p, "venue")) {
      lines.push(emph(p.venue + if not blank(field(p, "issue")) { " " + str(p.issue) }))
    }
    if not blank(field(p, "note")) { lines.push(emph(md(p.note))) }
  }

  block(breakable: false, above: entry-gap, below: 0pt, indented(text(size: small-size, {
    // second and later lines of a long title get a small hanging indent
    par(hanging-indent: 1em, head)
    for l in lines {
      v(0.35em, weak: true)
      pad(left: sub-indent, [| #l])
    }
  })))
}

// Talks on one paper: bold title, then one "| venue    date" row per talk.
#let presentation-group(p, talks) = {
  block(breakable: false, above: entry-gap, below: 0pt, indented({
    text(size: small-size, strong["#cv-title(p)"])
    for (i, t) in talks.enumerate() {
      v(0.55em, weak: true)
      lr-row(
        grid(
          columns: (0.85in, 1fr),
          text(size: small-size, if i == 0 { h(1em) + $arrow.r.hook$ }),
          text(size: small-size)[| #emph(md(t.venue))],
        ),
        md(t.date),
      )
    }
  }))
}

// One-line item: **title** text | *org*    date, with an optional italic note below.
#let line-item(title, text-part: none, org: none, date: none, note: none) = {
  block(breakable: false, above: entry-gap, below: 0pt, indented({
    let left = strong(md(title))
    if not blank(text-part) { left += [ ] + md(text-part) }
    if not blank(org) { left += [ | ] + emph(md(org)) }
    lr-row(text(size: small-size, left), if not blank(date) { md(date) })
    if not blank(note) {
      v(0.35em, weak: true)
      pad(left: 1em, text(size: small-size, emph(md(note))))
    }
  }))
}

// Skills: bold label, colon, value.
#let skill-line(label, value) = {
  block(above: 0.85em, below: 0pt, indented(text(size: small-size)[#strong(md(label)): #md(value)]))
}
