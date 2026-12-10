;;;; bytes.lisp
;;;;
;;;; Byte-level reading of font and control-file data, with the same
;;;; behaviour as FIGlet 2.2.5's Zgetc/Zungetc, myfgets, skiptoeol,
;;;; skipws and readnum, so that malformed files parse the same way.

(in-package #:cl-figlet)

(deftype octets () '(vector (unsigned-byte 8)))

(defstruct (byte-reader (:constructor make-byte-reader (octets &aux (end (length octets)))))
  (octets #() :type octets :read-only t)
  (pos 0 :type fixnum)
  (end 0 :type fixnum :read-only t))

(declaim (inline rgetc))
(defun rgetc (r)
  "The next byte of R, or NIL at the end."
  (let ((pos (byte-reader-pos r)))
    (when (< pos (byte-reader-end r))
      (setf (byte-reader-pos r) (1+ pos))
      (aref (byte-reader-octets r) pos))))

(defun rungetc (r byte)
  "Push BYTE back onto R. Pushing back NIL (the end) does nothing, as in C."
  (when byte
    (decf (byte-reader-pos r)))
  byte)

(defun read-line-octets (r maxlen)
  "Read a line of at most MAXLEN bytes from R, as FIGlet's myfgets does.
A CR, LF or CRLF ends a line, and is returned as one LF. Returns the bytes
read, or NIL when the end of the data was reached, even in mid-line,
since myfgets returns NULL then. When MAXLEN bytes have been stored, the
byte read after them is lost, as in myfgets."
  (let ((line (make-array 16 :element-type '(unsigned-byte 8) :adjustable t :fill-pointer 0))
        (c nil))
    (loop
      (setf c (rgetc r))
      (when (or (null c) (<= maxlen 0))
        (return))
      (vector-push-extend c line)
      (decf maxlen)
      (cond ((= c 10) (return))
            ((= c 13)
             (let ((next (rgetc r)))
               (when (and next (/= next 10))
                 (rungetc r next)))
             (setf (aref line (1- (fill-pointer line))) 10)
             (return))))
    (if (null c) nil line)))

(defun skip-to-eol (r)
  "Skip past the end of the current line, as FIGlet's skiptoeol does."
  (loop for c = (rgetc r)
        while c
        do (cond ((= c 10) (return))
                 ((= c 13)
                  (let ((next (rgetc r)))
                    (when (and next (/= next 10))
                      (rungetc r next)))
                  (return)))))

(declaim (inline ascii-space-code-p))
(defun ascii-space-code-p (code)
  "True for the codes C's isspace accepts in the C locale."
  (and code (or (= code 32) (<= 9 code 13))))

(defun skip-ws (r)
  (loop for c = (rgetc r)
        while (ascii-space-code-p c)
        finally (rungetc r c)))

(defun read-num (r)
  "Read a number as FIGlet's readnum does: skip whitespace, accept a
leading minus sign, a 0 prefix for octal and 0x or 0X for hexadecimal.
Like readnum, it accepts any of 0-9 and A-F as a digit whatever the base."
  (let ((acc 0) (sign 1) (base 10) c)
    (skip-ws r)
    (setf c (rgetc r))
    (if (eql c (char-code #\-))
        (setf sign -1)
        (rungetc r c))
    (setf c (rgetc r))
    (cond ((eql c (char-code #\0))
           (setf c (rgetc r))
           (if (or (eql c (char-code #\x)) (eql c (char-code #\X)))
               (setf base 16)
               (progn (setf base 8) (rungetc r c))))
          (t (setf base 10) (rungetc r c)))
    (loop
      (setf c (rgetc r))
      (unless c (return))
      (let ((digit (digit-char-p (char-upcase (code-char c)) 16)))
        (unless digit
          (rungetc r c)
          (return))
        (setf acc (+ (* acc base) digit))))
    (* acc sign)))

(defun octets-to-string* (octets)
  "Decode OCTETS as UTF-8, as FIGlet built with TLF_FONTS decodes every
font line. Where the bytes aren't valid UTF-8, FIGlet's behaviour is
undefined; cl-figlet decodes such a line as Latin-1 instead."
  (let ((nul (position 0 octets)))
    (when nul (setf octets (subseq octets 0 nul))))
  (handler-case (babel:octets-to-string octets :encoding :utf-8 :errorp t)
    (error ()
      (babel:octets-to-string octets :encoding :latin-1))))

(defun parse-c-long (octets)
  "Parse the start of OCTETS as C's sscanf \"%li\" does (strtol, base 0).
Returns the integer, or NIL when no number starts the line."
  (let ((i 0) (n (length octets)) (sign 1) (base 10) (acc 0) (digits 0))
    (flet ((peek () (and (< i n) (aref octets i))))
      (loop while (ascii-space-code-p (peek)) do (incf i))
      (case (peek)
        (#.(char-code #\-) (setf sign -1) (incf i))
        (#.(char-code #\+) (incf i)))
      (cond ((and (eql (peek) (char-code #\0))
                  (< (1+ i) n)
                  (member (aref octets (1+ i)) '(#.(char-code #\x) #.(char-code #\X)))
                  (< (+ i 2) n)
                  (digit-char-p (code-char (aref octets (+ i 2))) 16))
             (setf base 16) (incf i 2))
            ((eql (peek) (char-code #\0))
             (setf base 8)))
      (loop for c = (peek)
            for d = (and c (digit-char-p (code-char c) base))
            while d
            do (setf acc (+ (* acc base) d)) (incf digits) (incf i))
      (if (plusp digits) (* sign acc) nil))))
