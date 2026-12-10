;;;; tests/package.lisp

(defpackage #:cl-figlet-tests
  (:use #:cl #:cl-falsify)
  (:import-from #:cl-figlet
                #:render #:render-lines #:load-font #:find-font #:list-fonts
                #:font-height #:font-glyph #:font-codes #:font-full-layout #:font-old-layout
                #:font-print-direction #:font-hardblank #:font-toilet-p #:font-comment
                #:load-control-file #:list-control-files))

(in-package #:cl-figlet-tests)

(deffixture bundled-fonts-only (run)
  ;; Tests see only the fonts that come with cl-figlet, not C FIGlet's
  ;; or any others installed on the machine running them.
  (let ((cl-figlet:*font-directories*
          (list (asdf:system-relative-pathname "cl-figlet" "fonts/"))))
    (cl-figlet:clear-font-cache)
    (unwind-protect (funcall run)
      (cl-figlet:clear-font-cache))))

(defsuite all :documentation "Every cl-figlet test." :fixtures (bundled-fonts-only))
