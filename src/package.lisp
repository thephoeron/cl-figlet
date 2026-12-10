;;;; package.lisp

(defpackage #:cl-figlet
  (:use #:cl)
  (:export
   ;; Conditions
   #:figlet-error
   #:font-format-error
   #:font-format-error-source
   #:font-not-found
   #:font-not-found-name
   #:control-file-not-found
   #:control-file-not-found-name
   ;; Fonts
   #:font
   #:fontp
   #:load-font
   #:find-font
   #:list-fonts
   #:clear-font-cache
   #:*font-directories*
   #:font-search-directories
   #:*default-font*
   #:font-name
   #:font-source
   #:font-toilet-p
   #:font-hardblank
   #:font-height
   #:font-baseline
   #:font-max-length
   #:font-old-layout
   #:font-full-layout
   #:font-print-direction
   #:font-comment
   #:font-codes
   #:font-glyph
   ;; Control files
   #:control-file
   #:control-file-p
   #:control-file-name
   #:load-control-file
   #:list-control-files
   ;; Rendering
   #:render
   #:render-lines
   #:print-banner))
