# Layout

How `render`'s `:layout`, `:direction`, `:justify`, `:paragraph`,
`:deutsch` and `:vertical-layout` arguments shape the output. Terms follow
the FIGfont Version 2 standard (`figfont.txt` in FIGlet's sources).

## Horizontal layout

Each FIGcharacter is added to the right of the line (or the left, right to
left) in one of these ways:

| `:layout` | FIGlet | Effect |
|---|---|---|
| `:default` | `-s` | The font's own layout, from its Full_Layout (or Old_Layout) header field |
| `:full-width` | `-W` | Each FIGcharacter at its full width, as drawn |
| `:fitting` | `-k` | Moved together until they touch (kerning) |
| `:smushing` | `-S` | Moved one step further where the touching sub-characters smush by the font's rules; universal smushing if the font has none |
| `:universal` | `-o` | Universal smushing: the later FIGcharacter's sub-character wins where they overlap |
| an integer *n* | `-m` *n* | FIGlet's `-m`: below −1, the font's layout; −1, full width; 0, fitting; otherwise smushing by the rules in *n* & 63 |

<!-- example: layout-modes -->
```lisp
(dolist (layout '(:full-width :fitting :smushing :universal))
  (format t "~s~%~a" layout (cl-figlet:render "/\\" :font "standard" :layout layout)))
```
```text
:FULL-WIDTH
     __ __    
    / / \ \   
   / /   \ \  
  / /     \ \ 
 /_/       \_\
              
:FITTING
    ____    
   / /\ \   
  / /  \ \  
 / /    \ \ 
/_/      \_\
            
:SMUSHING
    ____    
   / /\ \   
  / /  \ \  
 / /    \ \ 
/_/      \_\
            
:UNIVERSAL
    ___    
   / \ \   
  / / \ \  
 / /   \ \ 
/_/     \_\
           
```
```lisp
=> NIL
```
<!-- end example -->

The rules, which a layout value adds together:

| Value | Rule | Smushes |
|---|---|---|
| 1 | Equal character | Two equal sub-characters into one (not hardblanks) |
| 2 | Underscore | `_` with any of `\|/\[]{}()<>`, which wins |
| 4 | Hierarchy | Two of `\|`, `/\`, `[]`, `{}`, `()`, `<>` from different classes: the later class wins |
| 8 | Opposite pair | `[]`, `][`, `{}`, `}{`, `()`, `)(` into `\|` |
| 16 | Big X | `/\` into `\|`, `\/` into `Y`, `><` into `X` (and `<>` not at all) |
| 32 | Hardblank | Two hardblanks into one |

As in FIGlet, a FIGcharacter less than two columns wide, or one following
such a FIGcharacter, is never smushed, only fitted.

<!-- example: layout-m -->
```lisp
(string= (cl-figlet:render "AB" :layout 0)
         (cl-figlet:render "AB" :layout :fitting))
=> T
```
<!-- end example -->

## Direction and justification

`:direction :right-to-left` adds each FIGcharacter to the left of the line.
With `:justify :auto`, right-to-left lines are flushed right.

<!-- example: direction -->
```lisp
(cl-figlet:render "abc" :font "small" :direction :right-to-left :width 40)
=> the string:
```
```text
                            _          
                         __| |__  __ _ 
                        / _| '_ \/ _` |
                        \__|_.__/\__,_|
                                       
```
<!-- end example -->

When a line is full, it breaks at the last run of spaces, and the word that
didn't fit begins the next line. A word wider than the whole line is broken
where it must be.

## Paragraph mode

With `:paragraph` true, a single newline is taken as a space, so lines of
text are filled into output lines; a newline followed by whitespace (a
blank line, or an indented line) still ends the line.

<!-- example: paragraph -->
```lisp
(cl-figlet:render (format nil "one~%two") :font "mini" :paragraph t)
=> the string:
```
```text
                     
 _ ._  _  _|_     _  
(_)| |(/_  |_\/\/(_) 
                     
```
<!-- end example -->

## Deutsch mode

With `:deutsch` true, `[\]{|}~` are drawn as `ÄÖÜäöüß`, the seven German
FIGcharacters every font has.

<!-- example: deutsch -->
```lisp
(cl-figlet:render "[]" :font "small" :deutsch t)
=> the string:
```
```text
 _  _ _   _ 
(_)(_|_) (_)
 /--\| |_| |
/_/\_\\___/ 
            
```
<!-- end example -->

## Vertical layout

FIGlet 2.2.5 stacks output lines as they are. `:vertical-layout` moves
each output line up into the one above it instead, by the standard's
vertical layout modes:

| `:vertical-layout` | Effect |
|---|---|
| `:full` | Lines stacked at their full height (FIGlet 2.2.5's behaviour, the default) |
| `:font` | The font's own vertical layout, from its Full_Layout field (full height if it gives none) |
| `:fitting` | Moved up until sub-characters touch |
| `:smushing` | Moved one step further where the touching sub-characters smush by the font's vertical rules; universal smushing if the font has none |
| `:universal` | Universal smushing: the lower line's sub-character wins |

The vertical rules, from Full_Layout:

| Value | Rule | Smushes |
|---|---|---|
| 256 | Equal character | Two equal sub-characters into one (not hardblanks) |
| 512 | Underscore | `_` with any of `\|/\[]{}()<>`, which wins |
| 1024 | Hierarchy | As the horizontal hierarchy rule (4) |
| 2048 | Horizontal line | `-` and `_`, stacked either way, into `=` |
| 4096 | Vertical line supersmushing | Stacks of `\|` slide into each other while only `\|` meets `\|` |

The standard doesn't say how far a line moves. cl-figlet moves it the way
FIGlet moves a FIGcharacter sideways, but column by column: each column
allows the blank rows between the two lines' sub-characters, plus one row
if the two that meet can be smushed (plus more for supersmushed `|`s), and
the line moves up by the least of these. A line never rises past the one
above it. Hardblanks count as visible, and are smushed only universally.

<!-- example: vertical -->
```lisp
(cl-figlet:render (format nil "AB~%CD") :vertical-layout :font)
=> the string:
```
```text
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
<!-- end example -->

<!-- example: vertical-fitting -->
```lisp
(cl-figlet:render-lines (format nil "o~%o") :font "mini" :vertical-layout :fitting)
=> ("    " " _  " "(_) " " _  " "(_) " "    ")
```
<!-- end example -->
