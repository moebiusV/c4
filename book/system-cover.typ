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
// The layout of an early systems-programming handbook: cream stock, three red
// bars, an italic strapline, the title broken round one very large letterform.
// Measures are from the top left corner of the trimmed front panel.

#let cream = rgb("#DBD8CB")
#let red   = rgb("#D6004C")
#let roman = ("Nimbus Roman", "TeX Gyre Termes", "Liberation Serif")

// cream runs under the spine too, so a fold that wanders shows no white sliver
#place(top + left, dx: bd + tw, rect(width: sw + tw + bd, height: th + bd*2, fill: cream))

#let bar(dy) = place(top + left, dx: fc-l + 0.36in, dy: bd + dy,
  rect(width: 5.20in, height: 0.09in, fill: red))
#let line-at(dy, side, body) = place(top + left, dx: fc-l + 0.38in, dy: bd + dy,
  block(width: 5.15in, align(side, body)))
#let it(size, body) = text(font: roman, style: "italic", fill: ink, size: size)[#body]

#bar(0.12in)
#line-at(0.34in, center, it(21pt)[POSIX Systems Programming])

#line-at(1.62in, left, it(34pt)[Using])
#bar(2.06in)

#place(top + left, dx: fc-l, dy: bd + 2.15in,
  block(width: tw, height: 4.15in, align(center + horizon,
    text(font: roman, fill: ink, size: 325pt, top-edge: "cap-height", bottom-edge: "baseline", tracking: -0.02em)[C4])))

#bar(6.30in)
#line-at(6.52in, right, it(34pt)[on a POSIX System])

#line-at(8.00in, right, it(17pt)[David Walther])
#line-at(8.46in, right, text(font: roman, fill: ink, size: 22pt)[Volume Two])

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
    A language is only half of a programming system. The other half is what surrounds it: the binary interface, the startup code, the compiler's helper routines, the library, and the debugger.

    #v(0.6em)
    C4 keeps the language small and puts the rest where you can see it and leave it out. No quaternions used, none linked. No library wanted, none linked. No runtime at all, if you ask for none, as Ada can.

    #v(0.6em)
    Its library, libc4, gets right what C left to luck. A string carries its length, so there is no terminator to forget and no buffer to overrun. A temporary file has no name anyone can guess, and saving a file is one step that either survives a power cut or reports that it failed. These are interfaces that close off decades of traps.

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
