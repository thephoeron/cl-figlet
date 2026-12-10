;;;; tests/vertical-tests.lisp
;;;;
;;;; Vertical fitting and smushing (opt-in). FIGlet 2.2.5 has none, so
;;;; there is no reference output: these cases are worked by hand from
;;;; figfont.txt's descriptions of the five vertical smushing rules.

(in-package #:cl-figlet-tests)

(defsuite vertical :parent all :documentation "Vertical layout, worked from the spec.")

(defun stack (upper lower mode rules &key (hardblank #\$))
  "Stack the line UPPER (a list of rows) over LOWER by MODE and RULES."
  (coerce (cl-figlet::combine-blocks (list (coerce upper 'vector) (coerce lower 'vector))
                                     mode rules hardblank)
          'list))

(deftest vertical-full (:suite vertical :claim "Full height stacks lines unchanged")
  (expect-equal '("ab" "  " "  " "cd") (stack '("ab" "  ") '("  " "cd") :full 0)))

(deftest vertical-fitting (:suite vertical :claim "Fitting moves a line up until sub-characters touch")
  ;; Blank rows are taken up; the visible rows then rest on each other.
  (expect-equal '("ab" "cd") (stack '("ab" "  ") '("  " "cd") :fitting 0))
  ;; Columns interleave: "a" at column 0 above, "c" at column 1 below.
  (expect-equal '("ac") (stack '("a ") '(" c") :fitting 0))
  ;; Fitting never overlaps two visible sub-characters.
  (expect-equal '("--" "__") (stack '("--") '("__") :fitting 0)))

(deftest vertical-rule-1 (:suite vertical :claim "Rule 1 (256) smushes equal sub-characters, not hardblanks")
  (expect-equal '("--") (stack '("--") '("--") :smushing 256))
  (expect-equal '("$$" "$$") (stack '("$$") '("$$") :smushing 256)))

(deftest vertical-rule-2 (:suite vertical :claim "Rule 2 (512): an underscore is replaced by |/\\[]{}()<>")
  (dolist (c (coerce "|/\\[]{}()<>" 'list))
    (expect-equal (list (string c)) (stack '("_") (list (string c)) :smushing 512))
    (expect-equal (list (string c)) (stack (list (string c)) '("_") :smushing 512))))

(deftest vertical-rule-3 (:suite vertical :claim "Rule 3 (1024): the latter hierarchy class wins")
  (expect-equal '("/") (stack '("|") '("/") :smushing 1024))
  (expect-equal '("{") (stack '("{") '("[") :smushing 1024))
  (expect-equal '(">") (stack '(">") '(")") :smushing 1024)))

(deftest vertical-rule-4 (:suite vertical :claim "Rule 4 (2048): \"-\" and \"_\" stacked either way make \"=\"")
  (expect-equal '("==") (stack '("--") '("__") :smushing 2048))
  (expect-equal '("==") (stack '("__") '("--") :smushing 2048))
  ;; Identical lines are rule 1's, not rule 4's.
  (expect-equal '("--" "--") (stack '("--") '("--") :smushing 2048)))

(deftest vertical-rule-5 (:suite vertical
                          :claim "Rule 5 (4096) supersmushes stacks of \"|\" until anything else would meet")
  ;; Three bars over three bars slide all the way into each other.
  (expect-equal '("|" "|" "|") (stack '("|" "|" "|") '("|" "|" "|") :smushing 4096))
  ;; Other rules allow one step only: one row of overlap.
  (expect-equal '("|" "|" "|" "|" "|") (stack '("|" "|" "|") '("|" "|" "|") :smushing 256))
  ;; A "-" that meets nothing doesn't stop it.
  (expect-equal '("| " "| " "|-")
                (stack '("| " "| " "|-") '("| " "| ") :smushing 4096))
  ;; It stops before a "-" would have to meet an "x" ...
  (expect-equal '("| " "| " "|-" "|x")
                (stack '("| " "| " "|-") '("| " "|x") :smushing 4096))
  ;; ... or a "|".
  (expect-equal '("|" "-" "|" "|" "|")
                (stack '("|" "-" "|") '("|" "|" "|") :smushing 4096)))

(deftest vertical-universal (:suite vertical
                             :claim "With no vertical rules, smushing is universal: the lower line wins")
  (expect-equal '("y") (stack '("x") '("y") :smushing 0))
  (expect-equal '("x") (stack '("x") '("$") :smushing 0))
  (expect-equal '("y") (stack '("$") '("y") :smushing 0)))

(deftest vertical-no-passing (:suite vertical :claim "A line never slides through the line above it")
  (expect-equal '(" " "x" "y" " ") (stack '(" " "x") '("y" " ") :fitting 0))
  ;; Universal smushing goes one row into it, and the lower line wins.
  (expect-equal '(" " "y" " ") (stack '(" " "x") '("y" " ") :smushing 0))
  ;; Supersmushed bars meet, but the lower one doesn't rise past the upper.
  (expect-equal '(" " "|" " ") (stack '(" " "|") '("|" " ") :smushing 4096)))

(deftest vertical-one-step(:suite vertical :claim "Smushing goes one row past touching, and no further")
  (expect-equal '("a " "=b" " c") (stack '("a " "- ") '("_b" " c") :smushing 2048))
  (expect-equal '("a " "- " "_b" " c") (stack '("a " "- ") '("_b" " c") :smushing 256)))

(deftest vertical-default-is-figlet (:suite vertical :trials 50
                                     :claim "By default, output is FIGlet's: no vertical layout")
  (with-factors ((font (one-of '("standard" "big" "small" "slant" "mini")))
                 (text (string-of :alphabet (concatenate 'string *printable* (string #\Newline))
                                  :max-length 20)))
    (expect-equal (render text :font font) (render text :font font :vertical-layout :full)
                  :test #'string=)))

(deftest vertical-never-taller (:suite vertical :trials 100
                                :claim "For two lines: smushing <= fitting <= full height, in rows")
  (with-factors ((font (one-of '("standard" "big" "small" "slant" "mini" "banner" "block")))
                 (a (string-of :alphabet *printable* :min-length 1 :max-length 6))
                 (b (string-of :alphabet *printable* :min-length 1 :max-length 6)))
    (let ((text (format nil "~a~%~a" a b)))
      (flet ((rows (mode) (length (render-lines text :font font :vertical-layout mode))))
        (expect (<= (rows :smushing) (rows :fitting) (rows :full)))))))

(deftest vertical-font-default (:suite vertical :claim ":font uses the font's own vertical layout")
  ;; standard.flf's Full_Layout 24463 includes 16384 (vertical smushing).
  (expect-equal (render (format nil "AB~%CD") :font "standard" :vertical-layout :smushing)
                (render (format nil "AB~%CD") :font "standard" :vertical-layout :font)
                :test #'string=))
