;;;; tools/doc-examples.lisp
;;;;
;;;; Run every example in docs/ and print what it writes and returns, so the
;;;; results shown in the docs are the library's own. Run from the
;;;; repository root:
;;;;
;;;;   sbcl --non-interactive --load tools/doc-examples.lisp                ; print them
;;;;   WRITE_DOCS=1 sbcl --non-interactive --load tools/doc-examples.lisp   ; fill docs/
;;;;
;;;; Each example is a group of forms read from a string, evaluated in
;;;; order in CL-USER, with *DEFAULT-PATHNAME-DEFAULTS* at the repository
;;;; root. A form's output is printed as it is, and its values after "=>".

(require :asdf)
(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(funcall (intern "QUICKLOAD" "QL") "cl-figlet" :silent t)

(defpackage #:cl-figlet-doc-examples (:use #:cl))
(in-package #:cl-figlet-doc-examples)

(defparameter *examples*
  '(;; rendering.md
    ("render"
     "(cl-figlet:render \"Hi!\")")
    ("render-keys"
     "(cl-figlet:render \"Lisp\" :font \"slant\" :layout :fitting)")
    ("render-width"
     "(cl-figlet:render \"Hello there\" :font \"small\" :width 30 :justify :center)")
    ("render-octets"
     "(cl-figlet:render (babel:string-to-octets \"Grüße\" :encoding :utf-8)
                  :control-files '(\"utf8\"))")
    ("render-lines"
     "(cl-figlet:render-lines \"ok\" :font \"mini\")")
    ("print-banner"
     "(cl-figlet:print-banner \"cl\" :font \"small\")")
    ("print-banner-stream"
     "(with-output-to-string (s)
  (cl-figlet:print-banner \"ok\" :font \"mini\" :stream s))")
    ;; layout.md
    ("layout-modes"
     "(dolist (layout '(:full-width :fitting :smushing :universal))
  (format t \"~s~%~a\" layout (cl-figlet:render \"/\\\\\" :font \"standard\" :layout layout)))")
    ("layout-m"
     "(string= (cl-figlet:render \"AB\" :layout 0)
         (cl-figlet:render \"AB\" :layout :fitting))")
    ("direction"
     "(cl-figlet:render \"abc\" :font \"small\" :direction :right-to-left :width 40)")
    ("vertical"
     "(cl-figlet:render (format nil \"AB~%CD\") :vertical-layout :font)")
    ("vertical-fitting"
     "(cl-figlet:render-lines (format nil \"o~%o\") :font \"mini\" :vertical-layout :fitting)")
    ("paragraph"
     "(cl-figlet:render (format nil \"one~%two\") :font \"mini\" :paragraph t)")
    ("deutsch"
     "(cl-figlet:render \"[]\" :font \"small\" :deutsch t)")
    ;; fonts.md
    ("list-fonts"
     "(cl-figlet:list-fonts)")
    ("find-font"
     "(cl-figlet:find-font \"slant\")"
     "(eq (cl-figlet:find-font \"slant\") (cl-figlet:find-font :slant))")
    ("load-font"
     "(cl-figlet:load-font #p\"fonts/big.flf\")"
     "(cl-figlet:load-font \"tests/fixtures/emboss.tlf\")"
     "(cl-figlet:load-font #p\"tests/fixtures/standard-zipped.flf\" :name \"zipped\")")
    ("load-font-octets"
     "(cl-figlet:load-font (babel:string-to-octets
                       (format nil \"flf2a$ 1 1 1 0 0~%~{~a@@~%~}\"
                               (make-list 102 :initial-element \"#\"))
                       :encoding :latin-1))")
    ("clear-font-cache"
     "(cl-figlet:clear-font-cache)")
    ("font-directories"
     "(mapcar (lambda (entry)
          (if (pathnamep entry)
              (enough-namestring entry (asdf:system-source-directory \"cl-figlet\"))
              entry))
        cl-figlet:*font-directories*)")
    ("font-search-directories"
     "(mapcar (lambda (dir) (enough-namestring dir (asdf:system-source-directory \"cl-figlet\")))
        (cl-figlet:font-search-directories))")
    ("default-font"
     "cl-figlet:*default-font*"
     "(let ((cl-figlet:*default-font* \"mini\")) (cl-figlet:render \"x\"))")
    ("font-readers"
     "(let ((font (cl-figlet:find-font \"standard\")))
  (list (cl-figlet:font-name font) (cl-figlet:font-toilet-p font)
        (cl-figlet:font-hardblank font) (cl-figlet:font-height font)
        (cl-figlet:font-baseline font) (cl-figlet:font-max-length font)
        (cl-figlet:font-old-layout font) (cl-figlet:font-full-layout font)
        (cl-figlet:font-print-direction font)))"
     "(enough-namestring (cl-figlet:font-source (cl-figlet:find-font \"standard\"))
                   (asdf:system-source-directory \"cl-figlet\"))"
     "(cl-figlet:fontp (cl-figlet:find-font \"standard\"))")
    ("font-comment"
     "(cl-figlet:font-comment (cl-figlet:find-font \"mini\"))")
    ("font-codes"
     "(length (cl-figlet:font-codes (cl-figlet:find-font \"standard\")))"
     "(subseq (cl-figlet:font-codes (cl-figlet:find-font \"standard\")) 0 8)"
     "(last (cl-figlet:font-codes (cl-figlet:find-font \"standard\")) 3)")
    ("font-glyph"
     "(cl-figlet:font-glyph (cl-figlet:find-font \"standard\") #\\A)"
     "(cl-figlet:font-glyph (cl-figlet:find-font \"standard\") 9731)")
    ;; control-files.md
    ("list-control-files"
     "(cl-figlet:list-control-files)")
    ("load-control-file"
     "(cl-figlet:load-control-file \"upper\")"
     "(cl-figlet:control-file-name (cl-figlet:load-control-file \"upper\"))"
     "(cl-figlet:control-file-p (cl-figlet:load-control-file \"upper\"))")
    ("control-file-use"
     "(cl-figlet:render \"abc\" :font \"small\" :control-files '(\"upper\"))")
    ("control-file-own"
     "(let ((swap (cl-figlet:load-control-file
             (babel:string-to-octets (format nil \"t a b~%t b a~%\") :encoding :latin-1)
             :name \"swap\")))
  (cl-figlet:render \"ab\" :font \"small\" :control-files (list swap)))")
    ;; conditions.md
    ("conditions"
     "(handler-case (cl-figlet:load-font \"no-such-font\")
  (cl-figlet:font-not-found (e) (cl-figlet:font-not-found-name e)))"
     "(handler-case (cl-figlet:load-font (babel:string-to-octets \"not a font\" :encoding :latin-1))
  (cl-figlet:font-format-error (e) (list (cl-figlet:font-format-error-source e) (princ-to-string e))))"
     "(handler-case (cl-figlet:load-control-file \"no-such-file\")
  (cl-figlet:control-file-not-found (e) (cl-figlet:control-file-not-found-name e)))"
     "(subtypep 'cl-figlet:font-not-found 'cl-figlet:figlet-error)")))

(defun run-forms (forms)
  "Evaluate the FORMS (strings) in order. Returns a list of segments, each
(:lisp lines), (:output text) or (:string text): what was written and the
values, the way a REPL shows them."
  (let ((*package* (find-package "CL-USER"))
        (*default-pathname-defaults* (truename "./"))
        (*print-pretty* t) (*print-right-margin* 80)
        (segments '()) (lisp '()))
    (flet ((flush ()
             (when lisp (push (list :lisp (reverse lisp)) segments) (setf lisp '()))))
      (dolist (text forms)
        (push text lisp)
        (let* ((output (make-string-output-stream))
               (values (let ((*standard-output* output))
                         (multiple-value-list (eval (read-from-string text)))))
               (written (get-output-stream-string output)))
          (when (plusp (length written))
            (flush)
            (push (list :output written) segments))
          (if (and (= (length values) 1) (stringp (first values))
                   (find #\Newline (first values)))
              (progn
                (push "=> the string:" lisp)
                (flush)
                (push (list :string (first values)) segments))
              (push (format nil "=> ~{~s~^, ~}" values) lisp))))
      (flush))
    (nreverse segments)))

(defun fence (stream language text)
  (format stream "```~a~%~a~:[~%~;~]```~%" language text
          (and (plusp (length text)) (char= (char text (1- (length text))) #\Newline))))

(defun example-markdown (name)
  (let ((example (assoc name *examples* :test #'string=)))
    (unless example (error "No example named ~s." name))
    (with-output-to-string (s)
      (dolist (segment (run-forms (rest example)))
        (destructuring-bind (kind content) segment
          (ecase kind
            (:lisp (fence s "lisp" (format nil "~{~a~^~%~}" content)))
            ((:output :string) (fence s "text" content))))))))

;;; showcase.md: each bundled font renders its own name.

(setf *examples*
      (append *examples*
              (loop for font in (cl-figlet:list-fonts)
                    collect (list (format nil "showcase-~a" font)
                                  (format nil "(cl-figlet:render ~s :font ~s)" font font)))))

(defun rule-names (full names)
  (loop for (bit . name) in names when (logtest full bit) collect name))

(defun axis-description (full mode-bits rules axis-full axis-fit)
  "Describe one axis of a Full_Layout value."
  (destructuring-bind (fit-bit smush-bit) mode-bits
    (let ((rules (rule-names full rules)))
      (cond ((logtest full smush-bit)
             (if rules
                 (format nil "smushing by ~{~a~#[~; and ~:;, ~]~}" rules)
                 "universal smushing"))
            ((logtest full fit-bit) axis-fit)
            (t axis-full)))))

(defun font-note (name)
  "A sentence on the font NAME's height, direction and default layouts,
from its header."
  (let* ((font (cl-figlet:find-font name))
         (full (cl-figlet:font-full-layout font)))
    (format nil "~:[FIGfont~;TOIlet font~], ~d row~:p high, ~:[left to right~;right to left~]. ~
                 Horizontal layout: ~a. Vertical layout (with ~
                 `:vertical-layout :font`): ~a.~%~%~
                 The font's first comment line: \"~a\"~%"
            (cl-figlet:font-toilet-p font)
            (cl-figlet:font-height font)
            (plusp (cl-figlet:font-print-direction font))
            (axis-description full '(64 128)
                              '((1 . "equal character") (2 . "underscore") (4 . "hierarchy")
                                (8 . "opposite pair") (16 . "big X") (32 . "hardblank"))
                              "full width" "fitting")
            (axis-description full '(8192 16384)
                              '((256 . "equal character") (512 . "underscore")
                                (1024 . "hierarchy") (2048 . "horizontal line")
                                (4096 . "vertical line supersmushing"))
                              "full height" "fitting")
            (let ((comment (cl-figlet:font-comment font)))
              (string-trim " " (subseq comment 0 (position #\Newline comment)))))))

(defparameter *regions*
  (list (list "<!-- example: " "<!-- end example -->" #'example-markdown)
        (list "<!-- font-note: " "<!-- end font-note -->" #'font-note))
  "Each kind of generated region: its start, its end, and the function of
its name that makes its contents.")

(defun fill-page (pathname)
  "Replace each generated region of the Markdown page at PATHNAME."
  (let* ((text (uiop:read-file-string pathname :external-format :utf-8))
         (out (make-string-output-stream))
         (pos 0))
    (loop
      (let ((next nil) (open nil))
        (dolist (region *regions*)
          (let ((at (search (first region) text :start2 pos)))
            (when (and at (or (null open) (< at open)))
              (setf open at next region))))
        (unless open (write-string text out :start pos) (return))
        (destructuring-bind (start end maker) next
          (let* ((name-end (search " -->" text :start2 open))
                 (name (subseq text (+ open (length start)) name-end))
                 (close (or (search end text :start2 name-end)
                            (error "~a in ~a has no end marker." name pathname))))
            (write-string text out :start pos :end (+ name-end 4))
            (format out "~%~a" (funcall maker name))
            (write-string end out)
            (setf pos (+ close (length end)))))))
    (with-open-file (f pathname :direction :output :if-exists :supersede
                                :external-format :utf-8 :element-type 'character)
      (write-string (get-output-stream-string out) f))))

(if (uiop:getenv "WRITE_DOCS")
    (dolist (page (directory (merge-pathnames "docs/*.md" (truename "./"))))
      (fill-page page)
      (format t "~a~%" (enough-namestring page (truename "./"))))
    (dolist (example *examples*)
      (format t "~&######## ~a~%~a" (first example) (example-markdown (first example)))))
