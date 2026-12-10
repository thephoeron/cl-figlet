;;;; tests/support.lisp

(in-package #:cl-figlet-tests)

(defun test-path (relative)
  (asdf:system-relative-pathname "cl-figlet" (concatenate 'string "tests/" relative)))

(defun file-octets (pathname)
  (with-open-file (in pathname :element-type '(unsigned-byte 8))
    (let ((v (make-array (file-length in) :element-type '(unsigned-byte 8))))
      (read-sequence v in)
      v)))

(defun octets (&rest parts)
  "An octet vector of PARTS: strings (as Latin-1), integers and lists of them."
  (let ((out (make-array 0 :element-type '(unsigned-byte 8) :adjustable t :fill-pointer 0)))
    (labels ((add (p)
               (etypecase p
                 (string (loop for c across p do (vector-push-extend (char-code c) out)))
                 (integer (vector-push-extend p out))
                 (list (mapc #'add p)))))
      (mapc #'add parts))
    (coerce out '(simple-array (unsigned-byte 8) (*)))))

(defun utf8 (string) (babel:string-to-octets string :encoding :utf-8))

(defun make-test-font (glyph-rows &key (height 2) (hardblank "$") (old-layout 0) full-layout
                                       (direction 0) (newline (string #\Newline)))
  "A font whose every required character is a one-row-wide box of its own
character, except those given in GLYPH-ROWS, an alist of (char . rows)."
  (with-output-to-string (s)
    (format s "flf2a~a ~d ~d 10 ~d 1 ~d~@[ ~d~]~a" hardblank height (1- height) old-layout
            direction full-layout newline)
    (format s "test font~a" newline)
    (flet ((glyph (rows &optional (mark #\@))
             (loop for (row . more) on rows
                   do (format s "~a~a~@[~a~]~a" row mark (and (not more) mark) newline))))
      (loop for code from 32 to 126
            for ch = (code-char code)
            for given = (cdr (assoc ch glyph-rows))
            do (glyph (or given (make-list height :initial-element
                                           (if (char= ch #\Space) " " (string ch))))
                      (if (char= ch #\@) #\# #\@)))
      (loop repeat 7 do (glyph (make-list height :initial-element "?"))))))

(defun font-from-string (string)
  (load-font (utf8 string)))

(defparameter *printable*
  (coerce (loop for c from 33 to 126 collect (code-char c)) 'string)
  "Printable ASCII, without the space.")

(defparameter *printable-and-space* (concatenate 'string " " *printable*))
