;;;; tests/package.lisp

(defpackage #:cl-figlet-tests
  (:use #:cl #:cl-falsify)
  (:import-from #:cl-figlet
                #:render #:render-lines #:load-font #:find-font #:list-fonts
                #:font-height #:font-glyph #:font-codes #:font-full-layout #:font-old-layout
                #:font-print-direction #:font-hardblank #:font-toilet-p #:font-comment
                #:load-control-file #:list-control-files))

(in-package #:cl-figlet-tests)

(defsuite all :documentation "Every cl-figlet test.")
