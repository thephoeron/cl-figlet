;;;; render.lisp
;;;;
;;;; The main loop of FIGlet 2.2.5 (line breaking, word wrapping,
;;;; justification, paragraph mode), producing output lines instead of
;;;; writing to stdout.

(in-package #:cl-figlet)

(defun horizontal-smushmode (layout font)
  "FIGlet's smushmode for LAYOUT and FONT. LAYOUT is :default (the font's
own layout), :full-width (-W), :fitting (-k), :smushing (-S, smushing by
the font's rules), :universal (-o, universal smushing), or an integer
taken as FIGlet's -m argument."
  (let ((font-mode (logand (font-full-layout font) 255)))
    (etypecase layout
      ((member :default nil) font-mode)
      ((eql :full-width) 0)
      ((eql :fitting) +sm-kern+)
      ((eql :smushing) (logior +sm-smush+ font-mode))
      ((eql :universal) +sm-smush+)
      (integer (cond ((< layout -1) font-mode)
                     ((= layout 0) +sm-kern+)
                     ((= layout -1) 0)
                     (t (logior (logand layout 63) +sm-smush+)))))))

(defun vertical-mode (vertical-layout font)
  "The vertical mode (:full, :fitting or :smushing) and rules."
  (let* ((full (font-full-layout font))
         (font-rules (logand full (logior +vrule-equal+ +vrule-lowline+ +vrule-hierarchy+
                                          +vrule-hline+ +vrule-supersmush+))))
    (ecase vertical-layout
      ((:full-height :full nil) (values :full 0))
      (:fitting (values :fitting font-rules))
      (:smushing (values :smushing font-rules))
      (:universal (values :smushing 0))
      (:font
       (cond ((logtest full +v-smushing+) (values :smushing font-rules))
             ((logtest full +v-fitting+) (values :fitting font-rules))
             (t (values :full 0)))))))

(defun justify-row (string justification output-width)
  "FIGlet's putstring, without the hardblank substitution: truncate to
OUTPUT-WIDTH - 1 columns and pad on the left for centring or flushing
right."
  (let ((len (length string)) (pad 0))
    (when (> output-width 1)
      (when (> len (1- output-width)) (setf len (1- output-width)))
      (when (plusp justification)
        (loop for i from 1
              while (< (+ (* (- 3 justification) i) len justification -2) output-width)
              do (incf pad))))
    (concatenate '(simple-array character (*))
                 (make-string pad :initial-element #\Space :element-type 'character)
                 (subseq string 0 len))))

(defun substitute-hardblanks (row hardblank)
  "Replace hardblanks by spaces, as FIGlet's putstring does: only a
hardblank in the ASCII range is replaced."
  (if (and hardblank (< (char-code hardblank) 128))
      (substitute #\Space hardblank row)
      row))

(defun normalize-text-source (text state)
  (etypecase text
    (string (make-string-source text))
    (character (make-string-source (string text)))
    (vector (make-byte-source (coerce text '(simple-array (unsigned-byte 8) (*))) state))))

(defun layout-blocks (text &key font (width 80) (justify :auto) (direction :auto)
                                (layout :default) paragraph deutsch control-files)
  "Run FIGlet's main loop over TEXT. Returns the output lines, each a
vector of rows (hardblanks not yet substituted), the font and the
justification used."
  (let* ((font (find-font (or font *default-font*)))
         (output-width (max 1 width))
         (right2left (ecase direction
                       (:auto (plusp (font-print-direction font)))
                       (:left-to-right nil)
                       (:right-to-left t)))
         (justification (ecase justify
                          (:auto (if right2left 2 0))
                          (:left 0) (:center 1) (:right 2)))
         (state (make-state-from-control-files control-files))
         (next (normalize-text-source text state))
         (line (make-line font (horizontal-smushmode layout font) right2left output-width))
         (blocks '())
         (pushback nil)
         (has-pushback nil))
    (labels ((getc ()
               (if has-pushback
                   (progn (setf has-pushback nil) pushback)
                   (funcall next)))
             (ungetc (c) (setf pushback c has-pushback t) c)
             (put-block (rows)
               (push (map 'vector (lambda (r) (justify-row r justification output-width)) rows)
                     blocks))
             (print-line ()
               (put-block (map 'vector #'copy-seq (line-rows line)))
               (clear-line line))
             (split-line ()
               (let* ((input (copy-seq (line-input line)))
                      (n (length input))
                      (gotspace nil) (lastspace (1- n)) (i (1- n)))
                 (loop while (>= i 0)
                       do (when (and (not gotspace) (eql (aref input i) 32))
                            (setf gotspace t lastspace i))
                          (when (and gotspace (not (eql (aref input i) 32)))
                            (return))
                          (decf i))
                 (let ((len1 (1+ i)) (len2 (- n lastspace 1)))
                   (clear-line line)
                   (dotimes (j len1) (add-char line (aref input j)))
                   (print-line)
                   (dotimes (j len2) (add-char line (aref input (+ lastspace 1 j))))))))
      (let ((wordbreakmode 0) (last-was-eol nil))
        (loop for c = (getc)
              while c
              do (block next-char
                   (when (and (= c 10) paragraph (not last-was-eol))
                     (let ((c2 (ungetc (getc))))
                       (setf c (if (ascii-space-code-p c2) 10 32))))
                   (setf last-was-eol (and (ascii-space-code-p c) (/= c 9) (/= c 32)))
                   (when deutsch
                     (cond ((<= 91 c 93) (setf c (aref *deutsch-codes* (- c 91))))
                           ((<= 123 c 126) (setf c (aref *deutsch-codes* (+ (- c 123) 3))))))
                   (setf c (handle-mapping state c))
                   (when (ascii-space-code-p c)
                     (setf c (if (or (= c 9) (= c 32)) 32 10)))
                   (when (or (and (> c 0) (< c 32) (/= c 10)) (= c 127))
                     (return-from next-char))
                   (loop
                     (let ((char-not-added nil))
                       (block attempt
                         (when (= wordbreakmode -1)
                           (cond ((= c 32) (return-from next-char))
                                 ((= c 10) (setf wordbreakmode 0) (return-from next-char)))
                           (setf wordbreakmode 0))
                         (cond
                           ((= c 10)
                            (print-line)
                            (setf wordbreakmode 0))
                           ((add-char line c)
                            (setf wordbreakmode
                                  (if (/= c 32)
                                      (if (>= wordbreakmode 2) 3 1)
                                      (if (> wordbreakmode 0) 2 0))))
                           ((zerop (line-len line))
                            (put-block
                             (map 'vector
                                  (lambda (row)
                                    (if (and right2left (> output-width 1))
                                        (subseq row (max 0 (- (length row) (line-limit line))))
                                        row))
                                  (line-currchar line)))
                            (setf wordbreakmode -1))
                           ((= c 32)
                            (if (= wordbreakmode 2) (split-line) (print-line))
                            (setf wordbreakmode -1))
                           (t
                            (if (>= wordbreakmode 2) (split-line) (print-line))
                            (setf wordbreakmode (if (= wordbreakmode 3) 1 0)
                                  char-not-added t))))
                       (unless char-not-added (return))))))
        (unless (zerop (line-len line))
          (print-line))))
    (values (nreverse blocks) font)))

(defun render-lines (text &rest keys &key font width justify direction layout
                                          (vertical-layout :full) paragraph deutsch control-files)
  "Render TEXT as RENDER does, but return a list of the output rows, each
a string without its newline."
  (declare (ignore font width justify direction layout paragraph deutsch control-files))
  (let ((keys (loop for (k v) on keys by #'cddr
                    unless (eq k :vertical-layout) append (list k v))))
    (multiple-value-bind (blocks font) (apply #'layout-blocks text keys)
      (multiple-value-bind (mode rules) (vertical-mode vertical-layout font)
        (let ((hardblank (font-hardblank font)))
          (map 'list (lambda (row) (substitute-hardblanks row hardblank))
               (combine-blocks blocks mode rules hardblank)))))))

(defun render (text &rest keys &key font width justify direction layout
                                    vertical-layout paragraph deutsch control-files)
  "Render TEXT as FIGlet does, and return the output as a string, each row
ending with a newline. TEXT is a string (each character's code is looked
up in the font) or a vector of octets (decoded as FIGlet decodes its
input: ISO 2022, unless the control files ask for another encoding).

FONT is a font or a font designator (default *DEFAULT-FONT*). WIDTH is
the output width in columns (default 80, as FIGlet's -w). JUSTIFY is
:auto (by the print direction), :left, :center or :right. DIRECTION is
:auto (the font's), :left-to-right or :right-to-left. LAYOUT is the
horizontal layout: :default, :full-width, :fitting, :smushing,
:universal, or an integer as FIGlet's -m. VERTICAL-LAYOUT is :full (the
default, as FIGlet 2.2.5), :font (the font's own vertical layout),
:fitting, :smushing or :universal. PARAGRAPH is FIGlet's -p; DEUTSCH is
-D. CONTROL-FILES is a list of control files or their designators,
applied in order, as FIGlet's -C options."
  (declare (ignore font width justify direction layout vertical-layout
                   paragraph deutsch control-files))
  (with-output-to-string (out nil :element-type 'character)
    (dolist (row (apply #'render-lines text keys))
      (write-string row out)
      (terpri out))))

(defun print-banner (text &rest keys &key (stream *standard-output*) &allow-other-keys)
  "Render TEXT as RENDER does, and write it to STREAM. Returns TEXT."
  (let ((keys (loop for (k v) on keys by #'cddr
                    unless (eq k :stream) append (list k v))))
    (write-string (apply #'render text keys) stream)
    text))
