;;;; tests/font-tests.lisp
;;;;
;;;; Parsing fonts and control files.

(in-package #:cl-figlet-tests)

(defsuite fonts :parent all :documentation "Reading fonts and control files.")

(deftest bundled-fonts-complete (:suite fonts
                                 :claim "Every bundled font defines the 102 required characters, the ASCII ones with rows of one width")
  ;; Not the German ones: bubble.flf and digital.flf write them in Latin-1,
  ;; which FIGlet 2.2.5 (and so cl-figlet) reads as invalid UTF-8.
  (dolist (name (list-fonts))
    (let ((font (find-font name)))
      (dolist (code (append (loop for c from 32 to 126 collect c) '(196 214 220 228 246 252 223)))
        (let ((rows (font-glyph font code)))
          (expect-equal (font-height font) (length rows)
                        :description (format nil "~a defines ~d with its height" name code))
          (when (< code 127)
            (expect (every (lambda (r) (= (length r) (length (first rows)))) rows)
                    (format nil "~a's ~d has rows of one width" name code))))))))

(deftest bundled-control-files-load (:suite fonts :claim "Every bundled control file parses")
  (dolist (name (list-control-files))
    (expect (cl-figlet:control-file-p (load-control-file name)) name)))

(deftest header-fields (:suite fonts :claim "Header fields are read as FIGlet reads them")
  (let ((standard (find-font "standard")))
    (expect-equal 6 (font-height standard))
    (expect-equal 15 (font-old-layout standard))
    (expect-equal 24463 (font-full-layout standard))
    (expect-equal 0 (font-print-direction standard))
    (expect-equal #\$ (font-hardblank standard))
    (expect (search "Glenn Chappell" (font-comment standard))))
  (let ((ivrit (find-font "ivrit")))
    (expect-equal 1 (font-print-direction ivrit))))

(deftest full-layout-defaults (:suite fonts
                               :claim "A font without Full_Layout gets it from Old_Layout, by the spec's table")
  (with-factors ((old (one-of '(-1 0 1 2 4 8 16 32 15 31 63))))
    (let ((font (font-from-string (make-test-font '() :old-layout old))))
      (expect-equal (cond ((zerop old) 64) ((minusp old) 0) (t (logior (logand old 31) 128)))
                    (font-full-layout font)))))

(deftest line-endings (:suite fonts :claim "CR, LF and CRLF fonts parse alike")
  (let ((lf (font-from-string (make-test-font '() :newline (string #\Newline))))
        (cr (font-from-string (make-test-font '() :newline (string #\Return))))
        (crlf (font-from-string (make-test-font '() :newline (coerce '(#\Return #\Newline) 'string)))))
    (dolist (code (font-codes lf))
      (expect-equal (font-glyph lf code) (font-glyph cr code) :description "CR")
      (expect-equal (font-glyph lf code) (font-glyph crlf code) :description "CRLF"))))

(deftest code-tagged-characters (:suite fonts :claim "Code tags are read in decimal, octal, hex and negative")
  (let* ((base (make-test-font '()))
         (font (font-from-string
                (concatenate 'string base
                             (format nil "256  decimal~%D@~%D@@~%0400  octal (256 again)~%O@~%O@@~%~
                                         0x1F600 hex~%H@~%H@@~%-5 negative~%N@~%N@@~%~
                                         not a tag~%X@~%X@@~%300 after~%Y@~%Y@@~%")))))
    (expect-equal '("O" "O") (font-glyph font 256) :description "a later tag replaces an earlier one")
    (expect-equal '("H" "H") (font-glyph font #x1F600))
    (expect-equal '("N" "N") (font-glyph font -5))
    (expect-equal nil (font-glyph font 300)
                  :description "reading stops at the first line that isn't a tag")))

(deftest zipped-font-same (:suite fonts :claim "A zipped font reads the same as the font itself")
  (let ((plain (find-font "standard"))
        (zipped (load-font (test-path "fixtures/standard-zipped.flf"))))
    (expect-equal (font-codes plain) (font-codes zipped))
    (dolist (code (font-codes plain))
      (expect-equal (font-glyph plain code) (font-glyph zipped code)))))

(deftest toilet-font (:suite fonts :claim "A TOIlet font is read, with UTF-8 sub-characters")
  (let ((font (load-font (test-path "fixtures/emboss.tlf"))))
    (expect (font-toilet-p font))
    (expect (some (lambda (row) (some (lambda (c) (> (char-code c) 127)) row))
                  (font-glyph font #\A)))))

(deftest bad-fonts-signal (:suite fonts :claim "Malformed fonts and unknown names signal cl-figlet's conditions")
  (expect-signals cl-figlet:font-format-error (load-font (utf8 "not a font")))
  (expect-signals cl-figlet:font-format-error (load-font (utf8 "flf2a$ 1 1")))
  (expect-signals cl-figlet:font-format-error
                  (load-font (utf8 (format nil "flf2a$ 1 1 300 0 0~%"))))
  (expect-signals cl-figlet:font-not-found (load-font "no-such-font-here"))
  (expect-signals cl-figlet:control-file-not-found (load-control-file "no-such-control-file")))

(deftest glyphs-copied-out (:suite fonts :claim "Changing what FONT-GLYPH returns leaves the font alone")
  (let* ((font (find-font "standard"))
         (rows (font-glyph font #\A)))
    (setf (char (first rows) 0) #\Z)
    (expect-equal (rest (font-glyph font #\A)) (rest rows))
    (expect (not (equal (first rows) (first (font-glyph font #\A)))))))

;;; Font directories

(defun call-with-temporary-directory (function)
  "Call FUNCTION with a fresh, empty directory, deleted afterwards."
  (let ((dir (merge-pathnames (format nil "cl-figlet-test-~36r/" (random (expt 36 8) (make-random-state t)))
                              (uiop:temporary-directory))))
    (ensure-directories-exist dir)
    (unwind-protect (funcall function dir)
      (uiop:delete-directory-tree dir :validate t :if-does-not-exist :ignore))))

(defun write-font-file (dir name text)
  (with-open-file (out (merge-pathnames name dir) :direction :output :if-exists :supersede
                                                  :external-format :utf-8 :element-type 'character)
    (write-string text out)))

(deftest search-directories (:suite fonts
                             :claim "Fonts are found in the search directories, in order, and the bundled ones win")
  (call-with-temporary-directory
   (lambda (dir)
     (write-font-file dir "zz-extra.flf" (make-test-font '()))
     (write-font-file dir "standard.flf" (make-test-font '() :height 3))
     (let ((cl-figlet:*font-directories*
             (list (asdf:system-relative-pathname "cl-figlet" "fonts/")
                   (namestring dir)
                   (merge-pathnames "no-such-subdirectory/" dir))))
       (cl-figlet:clear-font-cache)
       (expect-equal 2 (length (cl-figlet:font-search-directories))
                     :description "a missing directory is skipped")
       (expect (member "zz-extra" (list-fonts) :test #'string=))
       (expect-equal 1 (count "standard" (list-fonts) :test #'string=)
                     :description "a name in two directories is listed once")
       (expect-equal 6 (font-height (load-font "standard"))
                     :description "the bundled standard.flf, not the one added after it")
       (expect-equal 2 (font-height (load-font "zz-extra"))))
     (cl-figlet:clear-font-cache))))

(deftest figlet-directories (:suite fonts
                             :claim ":FIGLET stands for $FIGLET_FONTDIR, then C FIGlet's directories that exist")
  (call-with-temporary-directory
   (lambda (dir)
     (let ((missing (merge-pathnames "missing/" dir)))
       (expect-equal (list (truename dir))
                     (mapcar #'truename
                             (cl-figlet::figlet-font-directories
                              :fontdir (namestring dir) :candidates (list missing)))
                     :description "FIGLET_FONTDIR first; a missing candidate dropped")
       (expect-equal '() (cl-figlet::figlet-font-directories :fontdir nil :candidates (list missing)))
       (expect-equal '() (cl-figlet::figlet-font-directories :fontdir "" :candidates '())
                     :description "an empty FIGLET_FONTDIR is ignored")))))

(deftest figlet-marker-resolved-late (:suite fonts
                                      :claim ":FIGLET is resolved each time the directories are searched")
  (let ((cl-figlet:*font-directories* (list :figlet)))
    (expect-equal (mapcar #'truename (cl-figlet::figlet-font-directories))
                  (cl-figlet:font-search-directories))))
