// Print cover — Learning C4 System Programming
// 6x9 in trade paperback, single integrated spread (KDP / Lulu compatible).
// Typographic cover in the manner of a classic programming-language text:
// white page, double blue rules, a very large blue letterform, light
// capitals above and below, the author in blue.  No picture.
// buildabook cover rewrites the spine width below.
// Compile: typst compile cover.typ learning-c4-system-programming-cover.pdf

#let tw = 6.00in   // trim width (one panel)
#let th = 9.00in   // trim height
#let sw = 0.19in   // spine width (74 pp, 50# cream)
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
#at(1.225in, text(font: serif, fill: ink, size: 44pt, tracking: 0.03em)[LEARNING])
#rule1(1.79in)

// The large letterform
#at(2.5in, text(fill: blue, size: 205pt, weight: "bold", tracking: -0.03em)[C4])

#rule1(5.255in)

#at(5.395in, text(font: serif, fill: ink, size: 36pt, tracking: 0.02em)[SYSTEM \ PROGRAMMING])

#rule2(6.55in, top-black: false)       // blue, black

#at(6.75in, text(font: serif, fill: ink, size: 12pt, tracking: 0.2em)[VOLUME TWO])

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

#spine-text("Learning C4 System Programming", size: 12pt, dy: 3.3in)
#spine-text("DAVID WALTHER", size: 8.5pt, dy: 7.35in, tracking: 0.18em, weight: "regular")

// ═══════════════════════════════════════════════════════════════════════════
//  BACK COVER  (left panel)
// ═══════════════════════════════════════════════════════════════════════════

#place(top + left, dx: bc-l + sm, dy: bd + 0.75in,
  block(width: tw - sm*2)[
    #set text(fill: ink, size: 10.5pt)
    #set par(first-line-indent: 0em, leading: 0.65em, justify: false)

    #text(fill: blue, weight: "bold", size: 13.5pt)[The C library and the C runtime, done right.]

    #v(0.9em)
    A language is only half of a programming system. The other half is what surrounds it: the binary interface, the startup code, the compiler's helper routines, the library, and the debugger.

    #v(0.6em)
    C4 keeps the language small and puts the rest where you can see it and leave it out. No quaternions used, none linked. No library wanted, none linked. No runtime at all, if you ask for none, as Ada can.

    #v(0.6em)
    And it links beside C's own startup code and library without a fight.

    #v(0.6em)
    #text(fill: blue, style: "italic")[Pay for what you use.]
  ]
)

// The safe, as on Volume 1: centred under the blurb and clear of the barcode zone.
#place(top + left, dx: bc-l + 0.4in, dy: bd + 5.2in,
  image("cover-safe.png", width: 2.95in))

// Barcode zone: intentionally empty.  KDP places the barcode itself in the lower right
// of the back cover (about 2 x 1.2 in, 0.25 in from the trim edge); anything drawn
// there makes the cover fail upload.  Keep this corner white.
