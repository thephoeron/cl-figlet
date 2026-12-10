;;;; layout.lisp
;;;;
;;;; Horizontal layout: a port of FIGlet 2.2.5's smushem, smushamt and
;;;; addchar. A C string's terminating NUL is modelled by reading NIL past
;;;; the end of a row, and writing NIL truncates the row.

(in-package #:cl-figlet)

(defconstant +sm-equal+ 1)
(defconstant +sm-lowline+ 2)
(defconstant +sm-hierarchy+ 4)
(defconstant +sm-pair+ 8)
(defconstant +sm-bigx+ 16)
(defconstant +sm-hardblank+ 32)
(defconstant +sm-kern+ 64)
(defconstant +sm-smush+ 128)

(defstruct (line (:constructor %make-line))
  (font nil :read-only t)
  (height 1 :type fixnum :read-only t)
  (hardblank nil :read-only t)
  (smushmode 0 :type fixnum :read-only t)
  (right2left nil :read-only t)
  (limit 79 :type fixnum :read-only t)       ; outlinelenlimit
  (input-limit 420 :type fixnum :read-only t) ; inchrlinelenlimit
  rows                                       ; vector of adjustable strings
  (len 0 :type fixnum)                       ; outlinelen
  (input (make-array 16 :adjustable t :fill-pointer 0))
  (currchar #() :type simple-vector)
  (currcharwidth 0 :type fixnum)
  (previouscharwidth 0 :type fixnum))

(defun make-row ()
  (make-array 16 :element-type 'character :adjustable t :fill-pointer 0))

(defun make-line (font smushmode right2left output-width)
  (let* ((height (font-height font))
         (rows (make-array height)))
    (dotimes (i height) (setf (aref rows i) (make-row)))
    (%make-line :font font :height height :hardblank (font-hardblank font)
                :smushmode smushmode :right2left right2left
                :limit (1- output-width) :input-limit (+ (* output-width 4) 100)
                :rows rows)))

(defun clear-line (line)
  (loop for row across (line-rows line) do (setf (fill-pointer row) 0))
  (setf (line-len line) 0
        (fill-pointer (line-input line)) 0))

(declaim (inline sref))
(defun sref (string index)
  "STRING's character at INDEX, or NIL (C's NUL) at or past its end."
  (and (< -1 index (length string)) (char string index)))

(defun sset (row index ch)
  "Store CH at INDEX of the adjustable ROW, as a C store into a string:
NIL truncates the row there. A store past the end is lost (in C it would
land beyond the terminating NUL)."
  (when (< -1 index (length row))
    (if ch
        (setf (char row index) ch)
        (setf (fill-pointer row) index))))

(defun glyph-row (line row)
  (let ((rows (line-currchar line)))
    (if (< row (length rows)) (aref rows row) "")))

(defun get-letter (line code)
  (setf (line-currchar line) (%glyph-rows (line-font line) code)
        (line-previouscharwidth line) (line-currcharwidth line)
        (line-currcharwidth line) (length (glyph-row line 0))))

;;; smushem

(defun smushem (line lch rch)
  "Smush LCH and RCH into one character by the line's smushmode, or NIL."
  (let ((hardblank (line-hardblank line))
        (mode (line-smushmode line)))
    (flet ((in (ch set) (and ch (find ch set))))
      (cond
        ((eql lch #\Space) rch)
        ((eql rch #\Space) lch)
        ((or (< (line-previouscharwidth line) 2) (< (line-currcharwidth line) 2)) nil)
        ((not (logtest mode +sm-smush+)) nil)
        ((zerop (logand mode 63))
         ;; universal smushing
         (cond ((and hardblank (eql lch hardblank)) rch)
               ((and hardblank (eql rch hardblank)) lch)
               ((line-right2left line) lch)
               (t rch)))
        ((and (logtest mode +sm-hardblank+) hardblank (eql lch hardblank) (eql rch hardblank)) lch)
        ((and hardblank (or (eql lch hardblank) (eql rch hardblank))) nil)
        ((and (logtest mode +sm-equal+) (eql lch rch)) lch)
        (t
         (or (and (logtest mode +sm-lowline+)
                  (cond ((and (eql lch #\_) (in rch "|/\\[]{}()<>")) rch)
                        ((and (eql rch #\_) (in lch "|/\\[]{}()<>")) lch)))
             (and (logtest mode +sm-hierarchy+)
                  (cond ((and (eql lch #\|) (in rch "/\\[]{}()<>")) rch)
                        ((and (eql rch #\|) (in lch "/\\[]{}()<>")) lch)
                        ((and (in lch "/\\") (in rch "[]{}()<>")) rch)
                        ((and (in rch "/\\") (in lch "[]{}()<>")) lch)
                        ((and (in lch "[]") (in rch "{}()<>")) rch)
                        ((and (in rch "[]") (in lch "{}()<>")) lch)
                        ((and (in lch "{}") (in rch "()<>")) rch)
                        ((and (in rch "{}") (in lch "()<>")) lch)
                        ((and (in lch "()") (in rch "<>")) rch)
                        ((and (in rch "()") (in lch "<>")) lch)))
             (and (logtest mode +sm-pair+)
                  (cond ((and (eql lch #\[) (eql rch #\])) #\|)
                        ((and (eql rch #\[) (eql lch #\])) #\|)
                        ((and (eql lch #\{) (eql rch #\})) #\|)
                        ((and (eql rch #\{) (eql lch #\})) #\|)
                        ((and (eql lch #\() (eql rch #\))) #\|)
                        ((and (eql rch #\() (eql lch #\))) #\|)))
             (and (logtest mode +sm-bigx+)
                  (cond ((and (eql lch #\/) (eql rch #\\)) #\|)
                        ((and (eql rch #\/) (eql lch #\\)) #\Y)
                        ((and (eql lch #\>) (eql rch #\<)) #\X)))))))))

;;; smushamt

(defun smush-amount (line)
  "The most columns the current character can be smushed into the line."
  (let ((mode (line-smushmode line)))
    (when (zerop (logand mode (logior +sm-smush+ +sm-kern+)))
      (return-from smush-amount 0))
    (let ((maxsmush (line-currcharwidth line))
          (width (line-currcharwidth line))
          (outlinelen (line-len line)))
      (dotimes (row (line-height line) maxsmush)
        (let ((out (aref (line-rows line) row))
              (ch (glyph-row line row))
              ch1 ch2 amt)
          (if (line-right2left line)
              (let ((charbd (length ch)) (linebd 0))
                ;; upstream fix (after 2.2.5): never smush deeper than the line
                (when (> maxsmush (length out)) (setf maxsmush (length out)))
                (loop do (setf ch1 (sref ch charbd))
                      while (and (> charbd 0) (or (null ch1) (eql ch1 #\Space)))
                      do (decf charbd))
                (loop while (eql (sref out linebd) #\Space) do (incf linebd))
                (setf ch2 (sref out linebd)
                      amt (- (+ linebd width) 1 charbd)))
              (let ((linebd (length out)) (charbd 0))
                (loop do (setf ch1 (sref out linebd))
                      while (and (> linebd 0) (or (null ch1) (eql ch1 #\Space)))
                      do (decf linebd))
                (loop while (eql (sref ch charbd) #\Space) do (incf charbd))
                (setf ch2 (sref ch charbd)
                      amt (- (+ charbd outlinelen) 1 linebd))))
          (cond ((or (null ch1) (eql ch1 #\Space)) (incf amt))
                ((and ch2 (smushem line ch1 ch2)) (incf amt)))
          (when (< amt maxsmush) (setf maxsmush amt)))))))

;;; addchar

(defun add-char (line code)
  "Add the character CODE to the end of LINE. Returns true if it fit."
  (get-letter line code)
  (let ((amount (smush-amount line))
        (width (line-currcharwidth line)))
    (when (or (> (- (+ (line-len line) width) amount) (line-limit line))
              (> (1+ (fill-pointer (line-input line))) (line-input-limit line)))
      (return-from add-char nil))
    (dotimes (row (line-height line))
      (let ((out (aref (line-rows line) row))
            (ch (glyph-row line row)))
        (if (line-right2left line)
            (let ((temp (make-row)))
              (loop for c across ch do (vector-push-extend c temp))
              (dotimes (k amount)
                (let ((i (+ (- width amount) k)))
                  (sset temp i (smushem line (sref temp i) (sref out k)))))
              (loop for i from (min amount (length out)) below (length out)
                    do (vector-push-extend (char out i) temp))
              (setf (aref (line-rows line) row) temp))
            (progn
              (dotimes (k amount)
                (let ((column (max 0 (+ (- (line-len line) amount) k))))
                  (sset out column (smushem line (sref out column) (sref ch k)))))
              (loop for i from (min amount (length ch)) below (length ch)
                    do (vector-push-extend (char ch i) out))))))
    (setf (line-len line) (length (aref (line-rows line) 0)))
    (vector-push-extend code (line-input line))
    t))
