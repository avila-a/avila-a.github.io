// Academic CV, rendered from data/cv.yml and data/research.yml (shared with the website).
// Build (from the repo root):
//   typst compile --root . cv/typst/cv.typ cv/CV_Academic.pdf

#import "template.typ": *

#let cv = yaml("/data/cv.yml")
// policy pieces are on the website only
#let papers = yaml("/data/research.yml").filter(p => p.section != "policy")
#let paper-by-id = papers.filter(p => "id" in p).map(p => (p.id, p)).to-dict()

#show: cv-doc.with(cv.profile)

#section[Education]
#for e in cv.education {
  entry(e.degree, e.dates, e.institution, e.location, items: e.at("items", default: ()))
}

#section[Experience]
#for e in cv.experience {
  entry(e.title, e.dates, e.org, e.location, summary: e.at("summary", default: none), items: e.at(
    "items",
    default: (),
  ))
}

#section[Publications]
#for p in papers.filter(p => p.section == "published") { paper(p) }

#section[Reports]
#for p in papers.filter(p => p.section == "report") { paper(p) }

#section[Work in progress]
#for p in papers.filter(p => p.section in ("working", "wip")) { paper(p) }

#section[Presentations at conferences]
#{
  // group talks by paper, keeping the order of first appearance
  let order = ()
  for t in cv.presentations { if t.paper not in order { order.push(t.paper) } }
  for id in order {
    presentation-group(paper-by-id.at(id), cv.presentations.filter(t => t.paper == id))
  }
}

#section[Professional Service]
#for s in cv.service {
  line-item(s.title, text-part: s.at("text", default: none), org: s.at("org", default: none), date: s.at(
    "date",
    default: none,
  ))
}

#section[Courses & Certifications]
#for c in cv.courses { line-item(c.title, org: c.org, date: c.date, note: c.at("note", default: none)) }

#section[Grants & Scholarships]
#for g in cv.grants { line-item(g.title, org: g.org, date: g.date) }

#section[Skills]
#for s in cv.skills { skill-line(s.label, s.value) }
