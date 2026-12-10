;;;; documentation.lisp
;;;;
;;;; Docstrings for exported functions that DEFSTRUCT and
;;;; DEFINE-CONDITION define, which can't be given one where they are
;;;; defined.

(in-package #:cl-figlet)

(macrolet ((doc (name string)
             `(setf (documentation ',name 'function) ,string)))
  ;; Fonts
  (doc fontp "True if OBJECT is a FONT.")
  (doc font-name
       "FONT's name: the NAME given to LOAD-FONT, or the file's name without its
suffix, or NIL for a font read from octets or a stream without one.")
  (doc font-source
       "Where FONT was read from: its pathname, the stream it was read from, or
:OCTETS for a font read from an octet vector.")
  (doc font-toilet-p
       "True if FONT is a TOIlet font (its header begins \"tlf2\"), false for a
FIGfont (\"flf2\").")
  (doc font-hardblank
       "FONT's hardblank character, from its header: a sub-character that is
printed as a space but is not a blank for smushing. NIL when the header's
byte is above 127, which FIGlet never matches.")
  (doc font-height
       "The number of rows in each of FONT's FIGcharacters (at least 1).")
  (doc font-baseline
       "FONT's Baseline header field: the number of rows from the top of a
FIGcharacter to the baseline, as the font gives it. cl-figlet doesn't use it.")
  (doc font-max-length
       "FONT's Max_Length header field (at least 1): the widest line of a
FIGcharacter in the file, endmarks included, as the font gives it.")
  (doc font-old-layout
       "FONT's Old_Layout header field, from -1 to 63: -1 for full width, 0 for
fitting, otherwise the horizontal smushing rules (1 to 32) added together.")
  (doc font-full-layout
       "FONT's Full_Layout header field, from 0 to 32767: the horizontal and
vertical layout modes and smushing rules added together. For a font without
one, it is worked out from Old_Layout, as FIGlet does.")
  (doc font-print-direction
       "FONT's Print_Direction header field: 0 for left to right, 1 for right to
left. 0 when the header has none.")
  (doc font-comment
       "The comment lines of FONT's header, each followed by a newline.")
  ;; Control files
  (doc control-file-p "True if OBJECT is a CONTROL-FILE.")
  (doc control-file-name
       "CONTROL-FILE's name: the NAME given to LOAD-CONTROL-FILE, or the file's
name without its suffix, or NIL.")
  ;; Conditions
  (doc font-format-error-source
       "Where the data that couldn't be parsed came from: a pathname, a stream,
:OCTETS, or NIL.")
  (doc font-not-found-name "The font name that wasn't found.")
  (doc control-file-not-found-name "The control file name that wasn't found."))
