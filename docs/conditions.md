# Conditions

Every error cl-figlet signals itself is a `figlet-error`. Errors from the
system, such as a `file-error` when a file can't be read, or a `type-error`
for an argument of the wrong type, are signalled as they are.

<!-- example: conditions -->
```lisp
(handler-case (cl-figlet:load-font "no-such-font")
  (cl-figlet:font-not-found (e) (cl-figlet:font-not-found-name e)))
=> "no-such-font"
(handler-case (cl-figlet:load-font (babel:string-to-octets "not a font" :encoding :latin-1))
  (cl-figlet:font-format-error (e) (list (cl-figlet:font-format-error-source e) (princ-to-string e))))
=> (:OCTETS "Not a usable FIGlet font (OCTETS): not a FIGlet 2 font file")
(handler-case (cl-figlet:load-control-file "no-such-file")
  (cl-figlet:control-file-not-found (e) (cl-figlet:control-file-not-found-name e)))
=> "no-such-file"
(subtypep 'cl-figlet:font-not-found 'cl-figlet:figlet-error)
=> T, T
```
<!-- end example -->

---

### figlet-error

**Kind:** condition type. **Class precedence:** `figlet-error`, `error`, …

The base condition of the errors below.

### font-format-error, font-format-error-source

**Kind:** condition type, and its reader. **Class precedence:**
`font-format-error`, `figlet-error`, `error`, …

**Syntax:** `(font-format-error-source condition)`

Signalled by `load-font` (and so by `find-font` and `render`) when a font's
data can't be read as a FIGlet font: its header isn't a FIGlet 2 header, a
character is wider than 255 columns, or a zip archive can't be read. The
source is where the data came from: a pathname, a stream, `:octets`, or
NIL. The report says what was wrong.

### font-not-found, font-not-found-name

**Kind:** condition type, and its reader. **Class precedence:**
`font-not-found`, `figlet-error`, `error`, …

**Syntax:** `(font-not-found-name condition)`

Signalled when a string names neither a file nor a font in the
directories `font-search-directories` returns. The name is that string; the
report also lists the directories searched.

### control-file-not-found, control-file-not-found-name

**Kind:** condition type, and its reader. **Class precedence:**
`control-file-not-found`, `figlet-error`, `error`, …

**Syntax:** `(control-file-not-found-name condition)`

Signalled when a string names neither a file nor a control file in
the directories `font-search-directories` returns. The name is that string.
