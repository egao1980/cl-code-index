(defsystem "cl-code-index"
  :class :package-inferred-system
  :version "0.1.0"
  :license "MIT"
  :author "egao1980"
  :description "Code indexing library for Common Lisp"
  :depends-on ("alexandria" "bordeaux-threads" "cl-ppcre"
               "cl-code-index/main")
  :in-order-to ((test-op (test-op "cl-code-index/tests"))))

(defsystem "cl-code-index/tests"
  :class :package-inferred-system
  :depends-on ("rove"
               "cl-code-index/tests/types-test"
               "cl-code-index/tests/store-test"
               "cl-code-index/tests/grep-test"
               "cl-code-index/tests/vector-store-test")
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))
