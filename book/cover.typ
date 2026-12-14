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

#let blue  = rgb("#1B75B3")
#let ink   = rgb("#111111")
#let serif = ("Libertinus Sans", "Lato", "Liberation Sans")   // light humanist capitals

#rect(width: 100%, height: 100%, fill: white)

// ═══════════════════════════════════════════════════════════════════════════
//  FRONT COVER  (right panel)
// ═══════════════════════════════════════════════════════════════════════════

#let rw = 4.1in                                  // width of the rules
#let rx = fc-l + (tw - rw)/2
#let at(dy, body) = place(top + left, dx: fc-l, dy: bd + dy,
  block(width: tw, align(center, body)))
#let rule1(dy) = place(top + left, dx: rx, dy: bd + dy, line(length: rw, stroke: 0.8pt + ink))
#let rule2(dy) = {   // double blue rule
  place(top + left, dx: rx, dy: bd + dy, line(length: rw, stroke: 1pt + blue))
  place(top + left, dx: rx, dy: bd + dy + 0.055in, line(length: rw, stroke: 1pt + blue))
}

#rule2(1.05in)

// Title, upper part
#at(1.3in, text(font: serif, fill: ink, size: 44pt, tracking: 0.03em)[THE])
#rule1(2.12in)

// The large letterform
#at(2.4in, text(fill: blue, size: 205pt, weight: "bold", tracking: -0.03em)[C4])

#rule1(5.12in)

#at(5.22in, text(font: serif, fill: ink, size: 36pt, tracking: 0.02em)[PROGRAMMING \ LANGUAGE])

#rule2(6.7in)

// Author
#at(7.3in, text(fill: blue, size: 17pt, tracking: 0.04em)[DAVID WALTHER])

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

    #text(fill: blue, weight: "bold", size: 13pt)[Give me back my portable assembler.]

    #v(0.8em)
    C4 is a systems language evolved directly from standard C. It begins where C's fun and power went missing, under weaponized undefined behavior on one side and nanny-language abstractions on the other, and it asks what it would take to get them back without giving up the machine.

    #v(0.6em)
    The book catalogs the twelve structural warts of C, sets out seven founding principles, and walks chapter by chapter through every mechanism C4 adds to fix them: five orthogonal representation axes, a fifteen-tier monotonic operator precedence ladder, refinement types, a static number stack with decimal fixed-point and units, guaranteed dead-code elimination, cooperative inline assembly, whole-program modules, SMP concurrency, and debuggability that persists with the codebase.

    #v(0.6em)
    #text(fill: blue, style: "italic")[Explosively powerful. A systems language evolved from C.]
  ]
)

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
