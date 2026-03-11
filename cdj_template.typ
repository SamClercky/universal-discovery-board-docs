#import "@preview/cetz:0.4.2"

#let cdj_template(content) = {
  let border_side_small = 0.5
  let border_side_big = 4
  let border_color = rgb("#00A4C9")

  set page(
    paper: "a4",
    margin: (
      x: 4*border_side_small*1cm,
      top: border_side_big*1cm + 1cm,
      bottom: 4*border_side_small*1cm
    ),
    background: align(bottom + left, 
      cetz.canvas({
      import cetz.draw: *

      set-style(
        fill: border_color,
        stroke: none
      )

      // First draw the main sides
      rect((0, 0), (21, border_side_small))
      rect((0, 30 - border_side_big), (21, 30))
      rect((0, 30), (border_side_small, 0))
      rect((21 - border_side_small, 30), (21, 0))

      // Then the small rectangles on top
      let radius = 0.5
      let offset_x = border_side_small
      for i in range(30) {
        polygon(
          (i * radius * 1.5 + offset_x, 30 - border_side_big - radius*0.4),
          3,
          angle: -90deg,
          radius: 0.5
        )
      }
    })),
    header: align(center, image("assets/coderdojo_logo.png", height: 70%)),
    footer: context {
      set align(right)
      set text(11pt)
      circle(fill: rgb("#006175"), radius: 1cm)[
        #set align(center)
        #text(
          fill: white,
          counter(page).display("1")
        )
      ]
    }
  )
  set text(
    font: "aptos",
    size: 16pt,
  )
  set par(
    justify: true,
  )

  show title: set text(fill: border_color)
  show title: set align(center)
  show title: smallcaps.with(all: true)
  
  title()

  set heading(numbering: "1.")
  show heading: set text(fill: border_color)
  show heading: smallcaps.with(all: true)

  // Default table settings
  show table: set align(center)
  show table.cell.where(y: 0): strong
  set table(
    inset: 10pt,
    fill: (x, y) => {
      if y == 0 {
        border_color
      } else {
        white
      }
    },
    align: horizon,
  )

  content
}

