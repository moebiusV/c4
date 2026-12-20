// Print cover — Using C4 on a POSIX System
// 6x9 in trade paperback, single integrated spread (KDP / Lulu compatible).
// Typographic front in the manner of an early systems-programming handbook;
// the back is the blurb and the safe on white.
// buildabook cover rewrites the spine width below.
// Compile: typst compile cover.typ using-c4-on-a-posix-system-cover.pdf

#let tw = 6.00in   // trim width (one panel)
#let th = 9.00in   // trim height
#let sw = 0.22in   // spine width (87 pp, 50# cream)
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
// The layout of an early systems-programming handbook: three blue bars, an
// italic strapline, the title broken round one very large letterform and a second
// figure beside it.  Measures are from the top left corner of the trimmed front panel;
// text is placed by its baseline.

#let roman = ("Nimbus Roman", "TeX Gyre Termes", "Liberation Serif")

#let bar(x, y, w, h) = place(top + left, dx: fc-l + x, dy: bd + y, rect(width: w, height: h, fill: blue))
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

// the two figures, side by side, centred between the bars
#base(2.95in, 5.70in, center, text(font: roman, fill: ink, size: 318pt, tracking: 0.03em)[C4])
#bar(0.33in, 6.30in, 5.22in, 0.09in)

#base(5.54in, 6.71in, right, it(26.5pt)[on a POSIX System])

#base(5.52in, 8.25in, right, it(15pt)[David Walther])
#base(5.52in, 8.70in, right, up(24pt)[Volume Two])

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

    #text(fill: blue, weight: "bold", size: 15pt)[Using the C4 Language with POSIX]

    #v(0.5em)
    #text(weight: "bold", size: 11.5pt)[Where C gets in your way, C4 makes a way.]

    #v(0.9em)
    If a language is a UI (user interface), the system library and runtime are the API (application programming interface).  The API lets you interact with real systems, and with the real world.  In Volume 1, we documented the UI.  Here we document the API.

    #v(0.6em)
    Our work on the compiler interface, build system, system library, runtime, and application binary interface (ABI) stands on the shoulders of giants. Fifty years of accumulated wisdom about how to do things better and more safely has been folded into the C4 architecture. In Volume 1 we showed you how the language got rid of the footguns of the C language. In this book we show you how we got rid of even more footguns from the C API.

    #v(0.6em)
    If you've ever been caught by memory corruption, parsing/encoding mismatches, and resource exhaustion from simple string operations, you know the pain.  C4 solves it.  If your system has ever been compromised through a temporary file, C4 solves it.  The solutions aren't new, and they aren't ours, but we bring them all together into one easy-to-use package.  C4 is a smorgasbord of computer science, packaged so you can use it simply and effectively.

    #v(0.6em)
    C4 is still compatible with C, and with anything that C is compatible with.  Even FORTRAN, the oldest language still in use today (since 1957).

    #v(0.6em)
    #text(fill: blue, style: "italic")[Pay for what you use, and not a clock cycle more.]
  ]
)

// The safe, as on Volume 1: centred under the blurb and clear of the barcode zone.
#place(top + left, dx: bc-l + 0.4in, dy: bd + 6.55in,
  image("cover-safe.png", width: 2.3in))

// Barcode zone: intentionally empty.  KDP places the barcode itself in the lower right
// of the back cover (about 2 x 1.2 in, 0.25 in from the trim edge); anything drawn
// there makes the cover fail upload.  Keep this corner white.
