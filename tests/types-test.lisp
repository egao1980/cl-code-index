(defpackage #:cl-code-index/tests/types-test
  (:use #:cl
        #:rove
        #:cl-code-index/src/types))
(in-package #:cl-code-index/tests/types-test)

(deftest test-make-location
  (let ((loc (make-location :file "test.lisp" :line 10 :col 5)))
    (ok (string= "test.lisp" (location-file loc)))
    (ok (= 10 (location-line loc)))
    (ok (= 5 (location-col loc)))))

(deftest test-make-definition
  (let* ((loc (make-location :file "foo.lisp" :line 1 :col 0))
         (def (make-definition :name "my-func" :kind :function
                               :location loc :docstring "A function.")))
    (ok (string= "my-func" (definition-name def)))
    (ok (eq :function (definition-kind def)))
    (ok (string= "foo.lisp" (location-file (definition-location def))))
    (ok (string= "A function." (definition-docstring def)))))

(deftest test-make-reference
  (let* ((loc (make-location :file "bar.lisp" :line 42 :col 3))
         (ref (make-reference :name "some-var" :location loc)))
    (ok (string= "some-var" (reference-name ref)))
    (ok (= 42 (location-line (reference-location ref))))))

(deftest test-make-search-result
  (let ((sr (make-search-result :entry "test-entry" :score 0.95)))
    (ok (string= "test-entry" (search-result-entry sr)))
    (ok (< 0.94 (search-result-score sr) 0.96))))

(deftest test-definition-kinds
  (ok (listp +definition-kinds+))
  (ok (member :function +definition-kinds+))
  (ok (member :class +definition-kinds+)))
