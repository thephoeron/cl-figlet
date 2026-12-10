;;;; conditions.lisp

(in-package #:cl-figlet)

(define-condition figlet-error (error)
  ()
  (:documentation "The base condition of errors signalled by cl-figlet."))

(define-condition font-format-error (figlet-error)
  ((source :initarg :source :initform nil :reader font-format-error-source)
   (message :initarg :message :reader font-format-error-message))
  (:report (lambda (c s)
             (format s "Not a usable FIGlet font~@[ (~a)~]: ~a"
                     (font-format-error-source c) (font-format-error-message c))))
  (:documentation "Signalled when font or control-file data can't be parsed."))

(define-condition font-not-found (figlet-error)
  ((name :initarg :name :reader font-not-found-name))
  (:report (lambda (c s)
             (format s "No FIGlet font named ~s was found in ~s."
                     (font-not-found-name c) (font-search-directories))))
  (:documentation "Signalled when a font name doesn't name a font file."))

(define-condition control-file-not-found (figlet-error)
  ((name :initarg :name :reader control-file-not-found-name))
  (:report (lambda (c s)
             (format s "No FIGlet control file named ~s was found in ~s."
                     (control-file-not-found-name c) (font-search-directories))))
  (:documentation "Signalled when a name doesn't name a control file."))
