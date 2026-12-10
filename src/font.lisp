;;;; font.lisp
;;;;
;;;; Reading FIGfont Version 2 (.flf) and TOIlet (.tlf) fonts, plain or
;;;; zip-compressed, following FIGlet 2.2.5's readfont and readfontchar.

(in-package #:cl-figlet)

(defconstant +maxlen+ 255
  "FIGlet's MAXLEN: the most bytes it reads of one line of a FIGcharacter.")

(defparameter *deutsch-codes* #(196 214 220 228 246 252 223)
  "The seven required German FIGcharacters, in font order: Ä Ö Ü ä ö ü ß.")

(defvar *font-directories*
  (list (asdf:system-relative-pathname "cl-figlet" "fonts/") :figlet)
  "Where fonts and control files named without a directory are looked
for, in order. Each entry is a directory (a pathname, or a native
namestring) or :FIGLET, which stands for C FIGlet's font directories as
they are when a font is looked for: $FIGLET_FONTDIR if it is set, then
the usual install locations that exist (see FONT-SEARCH-DIRECTORIES).
Initially cl-figlet's own fonts, then :FIGLET.")

(defparameter *figlet-unix-directories*
  '("/usr/share/figlet/"                 ; Debian, Ubuntu, Fedora
    "/usr/share/figlet/fonts/"           ; Arch
    "/usr/local/share/figlet/"           ; FIGlet built from source; FreeBSD
    "/usr/local/share/figlet/fonts/"     ; Homebrew on Intel macOS
    "/opt/homebrew/share/figlet/fonts/"  ; Homebrew on Apple silicon
    "/opt/local/share/figlet/")          ; MacPorts (unverified)
  "Where C FIGlet's fonts are usually installed, outside Windows.")

(defun scoop-figlet-directories ()
  "Where Scoop's figlet package would keep its fonts, per user and
global. Unverified: Scoop's figlet is Luke Sampson's Go port, and its
manifest doesn't say where its fonts go."
  (flet ((root (variable default)
           (let ((value (uiop:getenv variable)))
             (if (and value (plusp (length value)))
                 (uiop:parse-native-namestring value :ensure-directory t)
                 default))))
    (list (merge-pathnames "apps/figlet/current/fonts/"
                           (root "SCOOP" (merge-pathnames "scoop/" (user-homedir-pathname))))
          (merge-pathnames "apps/figlet/current/fonts/"
                           (root "SCOOP_GLOBAL" (uiop:parse-native-namestring
                                                 "C:\\ProgramData\\scoop\\" :ensure-directory t))))))

(defun as-directory (designator)
  "DESIGNATOR, a pathname or a native namestring, as a directory pathname."
  (etypecase designator
    (pathname (uiop:ensure-directory-pathname designator))
    (string (uiop:parse-native-namestring designator :ensure-directory t))))

(defun figlet-font-directories (&key (fontdir (uiop:getenv "FIGLET_FONTDIR"))
                                     (candidates (if (uiop:os-windows-p)
                                                     (scoop-figlet-directories)
                                                     *figlet-unix-directories*)))
  "C FIGlet's font directories that exist: FONTDIR (by default
$FIGLET_FONTDIR), then each of CANDIDATES."
  (remove-if-not #'uiop:directory-exists-p
                 (mapcar #'as-directory
                         (append (and fontdir (plusp (length fontdir)) (list fontdir))
                                 candidates))))

(defun font-search-directories ()
  "The directories searched for fonts and control files named without a
directory, in order: *FONT-DIRECTORIES* with :FIGLET expanded, keeping
only directories that exist, and each directory once."
  (let ((result '()))
    (dolist (entry *font-directories*)
      (dolist (dir (if (eq entry :figlet)
                       (figlet-font-directories)
                       (list (as-directory entry))))
        (let ((true (uiop:directory-exists-p dir)))
          (when (and true (not (member true result :test #'equal)))
            (push true result)))))
    (nreverse result)))

(defvar *default-font* "standard"
  "The font RENDER uses when none is given: a font or a font designator.")

(defstruct (font (:constructor %make-font) (:predicate fontp) (:copier nil))
  "A FIGlet font. Its slots are read-only; glyphs are copied out."
  (name nil :read-only t)
  (source nil :read-only t)
  (toilet-p nil :read-only t)
  (hardblank nil :read-only t)
  (height 1 :type (integer 1) :read-only t)
  (baseline 0 :read-only t)
  (max-length 1 :read-only t)
  (old-layout 0 :read-only t)
  (full-layout 0 :read-only t)
  (print-direction 0 :read-only t)
  (comment "" :read-only t)
  (glyphs (make-hash-table) :read-only t))

(defmethod print-object ((font font) stream)
  (print-unreadable-object (font stream :type t)
    (format stream "~a" (or (font-name font) "(unnamed)"))))

(defun font-codes (font)
  "A sorted list of the character codes FONT defines, code 0 (the
\"missing character\" glyph) included when the font defines it."
  (sort (loop for code being the hash-keys of (font-glyphs font) collect code) #'<))

(defun font-glyph (font code)
  "A fresh list of the rows of FONT's FIGcharacter for CODE (an integer or
a character), hardblanks included, or NIL when FONT doesn't define it."
  (let ((rows (gethash (if (characterp code) (char-code code) code) (font-glyphs font))))
    (and rows (map 'list #'copy-seq rows))))

(defun %glyph-rows (font code)
  "The internal rows vector for CODE, falling back on code 0 and then on
an empty glyph, as FIGlet's getletter does."
  (let ((glyphs (font-glyphs font)))
    (or (gethash code glyphs)
        (gethash 0 glyphs)
        (make-array (font-height font) :initial-element ""))))

;;; Header

(defun parse-header-line (line)
  "Parse the header LINE (after the 4-byte magic) as FIGlet's sscanf
\"%*c%c %d %*d %d %d %d %d %d\". Returns a list: hardblank byte, height,
baseline, max length, old layout, comment lines, print direction, full
layout, with NIL for what wasn't read, and the count sscanf returns."
  (let ((i 0) (n (length line)) (results '()) (count 0) (failed nil))
    (labels ((peek () (and (< i n) (aref line i)))
             (one-char ()
               (if (< i n) (prog1 (aref line i) (incf i)) (setf failed t)))
             (int ()
               (loop while (ascii-space-code-p (peek)) do (incf i))
               (let ((start i) (sign 1) (acc 0) (digits 0))
                 (case (peek)
                   (#.(char-code #\-) (setf sign -1) (incf i))
                   (#.(char-code #\+) (incf i)))
                 (loop for c = (peek)
                       for d = (and c (digit-char-p (code-char c)))
                       while d
                       do (setf acc (+ (* acc 10) d)) (incf digits) (incf i))
                 (if (plusp digits)
                     (* sign acc)
                     (progn (setf i start failed t) nil)))))
      (one-char)                        ; %*c, the "a" of "flf2a"
      (unless failed
        (let ((hb (one-char)))
          (unless failed (push hb results) (incf count))))
      (loop for spec in '(:height :baseline :maxlen :old :cmt :dir :full)
            until failed
            do (let ((v (int)))
                 (unless failed
                   (push v results)
                   (unless (eq spec :baseline) (incf count)))))
      (let ((values (nreverse results)))
        (values (append values (make-list (- 8 (length values)) :initial-element nil))
                count)))))

(defun default-full-layout (old)
  "Full_Layout implied by Old_Layout when a font has none (FIGlet's rule)."
  (cond ((zerop old) 64)
        ((minusp old) 0)
        (t (logior (logand old 31) 128))))

;;; Glyph rows

(defun ascii-space-char-p (ch)
  (ascii-space-code-p (char-code ch)))

(defun strip-row (string)
  "Remove trailing whitespace, then every trailing copy of the endmark, as
FIGlet's readfontchar does."
  (let ((k (1- (length string))))
    (loop while (and (>= k 0) (ascii-space-char-p (char string k))) do (decf k))
    (when (>= k 0)
      (let ((endmark (char string k)))
        (loop while (and (>= k 0) (char= (char string k) endmark)) do (decf k))))
    (subseq string 0 (1+ k))))

;;; FIGlet 2.2.5, built with TLF_FONTS, decodes every row of every font
;;; as UTF-8 into one buffer that persists between rows (a local array
;;; that the next call finds as it was left), and on invalid UTF-8 it
;;; stops decoding without terminating the string. So an invalid row (a
;;; Latin-1 byte in an old .flf font, say) shows whatever its valid
;;; prefix overwrote of the previous row, which is then stripped again.
;;; cl-figlet models that buffer, so that such fonts render as FIGlet
;;; 2.2.5 renders them.

(defun utf8-decode-into (octets buffer)
  "Decode OCTETS (a line, implicitly NUL-terminated) into the code BUFFER
as FIGlet's utf8_to_wchar with no flags: on success, write the codes and
a terminating 0; on an error, stop, leaving the codes decoded so far."
  (let ((i 0) (n (length octets)) (out 0))
    (flet ((emit (code) (setf (aref buffer out) code) (incf out)))
      (loop
        (let ((b (if (< i n) (aref octets i) 0)))
          (when (member b '(#xC0 #xC1 #xF5 #xFF)) (return))
          (multiple-value-bind (len high)
              (cond ((zerop (logand b #x80)) (values 1 b))
                    ((= (logand b #xE0) #xC0) (values 2 (logand b #x1F)))
                    ((= (logand b #xF0) #xE0) (values 3 (logand b #x0F)))
                    ((= (logand b #xF8) #xF0) (values 4 (logand b #x07)))
                    ((= (logand b #xFC) #xF8) (values 5 (logand b #x03)))
                    ((= (logand b #xFE) #xFC) (values 6 (logand b #x01)))
                    (t (values nil nil)))
            (unless len (return))
            (let ((code high))
              (loop for j from 1 below len
                    for c = (if (< (+ i j) n) (aref octets (+ i j)) 0)
                    do (unless (= (logand c #xC0) #x80) (return-from utf8-decode-into))
                       (setf code (logior (ash code 6) (logand c #x3F))))
              (when (>= out +maxlen+) (return))
              (emit code)
              (when (or (zerop code) (<= #xD800 code #xDFFF)) (return))
              (incf i len))))))))

(defun buffer-string (buffer)
  (let ((end (or (position 0 buffer) (length buffer))))
    (map '(simple-array character (*)) #'code-char (subseq buffer 0 end))))

(defun read-glyph (r height buffer)
  (let ((rows (make-array height)))
    (dotimes (row height rows)
      (let ((line (or (read-line-octets r +maxlen+)
                      (make-array 0 :element-type '(unsigned-byte 8)))))
        (utf8-decode-into line buffer)
        (let ((stripped (strip-row (buffer-string buffer))))
          (setf (aref buffer (length stripped)) 0)
          (setf (aref rows row) (coerce stripped '(simple-array character (*)))))))))

;;; Parsing a whole font

(defun zip-octets-p (octets)
  (and (>= (length octets) 4)
       (= (aref octets 0) #x50) (= (aref octets 1) #x4B)
       (= (aref octets 2) 3) (= (aref octets 3) 4)))

(defun unzip-first-entry (octets source)
  "The decompressed bytes of the first entry of the zip archive OCTETS, as
FIGlet reads only the first entry of a zipped font."
  (handler-case
      (org.shirakumo.zippy:with-zip-file (zip (coerce octets '(simple-array (unsigned-byte 8) (*))))
        (let ((entries (org.shirakumo.zippy:entries zip)))
          (when (zerop (length entries))
            (error 'font-format-error :source source :message "the zip archive is empty"))
          (org.shirakumo.zippy:entry-to-vector (aref entries 0))))
    (figlet-error (e) (error e))
    (error (e)
      (error 'font-format-error :source source
                                :message (format nil "the zip archive can't be read: ~a" e)))))

(defun parse-font (octets &key name source)
  "Parse the font in OCTETS (a FIGfont or TOIlet font, possibly zipped)."
  (when (zip-octets-p octets)
    (setf octets (unzip-first-entry octets source)))
  (let* ((r (make-byte-reader octets))
         (magic (let ((m (make-array 4 :element-type '(unsigned-byte 8) :initial-element 0)))
                  (dotimes (i 4 m) (setf (aref m i) (or (rgetc r) 0)))))
         (magic-string (map 'string #'code-char magic))
         (line (or (read-line-octets r +maxlen+)
                   (make-array 0 :element-type '(unsigned-byte 8)))))
    (when (and (plusp (length line)) (/= (aref line (1- (length line))) 10))
      (skip-to-eol r))
    (multiple-value-bind (fields count) (parse-header-line line)
      (destructuring-bind (hardblank height baseline maxlen old cmt dir full) fields
        (unless (and (member magic-string '("flf2" "tlf2") :test #'string=) (>= count 5))
          (error 'font-format-error :source source :message "not a FIGlet 2 font file"))
        (when (> maxlen +maxlen+)
          (error 'font-format-error :source source :message "character is too wide"))
        (let* ((comment (with-output-to-string (out nil :element-type 'character)
                          (dotimes (i cmt)
                            (let ((l (read-line-octets r most-positive-fixnum)))
                              (when (null l)
                                ;; skiptoeol on a last line with no newline
                                (return))
                              (write-string (octets-to-string* (remove 10 l)) out)
                              (terpri out)))))
               (height (max 1 height))
               (maxlen (+ (max 1 maxlen) 100))
               (dir (if (>= count 6) dir 0))
               (full (if (>= count 7) full (default-full-layout old)))
               (glyphs (make-hash-table))
               (buffer (make-array (1+ +maxlen+) :initial-element 0)))
          (loop for code from 32 to 126
                do (setf (gethash code glyphs) (read-glyph r height buffer)))
          (loop for code across *deutsch-codes*
                do (setf (gethash code glyphs) (read-glyph r height buffer)))
          (loop for tag = (read-line-octets r (1+ maxlen))
                for code = (and tag (parse-c-long tag))
                while code
                do (setf (gethash code glyphs) (read-glyph r height buffer)))
          (%make-font :name name :source source
                      :toilet-p (string= magic-string "tlf2")
                      ;; FIGlet compares the hardblank as a signed char,
                      ;; so a byte above 127 never matches anything.
                      :hardblank (and (< hardblank 128) (code-char hardblank))
                      :height height :baseline baseline :max-length (- maxlen 100)
                      :old-layout old :full-layout full :print-direction dir
                      :comment comment :glyphs glyphs))))))

;;; Finding and loading fonts

(defun read-file-octets (pathname)
  (with-open-file (in pathname :element-type '(unsigned-byte 8))
    (let ((v (make-array (file-length in) :element-type '(unsigned-byte 8))))
      (read-sequence v in)
      v)))

(defun read-stream-octets (stream)
  (if (subtypep (stream-element-type stream) 'character)
      (babel:string-to-octets
       (with-output-to-string (out nil :element-type 'character)
         (loop for line = (read-line stream nil)
               while line do (write-line line out)))
       :encoding :utf-8)
      (let ((buf (make-array 0 :element-type '(unsigned-byte 8) :adjustable t :fill-pointer 0)))
        (loop for b = (read-byte stream nil)
              while b do (vector-push-extend b buf))
        (coerce buf '(simple-array (unsigned-byte 8) (*))))))

(defun find-font-file (name types)
  "Find a file for NAME, trying each of TYPES: first in each of
FONT-SEARCH-DIRECTORIES (when NAME has no directory), then NAME itself, as
FIGlet's FIGopen does."
  (let* ((path (pathname name))
         (has-dir (pathname-directory path)))
    (dolist (type types)
      (unless has-dir
        (dolist (dir (font-search-directories))
          (let ((candidate (merge-pathnames (concatenate 'string (file-namestring path) "." type)
                                            dir)))
            (when (probe-file candidate) (return-from find-font-file candidate)))))
      (let ((candidate (concatenate 'string (namestring path) "." type)))
        (when (probe-file candidate) (return-from find-font-file (pathname candidate)))))
    nil))

(defun strip-suffix (name suffixes)
  (dolist (s suffixes name)
    (let ((n (length name)) (k (length s)))
      (when (and (> n k) (string-equal s name :start2 (- n k)))
        (return (subseq name 0 (- n k)))))))

(defvar *font-cache* (make-hash-table :test 'equal)
  "Fonts loaded by name, so that each is parsed once.")

(defun clear-font-cache ()
  "Forget the fonts loaded by name, so the next use reads them again."
  (clrhash *font-cache*)
  nil)

(defun load-font (source &key name)
  "Load a font from SOURCE: a pathname, an octet vector, a stream, or a
string. A string that names an existing file is read as that file;
otherwise it is a font name, looked up in FONT-SEARCH-DIRECTORIES with the
suffix .flf, then .tlf, as FIGlet does. Zip-compressed fonts are read
through their first entry. NAME, if given, names the font."
  (etypecase source
    (pathname
     (parse-font (read-file-octets source)
                 :name (or name (pathname-name source)) :source source))
    (string
     (let ((path (and (not (zerop (length source)))
                      (pathname-name (pathname source))
                      (probe-file source))))
       (if (and path (pathname-name path))
           (load-font path :name name)
           (let* ((base (strip-suffix source '(".flf" ".tlf")))
                  (file (find-font-file base '("flf" "tlf"))))
             (unless file (error 'font-not-found :name source))
             (parse-font (read-file-octets file)
                         :name (or name (file-namestring base)) :source file)))))
    (stream (parse-font (read-stream-octets source) :name name :source source))
    (vector (parse-font (coerce source '(simple-array (unsigned-byte 8) (*)))
                        :name name :source :octets))))

(defun find-font (designator)
  "Resolve DESIGNATOR to a font: a font is returned as it is; a symbol or
string names a font, loaded once and cached; a pathname is loaded."
  (etypecase designator
    (font designator)
    (pathname (load-font designator))
    (symbol (find-font (string-downcase (symbol-name designator))))
    (string
     (or (gethash designator *font-cache*)
         (setf (gethash designator *font-cache*) (load-font designator))))))

(defun list-files-of-type (type)
  (let ((names '()))
    (dolist (dir (font-search-directories))
      (dolist (path (directory (merge-pathnames (make-pathname :name :wild :type type) dir)))
        (pushnew (pathname-name path) names :test #'string=)))
    (sort names #'string<)))

(defun list-fonts ()
  "The names of the fonts in FONT-SEARCH-DIRECTORIES, sorted."
  (sort (union (list-files-of-type "flf") (list-files-of-type "tlf") :test #'string=)
        #'string<))
