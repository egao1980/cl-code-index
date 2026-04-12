(defpackage #:cl-code-index/tests/store-test
  (:use #:cl
        #:rove
        #:cl-code-index/src/types
        #:cl-code-index/src/store/protocol
        #:cl-code-index/src/store/memory))
(in-package #:cl-code-index/tests/store-test)

(deftest test-put-and-get
  (let ((store (make-memory-store))
        (def (make-definition :name "foo"
                              :kind :function
                              :location (make-location :file "a.lisp" :line 1 :col 0))))
    (put-entry store "a.lisp:foo" def)
    (let ((got (get-entry store "a.lisp:foo")))
      (ok got)
      (ok (string= "foo" (definition-name got))))))

(deftest test-query-by-kind
  (let ((store (make-memory-store)))
    (put-entry store "k1"
               (make-definition :name "f1" :kind :function
                                :location (make-location :file "a.lisp" :line 1 :col 0)))
    (put-entry store "k2"
               (make-definition :name "c1" :kind :class
                                :location (make-location :file "a.lisp" :line 10 :col 0)))
    (let ((fns (query-entries store :kind :function)))
      (ok (= 1 (length fns)))
      (ok (string= "f1" (definition-name (first fns)))))))

(deftest test-query-by-name
  (let ((store (make-memory-store)))
    (put-entry store "k1"
               (make-definition :name "parse-file" :kind :function
                                :location (make-location :file "a.lisp" :line 1 :col 0)))
    (put-entry store "k2"
               (make-definition :name "parse-line" :kind :function
                                :location (make-location :file "a.lisp" :line 5 :col 0)))
    (put-entry store "k3"
               (make-definition :name "other" :kind :function
                                :location (make-location :file "b.lisp" :line 1 :col 0)))
    (let ((matches (query-entries store :name "parse")))
      (ok (= 2 (length matches))))))

(deftest test-clear-index
  (let ((store (make-memory-store)))
    (put-entry store "k1"
               (make-definition :name "x" :kind :variable
                                :location (make-location :file "a.lisp" :line 1 :col 0)))
    (put-entry store "k2"
               (make-definition :name "y" :kind :variable
                                :location (make-location :file "b.lisp" :line 1 :col 0)))
    (clear-index store :file "a.lisp")
    (ok (null (get-entry store "k1")))
    (ok (get-entry store "k2"))))

(deftest test-clear-all
  (let ((store (make-memory-store)))
    (put-entry store "k1"
               (make-definition :name "x" :kind :variable
                                :location (make-location :file "a.lisp" :line 1 :col 0)))
    (clear-index store)
    (ok (null (get-entry store "k1")))))
