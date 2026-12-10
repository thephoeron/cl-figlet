;;;; tests/layout-tests.lisp
;;;;
;;;; Horizontal layout: the smushing rules, and properties of rendering.

(in-package #:cl-figlet-tests)

(defsuite layout :parent all :documentation "Horizontal layout and rendering.")

(defun smush (lch rch mode &key right2left (hardblank-font "standard"))
  "CL-FIGLET's horizontal smush of LCH and RCH under MODE, both characters
taken as wide enough to smush."
  (let ((line (cl-figlet::make-line (find-font hardblank-font) mode right2left 80)))
    (setf (cl-figlet::line-previouscharwidth line) 2
          (cl-figlet::line-currcharwidth line) 2)
    (cl-figlet::smushem line lch rch)))

(defparameter *sub-characters* (coerce "|/\\[]{}()<>_-=+*#$xY" 'list))

(deftest smush-rules-from-spec (:suite layout :claim "Each horizontal smushing rule does what figfont.txt says")
  (let ((smush 128))
    ;; Rule 1: equal characters, but not hardblanks.
    (expect-equal #\| (smush #\| #\| (+ smush 1)))
    (expect-equal nil (smush #\$ #\$ (+ smush 1)))
    ;; Rule 2: an underscore is replaced.
    (dolist (c (coerce "|/\\[]{}()<>" 'list))
      (expect-equal c (smush #\_ c (+ smush 2)))
      (expect-equal c (smush c #\_ (+ smush 2))))
    ;; Rule 3: the latter class wins.
    (expect-equal #\/ (smush #\| #\/ (+ smush 4)))
    (expect-equal #\< (smush #\( #\< (+ smush 4)))
    (expect-equal #\} (smush #\} #\] (+ smush 4)))
    ;; Rule 4: opposite pairs.
    (expect-equal #\| (smush #\[ #\] (+ smush 8)))
    (expect-equal #\| (smush #\) #\( (+ smush 8)))
    ;; Rule 5: big X, only in the listed orders.
    (expect-equal #\| (smush #\/ #\\ (+ smush 16)))
    (expect-equal #\Y (smush #\\ #\/ (+ smush 16)))
    (expect-equal #\X (smush #\> #\< (+ smush 16)))
    (expect-equal nil (smush #\< #\> (+ smush 16)))
    ;; Rule 6: hardblanks.
    (expect-equal #\$ (smush #\$ #\$ (+ smush 32)))
    ;; Universal smushing: the later character wins, but not a hardblank.
    (expect-equal #\x (smush #\| #\x smush))
    (expect-equal #\| (smush #\| #\$ smush))
    (expect-equal #\| (smush #\| #\x smush :right2left t))
    ;; Fitting never smushes visible characters.
    (expect-equal nil (smush #\| #\| 64))))

(deftest symmetric-rules (:suite layout
                          :claim "Rules 1 to 4 and 6 give the same result for either order of the pair")
  (with-factors ((a *sub-characters*) (b *sub-characters*)
                 (rule (one-of '(1 2 4 8 32))))
    (expect-equal (smush a b (+ 128 rule)) (smush b a (+ 128 rule)))))

(deftest one-line-height (:suite layout :trials 100
                          :claim "Text with no line break, given room, renders as one line of the font's height")
  (with-factors ((font (one-of (list-fonts)))
                 (text (string-of :alphabet *printable-and-space* :min-length 1 :max-length 12))
                 (layout (one-of '(:default :full-width :fitting :smushing :universal))))
    (expect-equal (font-height (find-font font))
                  (length (render-lines text :font font :layout layout :width 2000)))))

(defun glyph-width (font char)
  (length (first (font-glyph font char))))

(deftest full-width-is-sum (:suite layout :trials 100
                            :claim "In full width, a line is as wide as its characters together")
  (with-factors ((font (one-of (list-fonts)))
                 (text (string-of :alphabet *printable* :min-length 1 :max-length 12)))
    (let ((f (find-font font)))
      (expect-equal (reduce #'+ (map 'list (lambda (c) (glyph-width f c)) text))
                    (length (first (render-lines text :font font :layout :full-width
                                                      :width 2000 :justify :left)))))))

(deftest no-layout-wider-than-full (:suite layout :trials 100
                                    :claim "No layout makes a line wider than full width")
  (with-factors ((font (one-of (list-fonts)))
                 (text (string-of :alphabet *printable* :min-length 1 :max-length 12))
                 (layout (one-of '(:default :fitting :smushing :universal))))
    (flet ((width (layout)
             (reduce #'max (render-lines text :font font :layout layout :width 2000 :justify :left)
                     :key #'length)))
      (expect (<= (width layout) (width :full-width))))))

(deftest right-to-left-full-width (:suite layout :trials 100
                                   :claim "Right to left in full width lays the characters out reversed")
  (with-factors ((font (one-of (list-fonts)))
                 (text (string-of :alphabet *printable* :min-length 1 :max-length 10)))
    (expect-equal (render text :font font :layout :full-width :justify :left :width 2000
                               :direction :left-to-right)
                  (render (reverse text) :font font :layout :full-width :justify :left :width 2000
                                         :direction :right-to-left)
                  :test #'string=)))

(deftest rows-fit-width (:suite layout :trials 100
                         :claim "Every output row is narrower than the output width")
  (with-factors ((font (one-of (list-fonts)))
                 (text (string-of :alphabet *printable-and-space* :min-length 0 :max-length 30))
                 (width (integers 2 60))
                 (justify (one-of '(:left :center :right)))
                 (direction (one-of '(:left-to-right :right-to-left))))
    (expect (every (lambda (row) (< (length row) width))
                   (render-lines text :font font :width width :justify justify :direction direction)))))

(deftest string-and-octets-agree (:suite layout :trials 100
                                  :claim "A string and its Latin-1 octets render alike")
  (with-factors ((font (one-of '("standard" "big" "small" "mnemonic" "term")))
                 (text (string-of :alphabet (concatenate 'string *printable-and-space* "ÄÖÜäöüßéñ©")
                                  :max-length 20)))
    (expect-equal (render text :font font)
                  (render (babel:string-to-octets text :encoding :latin-1) :font font)
                  :test #'string=)))

(deftest paragraph-on-one-line (:suite layout :trials 50
                                :claim "Paragraph mode changes nothing for text without newlines")
  (with-factors ((font (one-of '("standard" "small" "mini")))
                 (text (string-of :alphabet *printable-and-space* :max-length 40)))
    (expect-equal (render text :font font) (render text :font font :paragraph t) :test #'string=)))

(deftest control-file-translation (:suite layout :claim "A control file's translations apply, first match per group")
  (let ((cf (load-control-file (utf8 (format nil "t a-c x~%t a Q~%f~%t y Z~%")))))
    ;; a->x (first group, first match), then x is not y, so it stays x.
    (expect-equal (render "x" :font "term") (render "a" :font "term" :control-files (list cf))
                  :test #'string=)
    ;; b->y, then y->Z in the next group.
    (expect-equal (render "Z" :font "term") (render "b" :font "term" :control-files (list cf))
                  :test #'string=)))

(deftest render-arguments-checked (:suite layout :claim "Unknown option values are rejected")
  (expect-signals error (render "x" :justify :sideways))
  (expect-signals error (render "x" :direction :up))
  (expect-signals error (render "x" :vertical-layout :diagonal)))
