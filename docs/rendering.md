# Rendering

`render` turns text into a FIGlet banner and returns it as a string.
`render-lines` returns the rows as a list instead, and `print-banner`
writes the banner to a stream. All three take the same keyword arguments.

## Text

TEXT is one of:

- **a string** (or a character): each character's code is looked up in the
  font. The string is taken as already decoded, so any character the font
  defines can be used, whatever its code.
- **a vector of octets**: decoded the way FIGlet decodes its standard input.
  By default that is ISO 2022 with G0 as ASCII and G1 as the right half of
  Latin-1, so plain bytes read as Latin-1. A control file can switch to
  UTF-8, DBCS, HZ or Shift-JIS input (see [Control files](control-files.md)).

A newline ends an output line; a tab is a space; NUL is drawn like a
character the font doesn't define; other control characters and DEL are
ignored, as in FIGlet. A character the font doesn't define is drawn as the
font's code 0 FIGcharacter if it has one, or as nothing.

## Keyword arguments

| Keyword | Values | Default | FIGlet |
|---|---|---|---|
| `:font` | a `font`, a font name (string or symbol), or a pathname | `*default-font*` | `-f` |
| `:width` | output width in columns, a positive integer | 80 | `-w` |
| `:justify` | `:auto`, `:left`, `:center`, `:right` | `:auto` | `-x`, `-l`, `-c`, `-r` |
| `:direction` | `:auto`, `:left-to-right`, `:right-to-left` | `:auto` | `-X`, `-L`, `-R` |
| `:layout` | `:default`, `:full-width`, `:fitting`, `:smushing`, `:universal`, or an integer | `:default` | `-s`, `-W`, `-k`, `-S`, `-o`, `-m` |
| `:vertical-layout` | `:full`, `:font`, `:fitting`, `:smushing`, `:universal` | `:full` | none |
| `:paragraph` | a generalized boolean | false | `-p` (true), `-n` (false) |
| `:deutsch` | a generalized boolean | false | `-D` (true), `-E` (false) |
| `:control-files` | a list of control files or control-file designators | `()` | `-C`, once for each |

- `:width` is FIGlet's output width: no row is longer than WIDTH − 1
  columns. A width of 1 is a special case, as in FIGlet: rows aren't cut
  short, and each character goes on an output line of its own.
- `:justify :auto` is flush left for left-to-right text and flush right for
  right-to-left text. Centring and flushing right are within WIDTH columns.
- `:direction :auto` is the font's own print direction.
- `:layout` and `:vertical-layout` are described in [Layout](layout.md).
- `:control-files` are applied in order, as several `-C` options are.

FIGlet's other options are left to the caller: `-t` (use the terminal's
width), `-d` (see `*font-directories*` in [Fonts](fonts.md)), `-A` (arguments as text), `-N`
(clear the control files: pass none), `-I` and `-v` (information).

---

### render

**Kind:** function.

**Syntax:** `(render text &key font width justify direction layout vertical-layout paragraph deutsch control-files)`

Render TEXT and return the output as a string, each row ending with a
newline, exactly as FIGlet writes it to standard output.

**Signals:** `font-not-found` or `font-format-error` for a FONT that can't be
found or read; `control-file-not-found` for a control file that can't be
found; `type-error` for a value of TEXT or of a keyword argument outside the
ones listed above.

<!-- example: render -->
```lisp
(cl-figlet:render "Hi!")
=> the string:
```
```text
 _   _ _ _ 
| | | (_) |
| |_| | | |
|  _  | |_|
|_| |_|_(_)
           
```
<!-- end example -->

With a font, a layout, a width and a justification:

<!-- example: render-keys -->
```lisp
(cl-figlet:render "Lisp" :font "slant" :layout :fitting)
=> the string:
```
```text
    __     _            
   / /    (_)_____ ____ 
  / /    / // ___// __ \
 / /___ / /(__  )/ /_/ /
/_____//_//____// .___/ 
               /_/      
```
<!-- end example -->

<!-- example: render-width -->
```lisp
(cl-figlet:render "Hello there" :font "small" :width 30 :justify :center)
=> the string:
```
```text
       _  _     _ _     
      | || |___| | |___ 
      | __ / -_) | / _ \
      |_||_\___|_|_\___/
                        
     _   _                
    | |_| |_  ___ _ _ ___ 
    |  _| ' \/ -_) '_/ -_)
     \__|_||_\___|_| \___|
                          
```
<!-- end example -->

Octets with a control file that switches the input to UTF-8:

<!-- example: render-octets -->
```lisp
(cl-figlet:render (babel:string-to-octets "Grüße" :encoding :utf-8)
                  :control-files '("utf8"))
=> the string:
```
```text
  ____      _   _  ___      
 / ___|_ __(_) (_)/ _ \ ___ 
| |  _| '__| | | | |/ // _ \
| |_| | |  | |_| | |\ \  __/
 \____|_|   \__,_| ||_/\___|
                 |_|        
```
<!-- end example -->

### render-lines

**Kind:** function.

**Syntax:** `(render-lines text &key font width justify direction layout vertical-layout paragraph deutsch control-files)`

Render TEXT as `render` does, and return a fresh list of the rows, each a
string without its newline. Hardblanks have already become spaces.

**Signals:** as `render`.

<!-- example: render-lines -->
```lisp
(cl-figlet:render-lines "ok" :font "mini")
=> ("      " " _ |  " "(_)|< " "      ")
```
<!-- end example -->

### print-banner

**Kind:** function.

**Syntax:** `(print-banner text &rest keys &key (stream *standard-output*) &allow-other-keys)`

Render TEXT as `render` does, with the other KEYS, write the result to
STREAM, and return TEXT.

**Signals:** as `render`.

<!-- example: print-banner -->
```lisp
(cl-figlet:print-banner "cl" :font "small")
```
```text
    _ 
 __| |
/ _| |
\__|_|
      
```
```lisp
=> "cl"
```
<!-- end example -->

<!-- example: print-banner-stream -->
```lisp
(with-output-to-string (s)
  (cl-figlet:print-banner "ok" :font "mini" :stream s))
=> the string:
```
```text
      
 _ |  
(_)|< 
      
```
<!-- end example -->
