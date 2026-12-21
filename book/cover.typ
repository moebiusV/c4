// Print cover — The C4 Programming Language
// 6x9 in trade paperback, single integrated spread (KDP / Lulu compatible).
// Typographic cover in the manner of a classic programming-language text:
// white page, double blue rules, a very large blue letterform, light
// capitals above and below, the author in blue.  No picture.
// buildabook cover rewrites the spine width below.
// Compile: typst compile cover.typ the-c4-programming-language-cover.pdf

#let tw = 6.00in   // trim width (one panel)
#let th = 9.00in   // trim height
#let sw = 0.26in   // spine width (103 pp, 50# cream)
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

#at(6.75in, text(font: serif, fill: ink, size: 12pt, tracking: 0.2em)[VOLUME ONE])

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

    #text(fill: blue, weight: "bold", size: 13.5pt)[The simplicity and power of the original C, without the footguns and headaches.]

    #v(0.9em)
    If you wrote C in the 1970s or 1980s, you remember why people fell in love with it. C was a portable assembler. You looked at a struct and knew the byte offsets. You looked at an integer and knew when, where and how it would overflow. Nothing stood between you and the CPU: no runtime nanny, no garbage collector stalling at the wrong millisecond, no forty-line wall of template errors.

    #v(0.6em)
    Over the past thirty years that was hollowed out from two directions. C broke its own contract: "the machine does what the machine does" became "the optimizer does what the optimizer wants", and the footguns stayed. Its successors offered a different bargain: we will save you from yourself, if you surrender control.

    #v(0.6em)
    C4 takes a different path. Starting from C, it follows these principles: keep the power, fix the footguns, and surrender neither the machine nor your ergonomics.

    #v(0.6em)
    #text(fill: blue, style: "italic")[Who needs footguns when you have C4?]
  ]
)

// The safe: line art on white, centred under the blurb and clear of the barcode
// zone below it (KDP's 2 x 1.2 in box ends 0.25 in from the trim: it spans
// y 7.55-8.75 in, so the picture stops at 7.35 in).
// Horizontally centred between the trim edge and the left side of KDP's barcode
// box (which starts 3.75 in from the left trim): 0.4 in clear on each side.
#place(top + left, dx: bc-l + 0.4in, dy: bd + 5.2in,
  image("cover-safe.png", width: 2.95in))

// Barcode zone: intentionally empty.  KDP places the barcode itself in the lower right
// of the back cover (about 2 x 1.2 in, 0.25 in from the trim edge); anything drawn
// there makes the cover fail upload.  Keep this corner white.
