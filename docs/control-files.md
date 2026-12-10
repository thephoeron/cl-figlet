# Control files

A FIGlet control file (`.flc`) changes how input is read before it is
drawn: it can translate characters to others, and set how octet input is
decoded. The 39 control files of FIGlet 2.2.5 come with cl-figlet, in its
`fonts/` directory. They are parsed as FIGlet parses them, and given to
`render` with `:control-files`, in the order FIGlet's `-C` options would
apply them.

| Command | Effect |
|---|---|
| `t` *from* *to* | Translate a character, or a range *a*`-`*b* to a range starting at *to* |
| *number* *number* | Translate the first code to the second |
| `f` | Freeze: end a group of translations. Within a group, only the first translation that matches applies; each group then applies to what the groups before it produced. Each control file begins a new group |
| `u` | Decode octet input as UTF-8 |
| `b`, `j`, `h` | Decode octet input as DBCS, Shift-JIS or HZ |
| `g0`–`g3`, `gL`, `gR` | Set up ISO 2022 decoding (the default) |
| `#`, other | A comment line |

A **control-file designator** is a `control-file` or anything
`load-control-file` accepts.

The decoding commands affect only octet input. A string passed to `render`
is already characters, so only the translations apply to it.

---

### control-file, control-file-p, control-file-name

**Kind:** structure class, its predicate, and a reader.

**Syntax:** `(control-file-p object)`, `(control-file-name control-file)`

A parsed control file. Its name is the NAME given to `load-control-file`,
or the file's name without its suffix, or NIL.

<!-- example: load-control-file -->
```lisp
(cl-figlet:load-control-file "upper")
=> #<CL-FIGLET:CONTROL-FILE upper>
(cl-figlet:control-file-name (cl-figlet:load-control-file "upper"))
=> "upper"
(cl-figlet:control-file-p (cl-figlet:load-control-file "upper"))
=> T
```
<!-- end example -->

### load-control-file

**Kind:** function.

**Syntax:** `(load-control-file source &key name)`

Read a control file from SOURCE and return it. SOURCE is a `control-file`
(returned as it is), a pathname, a string naming a file or a control file in
the directories `font-search-directories` returns (suffix `.flc`), a symbol
(its name in lower case), a stream, or a vector of octets. As in FIGlet,
anything that isn't a command is skipped, so parsing never fails.

**Signals:** `control-file-not-found` for a name that names neither a file
nor a control file; `file-error` if a file can't be read; `type-error` for
any other SOURCE.

The example is under [control-file](#control-file-control-file-p-control-file-name)
above. In use, from a file and from octets:

<!-- example: control-file-use -->
```lisp
(cl-figlet:render "abc" :font "small" :control-files '("upper"))
=> the string:
```
```text
   _   ___  ___ 
  /_\ | _ )/ __|
 / _ \| _ \ (__ 
/_/ \_\___/\___|
                
```
<!-- end example -->

<!-- example: control-file-own -->
```lisp
(let ((swap (cl-figlet:load-control-file
             (babel:string-to-octets (format nil "t a b~%t b a~%") :encoding :latin-1)
             :name "swap")))
  (cl-figlet:render "ab" :font "small" :control-files (list swap)))
=> the string:
```
```text
 _          
| |__  __ _ 
| '_ \/ _` |
|_.__/\__,_|
            
```
<!-- end example -->

### list-control-files

**Kind:** function.

**Syntax:** `(list-control-files)`

Return a sorted list of the names of the control files (`.flc`) in
the directories `font-search-directories` returns.

<!-- example: list-control-files -->
```lisp
(cl-figlet:list-control-files)
=> ("646-ca" "646-ca2" "646-cn" "646-cu" "646-de" "646-dk" "646-es" "646-es2"
    "646-fr" "646-gb" "646-hu" "646-irv" "646-it" "646-jp" "646-kr" "646-no"
    "646-no2" "646-pt" "646-pt2" "646-se" "646-se2" "646-yu" "8859-2" "8859-3"
    "8859-4" "8859-5" "8859-7" "8859-8" "8859-9" "frango" "hz" "ilhebrew"
    "jis0201" "koi8r" "moscow" "upper" "ushebrew" "uskata" "utf8")
```
<!-- end example -->
