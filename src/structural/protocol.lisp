(defpackage #:cl-code-index/src/structural/protocol
  (:use #:cl)
  (:export
   #:parse-file
   #:extract-definitions
   #:extract-references))
(in-package #:cl-code-index/src/structural/protocol)

(defgeneric parse-file (parser file)
  (:documentation "Parse FILE and return a representation suitable for extraction."))

(defgeneric extract-definitions (parser parsed-data)
  (:documentation "Extract definitions from PARSED-DATA returned by PARSE-FILE."))

(defgeneric extract-references (parser parsed-data)
  (:documentation "Extract references from PARSED-DATA returned by PARSE-FILE."))
