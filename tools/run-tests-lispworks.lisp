;;;; tools/run-tests-lispworks.lisp
;;;;
;;;; Run cl-figlet's tests in LispWorks, with Quicklisp, writing the
;;;; transcript to tools/lispworks-test-log.txt and the report to
;;;; test-report.sexp. From the repository root:
;;;;
;;;;   lw81.exe -build tools/run-tests-lispworks.lisp
;;;;
;;;; Quits with status 0 if the tests are within their thresholds, 1 if
;;;; not, and 2 if something failed before the tests ran.
;;;;
;;;; The form below is read whole before any of it runs, so it names
;;;; nothing in ASDF, Quicklisp or cl-figlet directly: those packages
;;;; don't exist until it has loaded them.

(in-package "CL-USER")

(defvar *root* (make-pathname :directory (butlast (pathname-directory *load-truename*))
                              :name nil :type nil :version nil :defaults *load-truename*))

(defvar *log* (merge-pathnames "tools/lispworks-test-log.txt" *root*))

(with-open-file (log *log* :direction :output :if-exists :supersede :external-format :utf-8
                         :element-type (quote character))
  ;; Everything goes to the log only: it is UTF-8, while LispWorks's
  ;; console stream may take only base characters, and the test report
  ;; quotes non-ASCII glyphs.
  (let* ((console *standard-output*)
         (out log)
         (*standard-output* out)
         (*error-output* out)
         (*trace-output* out)
         (status 2))
    (format out "~a ~a on ~a ~a~%" (lisp-implementation-type) (lisp-implementation-version)
            (software-type) (software-version))
    (handler-case
        (progn
          (load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
          (funcall (intern "REGISTER-LOCAL-PROJECTS" "QL"))
          (funcall (intern "QUICKLOAD" "QL") "cl-figlet/tests")
          (format out "~&~a~%" (funcall (intern "RENDER" "CL-FIGLET") "LispWorks"))
          (setf status
                (handler-case
                    (progn (funcall (intern "TEST-SYSTEM" "ASDF") "cl-figlet") 0)
                  (error (e)
                    (format out "~&~a~%" e)
                    1))))
      (error (e)
        (format out "~&Failed before the tests ran: ~a~%" e)))
    (format out "~&Exit status ~d~%" status)
    (finish-output log)
    (format console "~&cl-figlet tests: exit status ~d; see ~a~%" status (namestring *log*))
    (finish-output console)
    (lispworks:quit :status status)))
