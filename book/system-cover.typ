// Print cover — Using C4 on a POSIX System
// 6x9 in trade paperback, single integrated spread (KDP / Lulu compatible).
// Typographic front in the manner of an early systems-programming handbook;
// the back is the blurb and the safe on white.
// buildabook cover rewrites the spine width below.
// Compile: typst compile cover.typ using-c4-on-a-posix-system-cover.pdf

#let tw = 6.00in   // trim width (one panel)
#let th = 9.00in   // trim height
#let sw = 0.21in   // spine width (85 pp, 50# cream)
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
// The layout of an early systems-programming handbook: three red bars, an
// italic strapline, the title broken round one very large letterform with a
// second figure standing in it on the lower bar, a small boxed mark bottom
// left.  Measures are from the top left corner of the trimmed front panel;
// text is placed by its baseline.

#let red   = rgb("#D6004C")
#let roman = ("Nimbus Roman", "TeX Gyre Termes", "Liberation Serif")

#let bar(x, y, w, h) = place(top + left, dx: fc-l + x, dy: bd + y, rect(width: w, height: h, fill: red))
// anchor: left, center or right of the text; x is where the anchor goes
#let base(x, y, anchor, body) = context {
  let t = text(top-edge: "cap-height", bottom-edge: "baseline", body)
  let m = measure(t)
  let off = if anchor == left { 0pt } else if anchor == right { m.width } else { m.width/2 }
  place(top + left, dx: fc-l + x - off, dy: bd + y - m.height, t)
}
#let it(size, body) = text(font: roman, style: "italic", fill: ink, size: size, body)
#let up(size, body) = text(font: roman, fill: ink, size: size, body)

#bar(0.35in, -0.04in, 5.18in, 0.09in)
#base(2.95in, 0.33in, center, it(18.5pt)[POSIX Systems Programming])

#base(0.37in, 1.97in, left, it(26pt)[Using])
#bar(0.36in, 2.06in, 5.19in, 0.085in)

// the letter, and the figure standing in it (a white edge keeps them apart)
#base(0.34in, 6.14in, left, up(408pt)[C])
#base(2.72in, 6.385in, left, text(font: roman, size: 372pt, fill: white, stroke: 9pt + white)[4])
#bar(0.33in, 6.30in, 5.22in, 0.09in)
#base(2.72in, 6.385in, left, up(372pt)[4])

#base(5.54in, 6.71in, right, it(26.5pt)[on a POSIX System])

#base(5.52in, 8.25in, right, it(15pt)[David Walther])
#base(5.52in, 8.70in, right, up(24pt)[Volume Two])

#base(0.615in, 8.21in, center, up(8.5pt)[A C4])
#place(top + left, dx: fc-l + 0.34in, dy: bd + 8.25in,
  rect(width: 0.55in, height: 0.37in, stroke: 0.6pt + ink))
#base(0.615in, 8.525in, center, up(23pt)[{ }])
#base(0.615in, 8.73in, center, up(8.5pt)[HANDBOOK])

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

#spine-text("Using C4 on a POSIX System", size: 12pt, fill: ink, dy: 3.3in)
#spine-text("DAVID WALTHER", size: 8.5pt, fill: ink, dy: 7.35in, tracking: 0.18em, weight: "regular")

// ═══════════════════════════════════════════════════════════════════════════
//  BACK COVER  (left panel)
// ═══════════════════════════════════════════════════════════════════════════

#place(top + left, dx: bc-l + sm, dy: bd + 0.75in,
  block(width: tw - sm*2)[
    #set text(fill: ink, size: 10.5pt)
    #set par(first-line-indent: 0em, leading: 0.65em, justify: false)

    #text(fill: blue, weight: "bold", size: 13.5pt)[The C library and the C runtime, done right.]

    #v(0.9em)
    You know the language. Come and meet the system that goes with it.

    #v(0.6em)
    We fixed decades of string handling and temporary file errors, taking best practices proven by time and making them easy, no-brainer choices.

    #v(0.6em)
    Terminals and users, programs and networks: old traps cleared away, and what was already good left just as you know it.

    #v(0.6em)
    Take as much as you like. Take none at all.

    #v(0.6em)
    It still links with C's own startup code and runtime, if you want it to.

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
