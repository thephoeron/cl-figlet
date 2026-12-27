# cl-figlet

[![Quicklisp](https://quickdocs.org/badge/cl-figlet.svg)](https://quickdocs.org/cl-figlet)
[![CI](https://github.com/thephoeron/cl-figlet/actions/workflows/ci.yml/badge.svg)](https://github.com/thephoeron/cl-figlet/actions/workflows/ci.yml)
[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)

```
      _        __ _       _      _
  ___| |      / _(_) __ _| | ___| |_
 / __| |_____| |_| |/ _` | |/ _ \ __|
| (__| |_____|  _| | (_| | |  __/ |_
 \___|_|     |_| |_|\__, |_|\___|\__|
                    |___/
```

A native, portable Common Lisp rewrite of [FIGlet](http://www.figlet.org/):
it renders text as ASCII art in FIGlet fonts. There's no shelling out to a
`figlet` binary and no foreign code.

- Reads **FIGfont Version 2** fonts (`.flf`) and **TOIlet** fonts (`.tlf`),
  plain or **zip-compressed**.
- Applies **FIGlet control files** (`.flc`): character translation, and the
  ISO 2022, DBCS, HZ, Shift-JIS and UTF-8 input modes.
- Lays text out in **full width**, **fitting** (kerning), **controlled
  smushing** (all six rules) and **universal smushing**, left to right or
  right to left, with word wrapping, justification and paragraph mode.
- **Default output is FIGlet 2.2.5's, byte for byte**: 1,068 cases are
  checked against output from the FIGlet 2.2.5 binary.
- **Vertical fitting and smushing**, which FIGlet 2.2.5 doesn't do, are
  available opt-in, following the FIGfont standard.
- Comes with the 18 fonts and 39 control files of FIGlet 2.2.5.

## Installing

cl-figlet is in [Quicklisp](https://www.quicklisp.org/beta/), which also
fetches its two dependencies, [babel](https://github.com/cl-babel/babel) and
[zippy](https://shinmera.github.io/zippy/):

```lisp
(ql:quickload "cl-figlet")
```

For changes made since Quicklisp's last release, add
[Ultralisp](https://ultralisp.org/), which follows this repository, to
Quicklisp:

```lisp
(ql-dist:install-dist "http://dist.ultralisp.org/" :prompt nil)
```

In a new session, the same `ql:quickload` loads the latest version. Quicklisp
then takes any other library that Ultralisp has from there too. If you would
rather not, clone this repository into `~/quicklisp/local-projects/`, and the
same form loads your copy instead.

## Using it

The full API, with an example for every exported symbol, is in
[`docs/`](docs/README.md).

```lisp
(cl-figlet:render "cl-figlet")          ; => the banner above, as a string
(cl-figlet:print-banner "Hello")        ; writes it to *standard-output*
(cl-figlet:render-lines "ok" :font "mini")
;; => ("      " " _ |  " "(_)|< " "      ")
```

`render` takes the text and these keyword arguments, each matching a FIGlet
option:

| Keyword | Values | FIGlet |
|---|---|---|
| `:font` | a font, a font name such as `"slant"`, or a pathname. Default `*default-font*`, `"standard"` | `-f` |
| `:width` | output width in columns; default 80 | `-w` |
| `:justify` | `:auto` (by direction), `:left`, `:center`, `:right` | `-x -l -c -r` |
| `:direction` | `:auto` (the font's), `:left-to-right`, `:right-to-left` | `-X -L -R` |
| `:layout` | `:default` (the font's), `:full-width`, `:fitting`, `:smushing` (by the font's rules), `:universal`, or an integer as for `-m` | `-s -W -k -S -o -m` |
| `:vertical-layout` | `:full` (default, as FIGlet 2.2.5), `:font` (the font's own), `:fitting`, `:smushing`, `:universal` | (none) |
| `:paragraph` | true for paragraph mode | `-p` |
| `:deutsch` | true to map `[\]{\|}~` to German letters | `-D` |
| `:control-files` | a list of control files or their names, applied in order | `-C` |

```lisp
(cl-figlet:render "Lisp" :font "slant" :layout :fitting)
```
```
    __     _
   / /    (_)_____ ____
  / /    / // ___// __ \
 / /___ / /(__  )/ /_/ /
/_____//_//____// .___/
               /_/
```

The text can be a string or a vector of octets. A string is taken as
already decoded: each character's code is looked up in the font. Octets are
decoded the way FIGlet decodes its input: ISO 2022 by default, which reads
plain bytes as Latin-1, or as a control file says (`utf8.flc` switches to
UTF-8, for example).

```lisp
(cl-figlet:render (babel:string-to-octets "Grüße" :encoding :utf-8)
                  :control-files '("utf8"))
```

### Fonts

```lisp
(cl-figlet:list-fonts)        ; => ("banner" "big" "block" ... "term")
(cl-figlet:list-control-files)
(cl-figlet:load-font #p"/path/to/font.flf")    ; also .tlf, and zipped fonts
(cl-figlet:load-font octets) (cl-figlet:load-font stream)
(cl-figlet:find-font "slant")  ; by name, loaded once and cached
```

Names are looked up first in cl-figlet's own `fonts/` directory, then in
C FIGlet's font directories, if any are installed: the one in
`FIGLET_FONTDIR`, then the usual places on Linux, macOS, BSD and Windows
(see [`*font-directories*`](docs/fonts.md#font-directories)). So any font
installed for C FIGlet can be used by name, and the bundled fonts still win
when names clash. A name is tried with `.flf` and then `.tlf`, as FIGlet
does. A font's readers (`font-height`, `font-hardblank`,
`font-full-layout`, `font-comment`, `font-codes`, `font-glyph`, ...) give
its header fields and FIGcharacters. `font-glyph` returns fresh copies.

Errors are signalled as `font-format-error`, `font-not-found` and
`control-file-not-found`, all subtypes of `figlet-error`.

### More fonts

cl-figlet comes with FIGlet 2.2.5's 18 fonts. Many more are collected
in [xero/figlet-fonts](https://github.com/xero/figlet-fonts). They aren't
part of cl-figlet: install them yourself, if you want them, in either of
two ways.

**Alongside C FIGlet.** If C FIGlet is installed, copy the fonts into its
font directory, as that repository's README suggests (for example
`/usr/share/figlet/` on Debian or Ubuntu). cl-figlet looks there already.

**In a directory of your own**, with or without C FIGlet. Clone the
repository into your user data directory:

```sh
# Linux and macOS
git clone https://github.com/xero/figlet-fonts.git ~/.local/share/figlet-fonts
```

```powershell
# Windows (PowerShell)
git clone https://github.com/xero/figlet-fonts.git "$env:LOCALAPPDATA\figlet-fonts"
```

Then add that directory to `*font-directories*` once cl-figlet is loaded, in
your Lisp init file (`~/.sbclrc`, or LispWorks's init file, for example)
or before you render. `uiop:xdg-data-home` returns `$XDG_DATA_HOME` if it
is set, otherwise `~/.local/share/` on Linux and macOS and `%LOCALAPPDATA%`
on Windows, so one form covers all three:

```lisp
(setf cl-figlet:*font-directories*
      (append cl-figlet:*font-directories*
              (list (uiop:xdg-data-home "figlet-fonts/"))))
```

Appending keeps the bundled fonts first, so `"standard"` still means
FIGlet 2.2.5's. To let the collection's fonts take precedence, put the
directory first instead. You can also set the environment variable
`FIGLET_FONTDIR` to the directory, which C FIGlet reads too; but then C
FIGlet looks only there, so it finds its own fonts only if the collection
has them as well.

`(cl-figlet:list-fonts)` then lists the new fonts, and
`(cl-figlet:font-search-directories)` shows where cl-figlet is looking.

Before you rely on these fonts, note:

- cl-figlet isn't tested against them. A font it can't read signals
  `font-format-error` when it's used, though `list-fonts` still lists it.
- Only the top level of each directory is searched.
- The repository doesn't state a licence, and its fonts have different
  authors and terms. Check a font's own comments (`font-comment`) before
  you redistribute it.

### Vertical layout

FIGlet 2.2.5 stacks output lines as they are. Ask for `:vertical-layout`
to move each line up into the one above it, by the FIGfont standard's
vertical fitting and smushing rules:

```lisp
(cl-figlet:render (format nil "AB~%CD") :vertical-layout :font)
```
```
    _    ____
   / \  | __ )
  / _ \ |  _ \
 / ___ \| |_) |
/_/___\_\____/
 / ___|  _ \
| |   | | | |
| |___| |_| |
 \____|____/
```

The standard describes the five vertical rules, but says nothing more about
how a line is moved. cl-figlet does it the way FIGlet moves a character
sideways, but per column instead of per row: each column allows the blank
rows between the two lines, plus one row where the sub-characters that meet
can be smushed, and the line moves up by the least of these. Rule 5 lets
stacks of `|` keep sliding into each other. There's no reference
implementation to compare against, so these tests were worked out by hand
from the standard (`tests/vertical-tests.lisp`).

## Compatibility with FIGlet 2.2.5

The target is the output of FIGlet 2.2.5 built with TOIlet font support
(its default build), and the tests compare against that binary. To match it,
cl-figlet keeps some of FIGlet's quirks:

- Font rows are decoded as **UTF-8**, even in `.flf` fonts. When a row
  isn't valid UTF-8 (the Latin-1 rows of `term.flf` or `bubble.flf`, for
  example), FIGlet keeps whatever its buffer held from the row before, so
  those characters come out empty or broken. cl-figlet copies that
  behaviour. In one case it can't: where FIGlet prints uninitialized memory
  (`bubble.flf` with Latin-1 input), cl-figlet's output is clean, so there
  is no golden test for that case.
- Lines are read at most 255 bytes at a time, as FIGlet reads them. A font
  file whose last line has no newline loses that line.
- Control files are parsed as FIGlet parses them, down to `readnum`
  accepting the digits A-F in any base.

It differs from FIGlet 2.2.5 on purpose in two places:

- **Right-to-left smushing** includes the bounds check that upstream FIGlet
  added after 2.2.5. Without it, 2.2.5 can read past the end of the line.
  The output of the 2.2.5 binary on the test inputs is the same either way.
- In **malformed fonts with rows of different widths**, FIGlet can read or
  write past the end of a row. cl-figlet treats the end of a row as the
  end, so its output is defined where FIGlet's isn't.

There's no command-line program. FIGlet's `-t` (terminal width), `-I`
(info) and `-A` (arguments as input) are left to the caller.

## Running the tests

The tests use [cl-falsify](https://github.com/thephoeron/cl-falsify), which
`ql:quickload` fetches with them:

```lisp
(ql:quickload "cl-figlet/tests")
(asdf:test-system "cl-figlet")
```

In LispWorks, `lw81.exe -build tools/run-tests-lispworks.lisp` runs the
tests and writes the transcript to `tools/lispworks-test-log.txt`.

The suite has three parts:

- **Golden tests**: 1,068 cases of fonts, layouts, `-m` values, widths,
  justification, direction, paragraph mode, odd input, control files,
  a TOIlet font and a zipped font. Each is compared byte for byte with
  output from the FIGlet 2.2.5 binary. `tools/make-goldens.lisp` regenerates
  them (it needs `figlet` 2.2.5 on the `PATH`). With `FIGLET_SOURCE` set to
  a 2.2.5 source tree, it first checks that the binary reproduces the
  upstream test suite's own expected outputs.
- **Property tests**, over drawn fonts and text. For example: one line is
  as tall as its font; full width is the sum of the glyph widths; no layout
  is wider than full width; right to left mirrors the order; no row reaches
  the output width; strings and their Latin-1 octets render alike.
- **Hand-worked vertical cases**, one or more for each rule.

Tested on SBCL 2.6.11 (Linux, x86-64) and LispWorks 8.1.2 (Windows, x64),
where all 46 tests and their 837 trials pass.

### Continuous integration

GitHub Actions runs the test suite on four implementations, each from its
most recent binary release, on Ubuntu 24.04 (x86-64). Only SBCL's result
decides whether a run passes; each of the others shows its own result. GCL
isn't tested, because Quicklisp doesn't support it. Results on 2026-12-14:

| Implementation | Version (where it comes from) | Result |
|---|---|---|
| SBCL | 2.6.11 (sbcl.org binary release) | passes: 46 tests, 837 trials |
| Clozure CL | 1.14 (GitHub binary release, linuxx8664) | passes: 46 tests, 837 trials |
| ECL | 21.2.1 (Ubuntu's package `21.2.1+ds-4.1ubuntu2`; ECL publishes no Linux binaries) | passes: 46 tests, 837 trials |
| CMUCL | 21f (common-lisp.net 32-bit x86 binary release) | passes: 46 tests, 837 trials |

ABCL, Clasp and CLISP aren't supported, because cl-figlet's dependency
zippy can't be loaded on them, so CI doesn't run them:

- **ABCL 1.9.2:** CFFI, which zippy needs through file-attributes and
  filesystem-utils, fails to load: the Java class `com.sun.jna.Pointer`
  (JNA) isn't found.
- **Clasp 3.0.1-432-g90f0ff882 (nightly):** CFFI fails to load: the symbol
  `clasp-ffi::%foreign-funcall-varargs` isn't found.
- **CLISP 2.49.93+:** filesystem-utils fails to load: it uses
  `defpackage`'s `:local-nicknames`, which CLISP lacks.

## About this library

cl-figlet was written by Claude (Opus 5.5, Anthropic): the plan, the code,
the tests and this documentation. It was built step by step, with each step
approved by "the Phoeron" Colin J.E. Lupton
<thephoeron@protonmail.com>, who orchestrated the work and made its design
decisions: a native rewrite rather than a binding; the MIT licence;
Quicklisp libraries allowed (zippy for zipped fonts); control files, TOIlet
fonts and zipped fonts in the first version, with no command-line program;
cl-falsify for the tests; and vertical smushing as an opt-in. Colin is the
maintainer.

FIGlet is by Glenn Chappell and Ian Chai, with John Cowan, Paul Burton,
Christiaan Keet and Claudio Matsuoka. The FIGfont standard is by John Cowan
and Paul Burton. The fonts are by their designers, named in each font's
comments. Thanks to all of them.

## Licence

cl-figlet is under the MIT licence; see `LICENSE`. The fonts and control
files in `fonts/` are FIGlet 2.2.5's, under its BSD 3-clause licence
(`fonts/LICENSE`). The ISO 8859 control files are also under Unicode, Inc.'s
terms, given in each file. `tests/fixtures/emboss.tlf` is Sam Hocevar's,
under the WTFPL.
