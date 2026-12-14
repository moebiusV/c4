// Print cover — The C4 Programming Language
// 6x9 in trade paperback, single integrated spread (KDP / Lulu compatible).
// Typographic cover in the manner of a classic programming-language text:
// white page, double blue rules, a very large blue letterform, light
// capitals above and below, the author in blue.  No picture.
// buildabook cover rewrites the spine width below.
// Compile: typst compile cover.typ the-c4-programming-language-cover.pdf

#let tw = 6.00in   // trim width (one panel)
#let th = 9.00in   // trim height
#let sw = 0.23in   // spine width (90 pp, 50# cream)
#let bd = 0.125in  // bleed

#set page(width: tw*2 + sw + bd*2, height: th + bd*2, margin: 0pt)
#set text(font: ("Nimbus Sans", "Liberation Sans", "DejaVu Sans"), lang: "en")

// Panel edges (left-to-right on the OUTSIDE spread):
//   Back cover: [bd, bd+tw]              (LEFT panel)
//   Spine:      [bd+tw, bd+tw+sw]
//   Front cover:[bd+tw+sw, bd+tw*2+sw]   (RIGHT panel)

#let bc-l = bd
#let fc-l = bd + tw + sw
#let sc   = bd + tw + sw/2
#let sm   = 0.55in                     // safety margin from trim edges

#let blue  = rgb("#648EF3")
#let ink   = rgb("#111111")
#let serif = ("GFS Didot", "Liberation Serif")   // high-contrast serif with prominent serifs

#rect(width: 100%, height: 100%, fill: white)

// ═══════════════════════════════════════════════════════════════════════════
//  FRONT COVER  (right panel)
// ═══════════════════════════════════════════════════════════════════════════

#let rw = 4.1in                                  // width of the rules
#let rx = fc-l + (tw - rw)/2
#let at(dy, body) = place(top + left, dx: fc-l, dy: bd + dy,
  block(width: tw, align(center, body)))
#let rule1(dy) = place(top + left, dx: rx, dy: bd + dy, line(length: rw, stroke: 0.8pt + ink))
// Double rule: a black and a blue line with a tiny gap between them
#let rule2(dy, top-black: true) = {
  let first  = if top-black { ink } else { blue }
  let second = if top-black { blue } else { ink }
  place(top + left, dx: rx, dy: bd + dy, line(length: rw, stroke: 0.9pt + first))
  place(top + left, dx: rx, dy: bd + dy + 0.045in, line(length: rw, stroke: 0.9pt + second))
}

#rule2(1.05in)                       // black, blue

// Title, upper part
#at(1.225in, text(font: serif, fill: ink, size: 44pt, tracking: 0.03em)[THE])
#rule1(1.79in)

// The large letterform
#at(2.5in, text(fill: blue, size: 205pt, weight: "bold", tracking: -0.03em)[C4])

#rule1(5.255in)

#at(5.395in, text(font: serif, fill: ink, size: 36pt, tracking: 0.02em)[PROGRAMMING \ LANGUAGE])

#rule2(6.55in, top-black: false)       // blue, black

// Author
#at(7.1in, text(font: serif, fill: blue, size: 19pt, tracking: 0.08em)[DAVID WALTHER])

// ═══════════════════════════════════════════════════════════════════════════
//  SPINE
// ═══════════════════════════════════════════════════════════════════════════

#let spine-text(body, size: 12pt, fill: blue, dy: 4.5in, weight: "bold", tracking: 0.04em) = {
  let box-w = th - 1.2in
  place(top + left, dx: sc - box-w/2, dy: dy,
    rotate(-90deg,
      block(width: box-w,
        align(center + horizon,
          text(fill: fill, size: size, weight: weight,
               tracking: tracking, hyphenate: false)[#body]
        )
      )
    )
  )
}

#spine-text("The C4 Programming Language", size: 12pt, dy: 3.3in)
#spine-text("DAVID WALTHER", size: 8.5pt, dy: 7.35in, tracking: 0.18em, weight: "regular")

// ═══════════════════════════════════════════════════════════════════════════
//  BACK COVER  (left panel)
// ═══════════════════════════════════════════════════════════════════════════

#place(top + left, dx: bc-l + sm, dy: bd + 0.75in,
  block(width: tw - sm*2)[
    #set text(fill: ink, size: 10.5pt)
    #set par(first-line-indent: 0em, leading: 0.65em, justify: false)

    #text(fill: blue, weight: "bold", size: 13.5pt)[The simplicity and power of the original C, with fifty years of lessons in safety and ergonomics built in.]

    #v(0.9em)
    C gave programmers a language close enough to the machine to be fast, and small enough to hold in the head. C4 keeps that bargain. It is a systems language evolved directly from C, and it restores what undefined behavior and heavy abstraction took away: code that does what it says, at the speed the hardware allows.

    #v(0.6em)
    It also takes in what half a century of programming has taught about writing code that does not fail. Types say exactly how their bits are represented. Refinements are checked once and then trusted. Nothing allocates behind your back, dead code is guaranteed to disappear, and a library's interface travels inside its binary.

    #v(0.6em)
    This book is the complete design: the twelve warts of C, seven founding principles, and every mechanism C4 adds, from the operator precedence ladder to cooperative inline assembly.

    #v(0.6em)
    #text(fill: blue, style: "italic")[Explosively powerful. A systems language evolved from C.]
  ]
)

// The safe: line art on white, lower left, beside the barcode zone
#place(top + left, dx: bc-l + sm, dy: bd + 5.25in,
  image("cover-safe.png", width: 2.85in))

// ISBN / barcode zone
#let isbn-x = bc-l + tw - sm - 1.8in
#let isbn-y = bd + th - sm - 0.95in
#place(top + left, dx: isbn-x, dy: isbn-y,
  rect(width: 1.8in, height: 0.9in, stroke: 0.5pt + luma(160)))
#place(top + left, dx: isbn-x, dy: isbn-y,
  block(width: 1.8in, height: 0.9in,
    align(center + horizon,
      text(fill: luma(140), size: 8pt)[
        ISBN 978-0-000000-00-0 \
        9 0 0 0 0
      ]
    )
  )
)
