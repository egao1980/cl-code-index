(defpackage #:cl-code-index/tests/vector-store-test
  (:use #:cl
        #:rove
        #:cl-code-index/src/types
        #:cl-code-index/src/semantic/vector-store))
(in-package #:cl-code-index/tests/vector-store-test)

(defun make-vec (&rest values)
  (make-array (length values) :element-type 'single-float
                              :initial-contents (mapcar (lambda (x) (coerce x 'single-float)) values)))

(deftest test-add-and-query
  (let ((vs (make-vector-store)))
    (add-vector vs "a" (make-vec 1.0 0.0 0.0))
    (add-vector vs "b" (make-vec 0.0 1.0 0.0))
    (add-vector vs "c" (make-vec 1.0 1.0 0.0))
    (let ((results (vector-store-nearest-neighbors vs (make-vec 1.0 0.0 0.0) :limit 2)))
      (ok (= 2 (length results)))
      (ok (string= "a" (search-result-entry (first results))))
      (ok (> (search-result-score (first results)) 0.99)))))

(deftest test-empty-store
  (let ((vs (make-vector-store)))
    (ok (null (vector-store-nearest-neighbors vs (make-vec 1.0 0.0) :limit 5)))))

(deftest test-cosine-identical
  (let ((vs (make-vector-store)))
    (add-vector vs "x" (make-vec 0.5 0.5 0.5))
    (let* ((results (vector-store-nearest-neighbors vs (make-vec 0.5 0.5 0.5) :limit 1))
           (score (search-result-score (first results))))
      (ok (> score 0.999)))))
