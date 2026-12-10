# Compatibility with FIGlet 2.2.5

cl-figlet's target is the output of FIGlet 2.2.5 as it is usually built,
with TOIlet font support (`TLF_FONTS`). With `:vertical-layout :full`, the
default, `render` returns exactly what that FIGlet writes to standard
output for the same font, options and input octets. The test suite checks
this on 1,068 cases, against output from the FIGlet 2.2.5 binary.

## FIGlet's behaviour, kept

- **Font rows are decoded as UTF-8**, even in `.flf` fonts, since FIGlet
  built with `TLF_FONTS` decodes every font that way. Where a row isn't
  valid UTF-8 (the Latin-1 rows of `term.flf`, `digital.flf` and
  `bubble.flf`), FIGlet leaves in its buffer whatever it held from the row
  before, and strips that again. cl-figlet keeps such a buffer too, so those
  characters come out as they do in FIGlet: empty, or a piece of the row
  above. Only where FIGlet prints uninitialized memory (`bubble.flf` with
  Latin-1 input) does cl-figlet's output differ, and there it is clean.
- **Lines are read as FIGlet reads them:** at most 255 bytes at a time, a
  CR, LF or CRLF ending a line, and a last line with no newline lost.
- **Code tags** are read as C's `strtol` reads them (decimal, `0` octal,
  `0x` hex, negative), and reading stops at the first line that isn't one.
  A later FIGcharacter for the same code replaces an earlier one.
- **The header** is read as FIGlet's `sscanf` reads it, so the hardblank is
  the character after `flf2a`, whatever it is, and only the first five
  numbers are required.
- **Control files** are parsed as FIGlet parses them, down to its number
  reader accepting the digits A–F in any base.
- **Smushing** follows FIGlet's `smushem` and `smushamt`, including its
  rules that FIGcharacters under two columns wide are never smushed, and
  that in universal smushing the later character in the text wins in
  either direction.
- **Line breaking, justification and paragraph mode** follow FIGlet's main
  loop, including how it absorbs spaces after a forced break.

## Differences

- **Right-to-left smushing** has the bounds check that upstream FIGlet
  added after 2.2.5, so that it never smushes deeper than the line is
  long. 2.2.5 reads past the end of the line there; its output on the test
  inputs is the same either way.
- **Malformed fonts with rows of different widths:** FIGlet can read or
  write past the end of a row, and its output depends on stale memory.
  cl-figlet treats the end of a row as the end.
- **Vertical layout** exists only in cl-figlet, and is off by default; see
  [Layout](layout.md#vertical-layout).
- **Font directories:** C FIGlet looks in one directory, `FIGLET_FONTDIR` or
  the one it was built with. cl-figlet looks in its own fonts first, then in
  `FIGLET_FONTDIR` and every usual C FIGlet font directory that exists (see
  [`*font-directories*`](fonts.md#font-directories)).
- **Strings** are an addition: FIGlet reads only octets. A string's
  characters are taken as decoded, so they bypass the input decoding.
- **There is no command-line program**, and so no `-t`, `-A`, `-I` or `-v`.
