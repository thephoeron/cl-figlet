;;;; tests/golden-tests.lisp
;;;;
;;;; Byte-for-byte comparison with FIGlet 2.2.5. The expected outputs in
;;;; tests/golden/ were made by tools/make-goldens.lisp, which ran the
;;;; figlet 2.2.5 binary over tests/inputs/ with cl-figlet's own fonts.

(in-package #:cl-figlet-tests)

(defsuite golden :parent all :documentation "Output identical to FIGlet 2.2.5's.")

(defun golden-cases ()
  (with-open-file (in (test-path "golden/cases.sexp") :external-format :utf-8
                      :element-type (quote character))
    (with-standard-io-syntax
      (let ((*read-eval* nil) (*package* (find-package '#:cl-figlet-tests)))
        (loop for case = (read in nil) while case collect case)))))

(defun render-case (case)
  "Render CASE's input with cl-figlet, as UTF-8 octets, as figlet writes it."
  (destructuring-bind (&key input render &allow-other-keys) case
    (let ((args (copy-list render)))
      (let ((font-file (getf args :font-file)))
        (when font-file
          (remf args :font-file)
          (setf args (list* :font (load-font (test-path (subseq font-file (length "tests/"))))
                            args))))
      (babel:string-to-octets (apply #'render (file-octets (test-path (concatenate 'string "inputs/" input)))
                                     args)
                              :encoding :utf-8))))

(defun check-golden-group (prefix)
  (let ((cases (remove-if-not (lambda (case)
                                (let ((name (getf case :name)))
                                  (and (> (length name) (length prefix))
                                       (string= prefix name :end2 (length prefix)))))
                              (golden-cases))))
    (expect (plusp (length cases)) (format nil "there are ~a cases" prefix))
    (dolist (case cases)
      (let ((name (getf case :name)))
        (expect-equal (file-octets (test-path (format nil "golden/~a.out" name)))
                      (render-case case)
                      :test #'equalp
                      :description (format nil "~a (figlet ~{~a~^ ~})" name (getf case :figlet-args)))))))

(deftest golden-fonts (:suite golden :claim "Every bundled font renders as in FIGlet 2.2.5")
  (check-golden-group "font-"))

(deftest golden-layouts (:suite golden :claim "Every font in every horizontal layout and direction")
  (check-golden-group "layout-"))

(deftest golden-smushmodes (:suite golden :claim "FIGlet's -m values, as integer layouts")
  (check-golden-group "m-"))

(deftest golden-wrapping (:suite golden :claim "Widths, word wrapping, justification and direction")
  (check-golden-group "wrap-"))

(deftest golden-paragraphs (:suite golden :claim "Paragraph mode on and off")
  (check-golden-group "para-"))

(deftest golden-odd-input (:suite golden
                           :claim "Control characters, NUL, empty input, no final newline, CR line ends")
  (check-golden-group "odd-"))

(deftest golden-deutsch (:suite golden :claim "Deutsch mode (-D)")
  (check-golden-group "deutsch-"))

(deftest golden-control-files (:suite golden
                               :claim "Control files, ISO 2022, DBCS, HZ and UTF-8 input")
  (check-golden-group "control-"))

(deftest golden-fixtures (:suite golden :claim "A TOIlet font and a zipped font, in every layout")
  (check-golden-group "fixture-"))
