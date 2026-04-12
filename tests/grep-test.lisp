(defpackage #:cl-code-index/tests/grep-test
  (:use #:cl
        #:rove
        #:cl-code-index/src/types
        #:cl-code-index/src/structural/text/grep))
(in-package #:cl-code-index/tests/grep-test)

(defun make-temp-file (content)
  (let ((path (merge-pathnames
               (format nil "cl-code-index-test-~A.tmp" (get-universal-time))
               (uiop:temporary-directory))))
    (with-open-file (s path :direction :output :if-exists :supersede)
      (write-string content s))
    path))

(deftest test-literal-search
  (let* ((f (make-temp-file (format nil "line one~%defun hello~%line three~%")))
         (results (grep-files "defun" (list f))))
    (unwind-protect
         (progn
           (ok (= 1 (length results)))
           (ok (= 2 (location-line
                      (reference-location
                       (search-result-entry (first results)))))))
      (delete-file f))))

(deftest test-regex-search
  (let* ((f (make-temp-file (format nil "foo 123~%bar 456~%baz~%")))
         (results (grep-files "\\d+" (list f) :regex t)))
    (unwind-protect
         (ok (= 2 (length results)))
      (delete-file f))))

(deftest test-case-insensitive
  (let* ((f (make-temp-file (format nil "Hello World~%hello world~%HELLO~%")))
         (results (grep-files "hello" (list f) :case-insensitive t)))
    (unwind-protect
         (ok (= 3 (length results)))
      (delete-file f))))

(deftest test-no-match
  (let* ((f (make-temp-file "nothing here"))
         (results (grep-files "zzzzz" (list f))))
    (unwind-protect
         (ok (null results))
      (delete-file f))))
