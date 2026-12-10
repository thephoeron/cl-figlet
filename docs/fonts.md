# Fonts

cl-figlet reads FIGfont Version 2 fonts (`.flf`, header `flf2a`) and TOIlet
fonts (`.tlf`, header `tlf2a`), each either plain or zip-compressed. A
zipped font is read through the first entry of its archive, as FIGlet reads
it. The 18 fonts of FIGlet 2.2.5 come with cl-figlet, in its `fonts/`
directory.

A **font designator** is a `font`, a string or symbol naming a font, or a
pathname: `render`'s `:font` and `*default-font*` take one.

---

### font, fontp

**Kind:** structure class, and its predicate.

**Syntax:** `(fontp object)`

A font as read from a file. Its slots are read-only, and the readers below
give its header fields and FIGcharacters. Fonts are made by `load-font` and
`find-font`, not by a constructor.

<!-- example: find-font -->
```lisp
(cl-figlet:find-font "slant")
=> #<CL-FIGLET:FONT slant>
(eq (cl-figlet:find-font "slant") (cl-figlet:find-font :slant))
=> T
```
<!-- end example -->

### load-font

**Kind:** function.

**Syntax:** `(load-font source &key name)`

Read a font from SOURCE and return it. SOURCE is:

- a **pathname**: the font file;
- a **string**: the file it names, if there is one; otherwise a font name,
  looked up in each of `*font-directories*` with the suffix `.flf` and then
  `.tlf`, and then as a path with those suffixes, as FIGlet does. A name
  ending in `.flf` or `.tlf` has the suffix taken off first;
- a **stream**: read to its end. A binary stream is read as octets; a
  character stream's text is encoded as UTF-8;
- a **vector of octets**: the font's bytes.

NAME, if given, becomes the font's name; otherwise a file's name without
its suffix is used. `load-font` reads the file every time it's called; to
load a font once and reuse it, use `find-font`.

**Signals:** `font-not-found` for a string that names neither a file nor a
font; `font-format-error` for data that isn't a FIGlet 2 font, a character
wider than 255 columns, or an unreadable zip archive; `file-error` if a file
can't be read; `type-error` for any other SOURCE.

<!-- example: load-font -->
```lisp
(cl-figlet:load-font #p"fonts/big.flf")
=> #<CL-FIGLET:FONT big>
(cl-figlet:load-font "tests/fixtures/emboss.tlf")
=> #<CL-FIGLET:FONT emboss>
(cl-figlet:load-font #p"tests/fixtures/standard-zipped.flf" :name "zipped")
=> #<CL-FIGLET:FONT zipped>
```
<!-- end example -->

From octets, with no name:

<!-- example: load-font-octets -->
```lisp
(cl-figlet:load-font (babel:string-to-octets
                       (format nil "flf2a$ 1 1 1 0 0~%~{~a@@~%~}"
                               (make-list 102 :initial-element "#"))
                       :encoding :latin-1))
=> #<CL-FIGLET:FONT (unnamed)>
```
<!-- end example -->

### find-font

**Kind:** function.

**Syntax:** `(find-font designator)`

Return the font DESIGNATOR designates: a font is returned as it is; a
string names a font, loaded with `load-font` the first time and cached
after that; a symbol is taken as its name in lower case; a pathname is
loaded, without caching.

**Signals:** as `load-font`; `type-error` for any other DESIGNATOR.

The example is under [font, fontp](#font-fontp) above.

### list-fonts

**Kind:** function.

**Syntax:** `(list-fonts)`

Return a sorted list of the names of the fonts (`.flf` and `.tlf` files) in
`*font-directories*`.

<!-- example: list-fonts -->
```lisp
(cl-figlet:list-fonts)
=> ("banner" "big" "block" "bubble" "digital" "ivrit" "lean" "mini" "mnemonic"
    "script" "shadow" "slant" "small" "smscript" "smshadow" "smslant"
    "standard" "term")
```
<!-- end example -->

### clear-font-cache

**Kind:** function.

**Syntax:** `(clear-font-cache)`

Forget the fonts `find-font` has cached, so the next use of each name reads
its file again. Returns NIL.

<!-- example: clear-font-cache -->
```lisp
(cl-figlet:clear-font-cache)
=> NIL
```
<!-- end example -->

### \*font-directories\*

**Kind:** variable.

**Initial value:** a list of one pathname, cl-figlet's own `fonts/` directory.

The directories searched, in order, for fonts and control files named
without a directory. Push a directory of your own onto it to use other
FIGlet fonts by name.

<!-- example: font-directories -->
```lisp
(mapcar (lambda (dir) (enough-namestring dir (asdf:system-source-directory "cl-figlet")))
        cl-figlet:*font-directories*)
=> ("fonts/")
```
<!-- end example -->

### \*default-font\*

**Kind:** variable.

**Initial value:** `"standard"`.

The font designator `render`, `render-lines` and `print-banner` use when no
`:font` is given.

<!-- example: default-font -->
```lisp
cl-figlet:*default-font*
=> "standard"
(let ((cl-figlet:*default-font* "mini")) (cl-figlet:render "x"))
=> the string:
```
```text
   
   
>< 
   
```
<!-- end example -->

### Font readers

**Kind:** functions. **Syntax:** `(reader font)`

| Reader | Returns |
|---|---|
| `font-name` | The font's name, or NIL |
| `font-source` | Where it was read from: a pathname, a stream, or `:octets` |
| `font-toilet-p` | True for a TOIlet font, false for a FIGfont |
| `font-hardblank` | The hardblank character, printed as a space but not blank for smushing; NIL if the header's byte is above 127, since FIGlet never matches it then |
| `font-height` | Rows in each FIGcharacter, at least 1 |
| `font-baseline` | Rows from the top to the baseline, as the header gives it (not used) |
| `font-max-length` | The header's Max_Length, at least 1 |
| `font-old-layout` | The header's Old_Layout, −1 to 63 |
| `font-full-layout` | The header's Full_Layout, 0 to 32767; worked out from Old_Layout when the header has none |
| `font-print-direction` | 0 for left to right, 1 for right to left; 0 when the header has none |

<!-- example: font-readers -->
```lisp
(let ((font (cl-figlet:find-font "standard")))
  (list (cl-figlet:font-name font) (cl-figlet:font-toilet-p font)
        (cl-figlet:font-hardblank font) (cl-figlet:font-height font)
        (cl-figlet:font-baseline font) (cl-figlet:font-max-length font)
        (cl-figlet:font-old-layout font) (cl-figlet:font-full-layout font)
        (cl-figlet:font-print-direction font)))
=> ("standard" NIL #\$ 6 5 16 15 24463 0)
(enough-namestring (cl-figlet:font-source (cl-figlet:find-font "standard"))
                   (asdf:system-source-directory "cl-figlet"))
=> "fonts/standard.flf"
(cl-figlet:fontp (cl-figlet:find-font "standard"))
=> T
```
<!-- end example -->

### font-comment

**Kind:** function. **Syntax:** `(font-comment font)`

The comment lines of FONT's header, each followed by a newline.

<!-- example: font-comment -->
```lisp
(cl-figlet:font-comment (cl-figlet:find-font "mini"))
=> the string:
```
```text
Mini by Glenn Chappell 4/93
Includes ISO Latin-1
figlet release 2.1 -- 12 Aug 1994
Permission is hereby given to modify this font, as long as the
modifier's name is placed on a comment line.

Modified by Paul Burton <solution@earthlink.net> 12/96 to include new parameter
supported by FIGlet and FIGWin.  May also be slightly modified for better use
of new full-width/kern/smush alternatives, but default output is NOT changed.

```
<!-- end example -->

### font-codes

**Kind:** function. **Syntax:** `(font-codes font)`

A fresh, sorted list of the character codes FONT defines: the 95 printable
ASCII characters, the seven German letters, and the font's code-tagged
FIGcharacters, code 0 (the "missing character") included if it has one.
Codes can be negative, since FIGfonts may tag FIGcharacters with negative
codes for control files to map to.

<!-- example: font-codes -->
```lisp
(length (cl-figlet:font-codes (cl-figlet:find-font "standard")))
=> 324
(subseq (cl-figlet:font-codes (cl-figlet:find-font "standard")) 0 8)
=> (32 33 34 35 36 37 38 39)
(last (cl-figlet:font-codes (cl-figlet:find-font "standard")) 3)
=> (729 731 733)
```
<!-- end example -->

### font-glyph

**Kind:** function. **Syntax:** `(font-glyph font code)`

A fresh list of the rows of FONT's FIGcharacter for CODE, an integer or a
character, with endmarks removed and hardblanks still in place; or NIL if
FONT doesn't define CODE. Changing the list or its strings doesn't change
the font.

<!-- example: font-glyph -->
```lisp
(cl-figlet:font-glyph (cl-figlet:find-font "standard") #\A)
=> ("     _    " "    / \\   " "   / _ \\  " "  / ___ \\ " " /_/   \\_\\"
    "          ")
(cl-figlet:font-glyph (cl-figlet:find-font "standard") 9731)
=> NIL
```
<!-- end example -->
