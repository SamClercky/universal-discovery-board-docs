// CoderDojo slides theme.
//
// Adapted from ../cdj_template.typ (A4 document template) to 16:9 slides.
// API mirrors the minimal-presentation package that slides.typ used:
//
//   #import "theme.typ": *
//   #show: project.with(
//     title: "UDB Bootcamp",
//     sub-title: "...",
//     author: "...",
//     date: "05/12/2026",
//     index-title: "Contents",  // set to none to skip the contents slide
//     logo: image("../assets/coderdojo_logo.png"),
//     lang: "nl",
//   )
#import "@preview/cetz:0.5.2"

#let cdj-blue = rgb("#00A4C9")
#let cdj-dark-blue = rgb("#006175")

// Two-column helper, API-compatible with minimal-presentation's
// `columns-content[left][right]` (also accepts more columns).
#let columns-content(..columns, gutter: 6%) = {
  grid(
    columns: (1fr,) * columns.pos().len(),
    column-gutter: gutter,
    ..columns.pos()
  )
}

#let project(
  title: "Title",
  sub-title: none,
  author: none,
  date: none,
  index-title: none,
  // Picture shown full-bleed with a blue overlay on section title slides.
  section-image: "assets/overzicht-render.png",
  main-color: cdj-blue,
  footer-color: cdj-dark-blue,
  lang: "en",
  text-size: 18pt,
  // Maximum height for images that would otherwise overflow their slide
  // (causing content to jump to the next slide). Tune or override per deck.
  max-figure-height: 5cm,
  body,
) = {
  // Slide geometry (16:9, 10in x 5.625in), all in cm.
  let slide-width = 25.4
  let slide-height = 14.29
  let border-side-small = 0.3
  let border-side-big = 0.75
  let triangle-radius = 0.3
  let x-margin = 1.2cm
  let top-margin = border-side-big * 1cm + 1cm
  let bottom-margin = 1.0cm
  let content-height = slide-height * 1cm - top-margin - bottom-margin

  // Tracks whether the current page should show the page number; title
  // (cover + section) pages hide it.
  let show-page-number = state("cdj-show-page-number", true)

  // The CDJ border + a row of triangles hanging from the top band.
  // Parameterized so the title page can use a darker, larger variant.
  let border-canvas(tri-radius, color, side-small, side-big) = cetz.canvas({
    import cetz.draw: *

    set-style(fill: color, stroke: none)

    // The border: thin sides + thick top band (like the A4 template).
    rect((0, 0), (slide-width, side-small))
    rect((0, slide-height - side-big), (slide-width, slide-height))
    rect((0, slide-height), (side-small, 0))
    rect((slide-width - side-small, slide-height), (slide-width, 0))

    // The row of small triangles hanging from the top band.
    let offset-x = side-small
    let count = calc.floor(
      (slide-width - 2 * offset-x) / (tri-radius * 1.5)
    )
    for i in range(count) {
      polygon(
        (
          i * tri-radius * 1.5 + offset-x,
          slide-height - side-big - 0.5 * tri-radius,
        ),
        3,
        angle: -90deg,
        radius: tri-radius,
      )
    }
  })

  let background = place(top + left,
    border-canvas(triangle-radius, main-color, border-side-small, border-side-big))

  set page(
    width: slide-width * 1cm,
    height: slide-height * 1cm,
    margin: (
      x: x-margin,
      top: top-margin,
      bottom: bottom-margin,
    ),
    background: background,
    footer: context {
      if show-page-number.get() {
        align(
          right,
          pad(
            bottom: 0.2cm,
            right: 0.35cm,
            circle(radius: 0.55cm, fill: footer-color)[
              #set align(center)
              #text(fill: white, size: 0.55em, context counter(page).display("1"))
            ],
          ),
        )
      }
    },
  )

  set text(font: "aptos", size: text-size, lang: lang)
  set par(justify: false, leading: 0.7em, spacing: 0.95em)
  set figure(gap: 10pt)

  // Center body content vertically on each slide; titles pin themselves to
  // the top in their show rules.
  set align(horizon)

  // Slide title text style, shared by the heading rule and the figure-fill
  // measurement below.
  let slide-title-text(body) = text(size: 1.4em, fill: main-color, weight: "bold", smallcaps(body))

  // Image sizing rules:
  // - A figure directly on a slide (single-image slide) fills the available
  //   slide height, so the image is as large as possible for projection.
  // - An image inside an auto-sized container (e.g. a grid cell from
  //   columns-content) has an unbounded region there, so it is capped at
  //   `max-figure-height` instead.
  // The figure element itself is left intact so caption numbering stays
  // correct.
  show figure.where(kind: image): it => {
    show image: img => layout(bounds => context {
      let cap-h = 0pt
      if it.caption != none {
        cap-h = measure(block(width: bounds.width, it.caption)).height + figure.gap
      }
      let nat = measure(img, width: bounds.width)
      let disp-h = calc.min(nat.width, bounds.width) / nat.width * nat.height
      if bounds.height == float.inf {
        if disp-h <= max-figure-height {
          img
        } else {
          image(img.source, width: 100%, height: max-figure-height, fit: "contain")
        }
      } else {
        // Top-level figure: fill the space between the slide title and the
        // bottom margin. (bounds.height is the full region, not the space
        // remaining under the title, so subtract the title overhead.)
        let title-h = measure(block(width: bounds.width, {
          slide-title-text([Xg])
        })).height
        let avail = calc.max(
          content-height - title-h - 0.95 * text-size - cap-h - 8pt,
          20pt,
        )
        if calc.abs(disp-h - avail) < 1pt {
          img
        } else {
          image(img.source, width: 100%, height: avail, fit: "contain")
        }
      }
    })
    it
  }
  show link: set text(fill: main-color)

  set list(
    tight: true,
    indent: 0.3cm,
    body-indent: 0.6cm,
    marker: (text(fill: main-color, "▶"), text(fill: main-color, "–")),
  )
  set enum(numbering: (..nums) =>
    text(fill: main-color, numbering("1.", ..nums))
  )

  set heading(numbering: none)

  // Section slides (= Heading): full-bleed UDB picture with a blue overlay
  // and the next section's title in white, centered on the slide.
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    show-page-number.update(false)
    place(
      top + left,
      dx: -x-margin,
      dy: -top-margin,
      block(width: slide-width * 1cm, height: slide-height * 1cm,
        image(section-image, fit: "cover", width: 100%, height: 100%)),
    )
    place(
      top + left,
      dx: -x-margin,
      dy: -top-margin,
      rect(width: slide-width * 1cm, height: slide-height * 1cm,
        fill: main-color.transparentize(20%)),
    )
    place(
      top + left,
      dx: -x-margin,
      dy: -top-margin,
      block(width: slide-width * 1cm, height: slide-height * 1cm,
        align(center + horizon,
          text(size: 2.2em, fill: white, weight: "bold", smallcaps(upper(it.body))))),
    )
  }

  // Slide titles (== Heading): pinned to the top-left of a fresh slide.
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    show-page-number.update(true)
    align(top + left,
      block(above: 0em, below: 0.6em, width: 100%, {
        slide-title-text(it.body)
      }))
  }

  show heading.where(level: 3): set text(fill: main-color)

  // --- Title slide ---------------------------------------------------------
  // --- Title slide: full-bleed picture + overlay + prominent border --------
  // (Drawn with `place`s like the section slides, so they cover the global
  // page background instead of stacking with it.)
  let cover-dy = -(top-margin + 0.5cm)
  show-page-number.update(false)
  page(margin: (top: top-margin + 0.5cm, bottom: 1.4cm, x: x-margin))[ 
    #place(top + left, dx: -x-margin, dy: cover-dy,
      block(width: slide-width * 1cm, height: slide-height * 1cm,
        image(section-image, fit: "cover", width: 100%, height: 100%)))
    #place(top + left, dx: -x-margin, dy: cover-dy,
      rect(width: slide-width * 1cm, height: slide-height * 1cm,
        fill: main-color.transparentize(20%)))
    #place(top + left, dx: -x-margin, dy: cover-dy,
      border-canvas(
        triangle-radius * 1.5,
        main-color.darken(20%),
        border-side-big * 1.5,
        border-side-big * 1.5,
      ))
    #block(height: 100%, width: 100%)[
      #set align(center)
      #set text(fill: white)
      #v(1fr)
      #text(size: 2.4em, weight: "bold", smallcaps(upper(title)))
      #if sub-title != none [
        #v(0.5cm)
        #text(size: 1.1em, weight: "regular", sub-title)
      ]
      #v(1fr)
      #if author != none [#text(author)]
      #if date != none [
        #v(0.2cm)
        #text(date)
      ]
      #v(0.3cm)
    ]
  ]

  // --- Contents slide (opt-in via index-title) ------------------------------
  if index-title != none {
    align(horizon)[
      #align(center, text(size: 1.8em, fill: main-color, weight: "bold", smallcaps(upper(index-title))))
      #v(0.6cm)
      #block(width: 70%, align(left, context {
        let elems = query(selector(heading.where(level: 1)).after(here()))
        enum(
          tight: false,
          spacing: 0.8em,
          ..elems.map(elem => {
            link(
              (page: elem.location().page(), x: 0pt, y: 0pt),
              smallcaps(elem.body),
            )
          })
        )
      }))
    ]
  }

  // Default table settings
  // Note: `table` has no width/height params; full-slide sizing is done with
  // fractional columns/rows (fr) in the table itself.
  show table: set align(center)
  show table.cell.where(y: 0): strong
  set table(
    inset: 10pt,
    fill: (x, y) => {
      if y == 0 {
        cdj-blue
      } else {
        white
      }
    },
    align: horizon,
  )

  body
}
