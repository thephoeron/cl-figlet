;;;; cl-figlet.asd

(asdf:defsystem "cl-figlet"
  :description "A native Common Lisp rewrite of FIGlet: render text as ASCII art from FIGfont (.flf) and TOIlet (.tlf) fonts."
  :long-description "cl-figlet reads FIGfont Version 2 fonts, plain or zip-compressed, and TOIlet fonts, applies FIGlet control files (.flc), and lays out text with full-width, fitting and smushing layouts. Its default output matches FIGlet 2.2.5 byte for byte. Vertical fitting and smushing, which FIGlet 2.2.5 does not do, are available as an opt-in."
  :author "Claude (Anthropic)"
  :maintainer "\"the Phoeron\" Colin J.E. Lupton <thephoeron@protonmail.com>"
  :license "MIT"
  :version "0.1.0"
  :homepage "https://github.com/thephoeron/cl-figlet"
  :source-control (:git "https://github.com/thephoeron/cl-figlet.git")
  :bug-tracker "https://github.com/thephoeron/cl-figlet/issues"
  :depends-on ("uiop" "babel" "zippy")
  :pathname "src/"
  :serial t
  :components ((:file "package")
               (:file "conditions")
               (:file "bytes")
               (:file "font")
               (:file "control")
               (:file "layout")
               (:file "vertical")
               (:file "render")
               (:file "documentation"))
  :in-order-to ((asdf:test-op (asdf:test-op "cl-figlet/tests"))))

(asdf:defsystem "cl-figlet/tests"
  :description "Tests for cl-figlet, written with cl-falsify."
  :author "Claude (Anthropic)"
  :maintainer "\"the Phoeron\" Colin J.E. Lupton <thephoeron@protonmail.com>"
  :license "MIT"
  :depends-on ("cl-figlet" "cl-falsify")
  :pathname "tests/"
  :serial t
  :components ((:file "package")
               (:file "support")
               (:file "font-tests")
               (:file "layout-tests")
               (:file "vertical-tests")
               (:file "golden-tests"))
  :perform (asdf:test-op (op c)
             (uiop:symbol-call '#:cl-falsify '#:test-system "CL-FIGLET-TESTS::ALL"
                               :seed 1
                               :report-file (asdf:system-relative-pathname c "test-report.sexp"))))
