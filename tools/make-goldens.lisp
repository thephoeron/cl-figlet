;;;; tools/make-goldens.lisp
;;;;
;;;; Regenerate the golden outputs in tests/golden/ by running the
;;;; reference FIGlet 2.2.5 binary (`figlet` on the PATH) over the inputs
;;;; in tests/inputs/, with cl-figlet's own fonts. Writes one file per
;;;; case and tests/golden/cases.sexp, which tells the tests how to
;;;; render each case with cl-figlet.
;;;;
;;;; Run from the repository root:
;;;;   sbcl --non-interactive --load tools/make-goldens.lisp
;;;;
;;;; It also makes tests/fixtures/standard-zipped.flf with zippy, and
;;;; checks that the binary still reproduces the upstream expected
;;;; outputs in the reference checkout given by FIGLET_SOURCE, if set.

(require :asdf)
(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(funcall (intern "QUICKLOAD" "QL") "zippy" :silent t)

(defpackage #:cl-figlet-goldens (:use #:cl))
(in-package #:cl-figlet-goldens)

(defparameter *root* (truename "./"))
(defun path (relative) (merge-pathnames relative *root*))

(defparameter *fonts*
  '("banner" "big" "block" "bubble" "digital" "ivrit" "lean" "mini" "mnemonic"
    "script" "shadow" "slant" "small" "smscript" "smshadow" "smslant" "standard" "term"))

(defparameter *cases* '()
  "Each case: (name input figlet-args render-args).")

(defun add (name input args render)
  (push (list name input args render) *cases*))

(defun font-args (font)
  (cond ((null font) '())
        ((search "/" font) (list "-f" (namestring (path font))))
        (t (list "-f" font))))

(defun font-render (font)
  (cond ((null font) '())
        ((search "/" font) (list :font-file font))
        (t (list :font font))))

(defparameter *layouts*
  '((nil () ()) ("W" ("-W") (:layout :full-width)) ("k" ("-k") (:layout :fitting))
    ("S" ("-S") (:layout :smushing)) ("o" ("-o") (:layout :universal))))

(defparameter *justifications*
  '(("x" ("-x") (:justify :auto)) ("l" ("-l") (:justify :left))
    ("c" ("-c") (:justify :center)) ("r" ("-r") (:justify :right))))

(defparameter *directions*
  '(("L" ("-L") (:direction :left-to-right)) ("R" ("-R") (:direction :right-to-left))))

(defun build-cases ()
  (setf *cases* '())
  ;; Every font, with the upstream input and two of our own.
  ;; Not bubble with Latin-1 input: bubble.flf's Latin-1 rows are invalid
  ;; UTF-8 and longer than the row before them, so FIGlet 2.2.5 prints
  ;; uninitialized memory for them, and its output can't be reproduced.
  (dolist (font *fonts*)
    (dolist (input '("input.txt" "ascii.txt" "latin1.bin"))
      (unless (and (string= font "bubble") (string= input "latin1.bin"))
        (add (format nil "font-~a-~a" font (pathname-name input)) input
             (font-args font) (font-render font)))))
  ;; Every font in every horizontal layout, both directions.
  (dolist (font *fonts*)
    (dolist (layout *layouts*)
      (dolist (dir *directions*)
        (add (format nil "layout-~a-~a-~a" font (or (first layout) "default") (first dir))
             "ascii.txt"
             (append (font-args font) (second layout) (second dir))
             (append (font-render font) (third layout) (third dir))))))
  ;; -m with assorted smushing-rule sets.
  (dolist (font '("standard" "slant" "big" "small" "banner" "block"))
    (dolist (m '(-2 -1 0 1 2 4 8 16 32 3 15 31 63 64 128))
      (add (format nil "m-~a-~a" font m) "ascii.txt"
           (append (font-args font) (list "-m" (princ-to-string m)))
           (append (font-render font) (list :layout m)))))
  ;; Widths, justification and direction, with wrapping inputs.
  (dolist (font '("standard" "small" "banner" "mini" "term"))
    (dolist (width '(1 2 5 20 40 80 132))
      (dolist (just *justifications*)
        (dolist (dir *directions*)
          (dolist (input '("words.txt" "spaces.txt"))
            (add (format nil "wrap-~a-w~a-~a~a-~a" font width (first just) (first dir)
                         (pathname-name input))
                 input
                 (append (font-args font) (list "-w" (princ-to-string width))
                         (second just) (second dir))
                 (append (font-render font) (list :width width)
                         (third just) (third dir))))))))
  ;; Paragraph mode.
  (dolist (font '("standard" "small" "mini"))
    (dolist (width '(40 80 250))
      (dolist (input '("longtext.txt" "para.txt" "spaces.txt"))
        (dolist (p '((nil () ()) ("p" ("-p") (:paragraph t))))
          (add (format nil "para-~a-w~a-~a-~a" font width (pathname-name input) (or (first p) "n"))
               input
               (append (font-args font) (list "-w" (princ-to-string width)) (second p))
               (append (font-render font) (list :width width) (third p)))))))
  ;; Odd inputs.
  (dolist (font '("standard" "big" "term" "mnemonic"))
    (dolist (input '("controls.txt" "empty.txt" "nonl.txt" "cr.txt" "utf8.txt" "deutsch.txt"))
      (add (format nil "odd-~a-~a" font (pathname-name input)) input
           (font-args font) (font-render font))))
  ;; Deutsch mode.
  (dolist (font '("standard" "big" "small"))
    (add (format nil "deutsch-~a" font) "deutsch.txt"
         (append (font-args font) '("-D")) (append (font-render font) '(:deutsch t))))
  ;; Control files.
  (dolist (spec '(("utf8" "utf8.txt" "standard") ("utf8" "utf8.txt" "mnemonic")
                  ("upper" "ascii.txt" "standard") ("upper" "latin1.bin" "big")
                  ("uskata" "ascii.txt" "banner") ("jis0201" "latin1.bin" "banner")
                  ("frango" "ascii.txt" "standard") ("koi8r" "latin1.bin" "banner")
                  ("moscow" "ascii.txt" "banner") ("ilhebrew" "ascii.txt" "ivrit")
                  ("ushebrew" "ascii.txt" "ivrit") ("hz" "hz.txt" "mnemonic")
                  ("8859-2" "latin1.bin" "mnemonic") ("8859-5" "latin1.bin" "mnemonic")
                  ("8859-7" "latin1.bin" "mnemonic") ("8859-9" "latin1.bin" "standard")
                  ("646-de" "ascii.txt" "standard") ("646-fr" "ascii.txt" "standard")
                  ("646-jp" "ascii.txt" "standard") ("646-se2" "ascii.txt" "standard")))
    (destructuring-bind (cf input font) spec
      (add (format nil "control-~a-~a-~a" cf (pathname-name input) font) input
           (append (font-args font) (list "-C" cf))
           (append (font-render font) (list :control-files (list cf))))))
  (add "control-utf8-upper-standard" "utf8.txt" '("-f" "standard" "-C" "utf8" "-C" "upper")
       '(:font "standard" :control-files ("utf8" "upper")))
  (add "control-iso2022-mnemonic" "iso2022.txt" '("-f" "mnemonic") '(:font "mnemonic"))
  (add "control-iso2022-standard" "iso2022.txt" '("-f" "standard") '(:font "standard"))
  (add "control-dbcs-mnemonic" "dbcs.txt" '("-f" "mnemonic") '(:font "mnemonic"))
  ;; TOIlet font and zipped font fixtures.
  (dolist (font '("tests/fixtures/emboss.tlf" "tests/fixtures/standard-zipped.flf"))
    (dolist (layout *layouts*)
      (dolist (just *justifications*)
        (dolist (dir *directions*)
          (add (format nil "fixture-~a-~a-~a~a" (pathname-name font) (or (first layout) "default")
                       (first just) (first dir))
               "input.txt"
               (append (font-args font) (second layout) (second just) (second dir))
               (append (font-render font) (third layout) (third just) (third dir)))))))
  (setf *cases* (nreverse *cases*)))

(defun run-figlet (args input output)
  (uiop:run-program (list* "figlet" "-d" (namestring (path "fonts/")) args)
                    :input (path (concatenate 'string "tests/inputs/" input))
                    :output output :if-output-exists :supersede
                    :error-output :output))

(defun make-zipped-fixture ()
  (org.shirakumo.zippy:compress-zip (path "fonts/standard.flf")
                                    (path "tests/fixtures/standard-zipped.flf")
                                    :if-exists :supersede))

(defun check-upstream ()
  "Check the binary against the upstream expected outputs, if a checkout
of the FIGlet 2.2.5 sources is given by FIGLET_SOURCE."
  (let ((src (uiop:getenv "FIGLET_SOURCE")))
    (when src
      (let ((src (uiop:ensure-directory-pathname src))
            (checks '((4 "-L") (5 "-R") (6 "-l") (7 "-r") (8 "-c") (9 "-k") (10 "-W") (11 "-o")
                      (13 "-klR") (14 "-kcR" "-f" "slant") (15 "-WrR") (16 "-or" "-f" "big")
                      (21 "-p" "-w250") (22 "-w5") (23 "-kpc" "-fsmall"))))
        (dolist (check checks)
          (destructuring-bind (n &rest args) check
            (let ((out (uiop:run-program (list* "figlet" "-d" (namestring (path "fonts/")) args)
                                         :input (merge-pathnames "tests/input.txt" src)
                                         :output '(:string :stripped nil)))
                  (expected (uiop:read-file-string
                             (merge-pathnames (format nil "tests/res~3,'0d.txt" n) src))))
              (format t "upstream res~3,'0d ~a: ~:[DIFFERS~;matches~]~%" n args
                      (string= out expected)))))))))

(defun main ()
  (ensure-directories-exist (path "tests/golden/"))
  (make-zipped-fixture)
  (check-upstream)
  (build-cases)
  (dolist (old (directory (path "tests/golden/*.out"))) (delete-file old))
  (with-open-file (index (path "tests/golden/cases.sexp") :direction :output
                         :if-exists :supersede :external-format :utf-8)
    (format index ";;;; Generated by tools/make-goldens.lisp from figlet 2.2.5. Do not edit.~%")
    (let ((*print-case* :downcase))
      (dolist (case *cases*)
        (destructuring-bind (name input args render) case
          (run-figlet args input (path (format nil "tests/golden/~a.out" name)))
          (format index "~s~%" (list :name name :input input :figlet-args args :render render))))))
  (format t "~d golden cases written.~%" (length *cases*)))

(main)
