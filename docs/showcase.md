# Showcase

Each of the 18 fonts that come with cl-figlet, rendering its own name, as
FIGlet's `showfigfonts` does: `render` with the font's own layout and
FIGlet's default width of 80 columns. The note above each banner is read
from the font's header.

A font's vertical layout is used only when asked for with
`:vertical-layout :font`; by default, output lines are stacked as FIGlet
2.2.5 stacks them. See [Layout](layout.md).

Two of the fonts don't draw large letters, and are one row high. `term`
is meant, its comments say, to print text exactly as it is given unless a
control file is used; as in FIGlet 2.2.5, its characters beyond ASCII come
out empty, since the font stores them in Latin-1 (see
[Compatibility](compatibility.md)). `mnemonic` draws each character as its
RFC 1345 mnemonic in ASCII: `ä` as `&a:`, for example.

`ivrit` is a Hebrew font that prints right to left, so its own name, in
Latin letters, comes out in reverse order, flush right, as in FIGlet.

The fonts are FIGlet 2.2.5's, by the designers each one names, under
FIGlet's BSD 3-clause licence (`fonts/LICENSE`).

## banner

<!-- font-note: banner -->
FIGfont, 8 rows high, left to right. Horizontal layout: fitting. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "banner.flf version 2 by Ryan Youck (youck@cs.uregina.ca)"
<!-- end font-note -->

<!-- example: showcase-banner -->
```lisp
(cl-figlet:render "banner" :font "banner")
=> the string:
```
```text
                                          
#####    ##   #    # #    # ###### #####  
#    #  #  #  ##   # ##   # #      #    # 
#####  #    # # #  # # #  # #####  #    # 
#    # ###### #  # # #  # # #      #####  
#    # #    # #   ## #   ## #      #   #  
#####  #    # #    # #    # ###### #    # 
                                          
```
<!-- end example -->

## big

<!-- font-note: big -->
FIGfont, 8 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): smushing by equal character, underscore, hierarchy, horizontal line and vertical line supersmushing.

The font's first comment line: "Big by Glenn Chappell 4/93 -- based on Standard"
<!-- end font-note -->

<!-- example: showcase-big -->
```lisp
(cl-figlet:render "big" :font "big")
=> the string:
```
```text
 _     _       
| |   (_)      
| |__  _  __ _ 
| '_ \| |/ _` |
| |_) | | (_| |
|_.__/|_|\__, |
          __/ |
         |___/ 
```
<!-- end example -->

## block

<!-- font-note: block -->
FIGfont, 8 rows high, left to right. Horizontal layout: fitting. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Block by Glenn Chappell 4/93 -- straight version of Lean"
<!-- end font-note -->

<!-- example: showcase-block -->
```lisp
(cl-figlet:render "block" :font "block")
=> the string:
```
```text
                                            
_|        _|                      _|        
_|_|_|    _|    _|_|      _|_|_|  _|  _|    
_|    _|  _|  _|    _|  _|        _|_|      
_|    _|  _|  _|    _|  _|        _|  _|    
_|_|_|    _|    _|_|      _|_|_|  _|    _|  
                                            
                                            
```
<!-- end example -->

## bubble

<!-- font-note: bubble -->
FIGfont, 4 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): fitting.

The font's first comment line: "Bubble by Glenn Chappell 4/93"
<!-- end font-note -->

<!-- example: showcase-bubble -->
```lisp
(cl-figlet:render "bubble" :font "bubble")
=> the string:
```
```text
  _   _   _   _   _   _  
 / \ / \ / \ / \ / \ / \ 
( b | u | b | b | l | e )
 \_/ \_/ \_/ \_/ \_/ \_/ 
```
<!-- end example -->

## digital

<!-- font-note: digital -->
FIGfont, 3 rows high, left to right. Horizontal layout: smushing by equal character. Vertical layout (with `:vertical-layout :font`): universal smushing.

The font's first comment line: "Digital by Glenn Chappell 1/94 -- based on Bubble"
<!-- end font-note -->

<!-- example: showcase-digital -->
```lisp
(cl-figlet:render "digital" :font "digital")
=> the string:
```
```text
+-+-+-+-+-+-+-+
|d|i|g|i|t|a|l|
+-+-+-+-+-+-+-+
```
<!-- end example -->

## ivrit

<!-- font-note: ivrit -->
FIGfont, 6 rows high, right to left. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): fitting.

The font's first comment line: "Ivrit (Hebrew) Unicode font assembled by John Cowan <cowan@ccil.org>"
<!-- end font-note -->

<!-- example: showcase-ivrit -->
```lisp
(cl-figlet:render "ivrit" :font "ivrit")
=> the string:
```
```text
                                                            _   _            _ 
                                                           | |_(_)_ ____   _(_)
                                                           | __| | '__\ \ / / |
                                                           | |_| | |   \ V /| |
                                                            \__|_|_|    \_/ |_|
                                                                               
```
<!-- end example -->

## lean

<!-- font-note: lean -->
FIGfont, 8 rows high, left to right. Horizontal layout: fitting. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Lean by Glenn Chappell 4/93 -- based on various .sig's"
<!-- end font-note -->

<!-- example: showcase-lean -->
```lisp
(cl-figlet:render "lean" :font "lean")
=> the string:
```
```text
                                     
    _/                               
   _/    _/_/      _/_/_/  _/_/_/    
  _/  _/_/_/_/  _/    _/  _/    _/   
 _/  _/        _/    _/  _/    _/    
_/    _/_/_/    _/_/_/  _/    _/     
                                     
                                     
```
<!-- end example -->

## mini

<!-- font-note: mini -->
FIGfont, 4 rows high, left to right. Horizontal layout: universal smushing. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Mini by Glenn Chappell 4/93"
<!-- end font-note -->

<!-- example: showcase-mini -->
```lisp
(cl-figlet:render "mini" :font "mini")
=> the string:
```
```text
           
._ _ o._ o 
| | ||| || 
           
```
<!-- end example -->

## mnemonic

<!-- font-note: mnemonic -->
FIGfont, 1 row high, left to right. Horizontal layout: full width. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "mnemonic - a FIGfont by John Cowan <cowan@@ccil.org>"
<!-- end font-note -->

<!-- example: showcase-mnemonic -->
```lisp
(cl-figlet:render "mnemonic" :font "mnemonic")
=> the string:
```
```text
mnemonic
```
<!-- end example -->

## script

<!-- font-note: script -->
FIGfont, 7 rows high, left to right. Horizontal layout: fitting. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Script by Glenn Chappell 4/93"
<!-- end font-note -->

<!-- example: showcase-script -->
```lisp
(cl-figlet:render "script" :font "script")
=> the string:
```
```text
                          
               o          
 ,   __   ,_        _ _|_ 
/ \_/    /  |  |  |/ \_|  
 \/ \___/   |_/|_/|__/ |_/
                 /|       
                 \|       
```
<!-- end example -->

## shadow

<!-- font-note: shadow -->
FIGfont, 5 rows high, left to right. Horizontal layout: universal smushing. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Shadow by Glenn Chappell 6/93 -- based on Standard & SmShadow"
<!-- end font-note -->

<!-- example: showcase-shadow -->
```lisp
(cl-figlet:render "shadow" :font "shadow")
=> the string:
```
```text
      |               |                
  __| __ \   _` |  _` |  _ \\ \  \   / 
\__ \ | | | (   | (   | (   |\ \  \ /  
____/_| |_|\__,_|\__,_|\___/  \_/\_/   
                                       
```
<!-- end example -->

## slant

<!-- font-note: slant -->
FIGfont, 6 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): smushing by equal character, underscore and hierarchy.

The font's first comment line: "Slant by Glenn Chappell 3/93 -- based on Standard"
<!-- end font-note -->

<!-- example: showcase-slant -->
```lisp
(cl-figlet:render "slant" :font "slant")
=> the string:
```
```text
         __            __ 
   _____/ /___ _____  / /_
  / ___/ / __ `/ __ \/ __/
 (__  ) / /_/ / / / / /_  
/____/_/\__,_/_/ /_/\__/  
                          
```
<!-- end example -->

## small

<!-- font-note: small -->
FIGfont, 5 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): smushing by equal character, underscore, hierarchy and vertical line supersmushing.

The font's first comment line: "Small by Glenn Chappell 4/93 -- based on Standard"
<!-- end font-note -->

<!-- example: showcase-small -->
```lisp
(cl-figlet:render "small" :font "small")
=> the string:
```
```text
               _ _ 
 ____ __  __ _| | |
(_-< '  \/ _` | | |
/__/_|_|_\__,_|_|_|
                   
```
<!-- end example -->

## smscript

<!-- font-note: smscript -->
FIGfont, 5 rows high, left to right. Horizontal layout: fitting. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "SmScript by Glenn Chappell 4/93 -- based on Script"
<!-- end font-note -->

<!-- example: showcase-smscript -->
```lisp
(cl-figlet:render "smscript" :font "smscript")
=> the string:
```
```text
                                  
 ,           ,   _   ,_  o    _|_ 
/ \_/|/|/|  / \_/   /  | | |/\_|  
 \/  | | |_/ \/ \__/   |/|/|_/ |_/
                          (|      
```
<!-- end example -->

## smshadow

<!-- font-note: smshadow -->
FIGfont, 4 rows high, left to right. Horizontal layout: universal smushing. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "SmShadow by Glenn Chappell 4/93 -- based on Small"
<!-- end font-note -->

<!-- example: showcase-smshadow -->
```lisp
(cl-figlet:render "smshadow" :font "smshadow")
=> the string:
```
```text
               |              |              
(_-<  ` \ (_-<   \   _` |  _` |  _ \\ \  \ / 
___/_|_|_|___/_| _|\__,_|\__,_|\___/ \_/\_/  
                                             
```
<!-- end example -->

## smslant

<!-- font-note: smslant -->
FIGfont, 5 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): smushing by equal character, underscore, hierarchy and vertical line supersmushing.

The font's first comment line: "SmSlant by Glenn Chappell 6/93 - based on Small & Slant"
<!-- end font-note -->

<!-- example: showcase-smslant -->
```lisp
(cl-figlet:render "smslant" :font "smslant")
=> the string:
```
```text
                 __          __ 
  ___ __ _  ___ / /__ ____  / /_
 (_-</  ' \(_-</ / _ `/ _ \/ __/
/___/_/_/_/___/_/\_,_/_//_/\__/ 
                                
```
<!-- end example -->

## standard

<!-- font-note: standard -->
FIGfont, 6 rows high, left to right. Horizontal layout: smushing by equal character, underscore, hierarchy and opposite pair. Vertical layout (with `:vertical-layout :font`): smushing by equal character, underscore, hierarchy, horizontal line and vertical line supersmushing.

The font's first comment line: "Standard by Glenn Chappell & Ian Chai 3/93 -- based on Frank's .sig"
<!-- end font-note -->

<!-- example: showcase-standard -->
```lisp
(cl-figlet:render "standard" :font "standard")
=> the string:
```
```text
     _                  _               _ 
 ___| |_ __ _ _ __   __| | __ _ _ __ __| |
/ __| __/ _` | '_ \ / _` |/ _` | '__/ _` |
\__ \ || (_| | | | | (_| | (_| | | | (_| |
|___/\__\__,_|_| |_|\__,_|\__,_|_|  \__,_|
                                          
```
<!-- end example -->

## term

<!-- font-note: term -->
FIGfont, 1 row high, left to right. Horizontal layout: full width. Vertical layout (with `:vertical-layout :font`): full height.

The font's first comment line: "Terminal by Glenn Chappell 4/93"
<!-- end font-note -->

<!-- example: showcase-term -->
```lisp
(cl-figlet:render "term" :font "term")
=> the string:
```
```text
term
```
<!-- end example -->

