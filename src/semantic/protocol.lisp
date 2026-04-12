(defpackage #:cl-code-index/src/semantic/protocol
  (:use #:cl)
  (:export
   #:embed-text
   #:nearest-neighbors))
(in-package #:cl-code-index/src/semantic/protocol)

(defgeneric embed-text (embedder text)
  (:documentation "Return a vector embedding for TEXT. Placeholder for cl-openai integration."))

(defgeneric nearest-neighbors (store query-vector &key limit)
  (:documentation "Find the LIMIT nearest neighbors to QUERY-VECTOR in STORE."))
