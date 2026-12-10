;;;; vertical.lisp
;;;;
;;;; Vertical fitting and smushing, which FIGlet 2.2.5 doesn't do. This
;;;; follows the FIGfont Version 2 standard (figfont.txt, "Layout Modes"
;;;; and "The Five Vertical Smushing Rules"), applied to whole output
;;;; lines, column by column, the way FIGlet applies horizontal smushing
;;;; to whole FIGcharacters, row by row:
;;;;
;;;; - In each column, the next line could move up by the blank rows
;;;;   between the upper line's lowest visible sub-character and the lower
;;;;   line's highest one. Fitting moves it up by the least of these.
;;;; - Smushing adds one row in a column where those two sub-characters
;;;;   can be smushed into one, and moves the line up by the least of
;;;;   these, as FIGlet's smushamt does with the rows of a FIGcharacter.
;;;; - Rule 5 lets stacks of "|" keep sliding into each other while every
;;;;   meeting in the column is "|" on "|" and the lower stack doesn't
;;;;   rise past the upper one.
;;;; - With no vertical smushing rules, smushing is universal: the lower
;;;;   line's sub-character wins, except over a blank or hardblank.
;;;;
;;;; Hardblanks count as visible for fitting, and are smushed only by
;;;; universal smushing (there is no vertical hardblank rule).

(in-package #:cl-figlet)

(defconstant +vrule-equal+ 256)
(defconstant +vrule-lowline+ 512)
(defconstant +vrule-hierarchy+ 1024)
(defconstant +vrule-hline+ 2048)
(defconstant +vrule-supersmush+ 4096)
(defconstant +v-fitting+ 8192)
(defconstant +v-smushing+ 16384)

(defun hierarchy-smush (a b)
  "Horizontal rule 3 (hierarchy), shared by vertical rule 3."
  (flet ((in (ch set) (and ch (find ch set))))
    (cond ((and (eql a #\|) (in b "/\\[]{}()<>")) b)
          ((and (eql b #\|) (in a "/\\[]{}()<>")) a)
          ((and (in a "/\\") (in b "[]{}()<>")) b)
          ((and (in b "/\\") (in a "[]{}()<>")) a)
          ((and (in a "[]") (in b "{}()<>")) b)
          ((and (in b "[]") (in a "{}()<>")) a)
          ((and (in a "{}") (in b "()<>")) b)
          ((and (in b "{}") (in a "()<>")) a)
          ((and (in a "()") (in b "<>")) b)
          ((and (in b "()") (in a "<>")) a))))

(defun vsmushem (top bottom rules hardblank)
  "Smush TOP (from the upper line) and BOTTOM (from the lower line) by
the vertical RULES (a Full_Layout value; 0 means universal), or NIL."
  (let ((rules (logand rules (logior +vrule-equal+ +vrule-lowline+ +vrule-hierarchy+
                                     +vrule-hline+ +vrule-supersmush+))))
    (flet ((hb (ch) (and hardblank (eql ch hardblank))))
      (cond ((zerop rules)
             (cond ((hb top) bottom) ((hb bottom) top) (t bottom)))
            ((or (hb top) (hb bottom)) nil)
            ((and (logtest rules +vrule-equal+) (eql top bottom)) top)
            ((and (logtest rules +vrule-lowline+) (eql top #\_) (find bottom "|/\\[]{}()<>")) bottom)
            ((and (logtest rules +vrule-lowline+) (eql bottom #\_) (find top "|/\\[]{}()<>")) top)
            ((and (logtest rules +vrule-hierarchy+) (hierarchy-smush top bottom)))
            ((and (logtest rules +vrule-hline+)
                  (or (and (eql top #\-) (eql bottom #\_)) (and (eql top #\_) (eql bottom #\-))))
             #\=)
            ((and (logtest rules +vrule-supersmush+) (eql top #\|) (eql bottom #\|)) #\|)
            (t nil)))))

(defun blank-at (row column)
  (let ((ch (sref row column)))
    (or (null ch) (char= ch #\Space))))

(defun column-gaps (upper lower column)
  "The blank rows at the bottom of UPPER and at the top of LOWER in COLUMN."
  (let ((nu (length upper)) (nl (length lower)))
    (values (loop for i from (1- nu) downto 0
                  while (blank-at (aref upper i) column) count t)
            (loop for i from 0 below nl
                  while (blank-at (aref lower i) column) count t))))

(defun supersmush-ok-p (upper lower k column)
  "True if, with LOWER K rows over UPPER, every meeting in COLUMN is \"|\"
on \"|\" and LOWER's visible part of COLUMN hasn't passed above UPPER's."
  (let* ((nu (length upper)) (nl (length lower))
         (offset (- nu k))
         (u-first (loop for i from 0 below nu unless (blank-at (aref upper i) column) return i))
         (u-last (loop for i from (1- nu) downto 0 unless (blank-at (aref upper i) column) return i))
         (l-first (loop for i from 0 below nl unless (blank-at (aref lower i) column) return i))
         (l-last (loop for i from (1- nl) downto 0 unless (blank-at (aref lower i) column) return i)))
    (and (>= (+ offset l-first) u-first)
         (>= (+ offset l-last) u-last)
         (loop for i from 0 below k
               for a = (aref upper (+ offset i))
               for b = (aref lower i)
               always (or (blank-at a column) (blank-at b column)
                          (and (eql (char a column) #\|) (eql (char b column) #\|)))))))

(defun column-amount (upper lower column mode rules hardblank limit)
  "How far LOWER can move up over UPPER in COLUMN, at most LIMIT: the
blank rows between them, plus one for a smushable meeting (and more for
supersmushed \"|\"s), as FIGlet's smushamt works out each row."
  (let ((nu (length upper)) (nl (length lower)))
    (multiple-value-bind (a-gap b-gap) (column-gaps upper lower column)
      (if (or (= a-gap nu) (= b-gap nl))
          limit
          (let ((top (char (aref upper (- nu 1 a-gap)) column))
                (bottom (char (aref lower b-gap) column))
                (amount (+ a-gap b-gap)))
            (when (and (eq mode :smushing) (vsmushem top bottom rules hardblank))
              (incf amount)
              (when (and (logtest rules +vrule-supersmush+) (eql top #\|) (eql bottom #\|))
                (loop while (and (< amount limit)
                                 (supersmush-ok-p upper lower (1+ amount) column))
                      do (incf amount))))
            (min amount limit))))))

(defun vertical-overlap (upper lower mode rules hardblank)
  "How many rows LOWER moves up over UPPER: the least over all columns."
  (let* ((limit (min (length upper) (length lower)))
         (width (max (reduce #'max upper :key #'length :initial-value 0)
                     (reduce #'max lower :key #'length :initial-value 0))))
    (loop for column from 0 below width
          minimize (column-amount upper lower column mode rules hardblank limit) into k
          finally (return (if (zerop width) limit k)))))

(defun merge-rows (a b rules hardblank)
  (let* ((width (max (length a) (length b)))
         (out (make-string width :element-type 'character)))
    (dotimes (column width out)
      (setf (char out column)
            (cond ((blank-at a column) (or (sref b column) #\Space))
                  ((blank-at b column) (char a column))
                  (t (or (vsmushem (char a column) (char b column) rules hardblank)
                         (char b column))))))))

(defun combine-blocks (blocks mode rules hardblank)
  "Stack the output lines in BLOCKS (each a vector of rows) by MODE
(:full, :fitting or :smushing) and the vertical RULES. Returns a vector
of rows."
  (let ((result (make-array 0 :adjustable t :fill-pointer 0)))
    (dolist (block blocks result)
      (let ((k (if (or (eq mode :full) (zerop (length result)))
                   0
                   (vertical-overlap result block mode rules hardblank)))
            (nu (length result)))
        (dotimes (i k)
          (setf (aref result (+ (- nu k) i))
                (merge-rows (aref result (+ (- nu k) i)) (aref block i) rules hardblank)))
        (loop for i from k below (length block)
              do (vector-push-extend (aref block i) result))))))
