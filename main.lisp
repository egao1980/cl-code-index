(defpackage #:cl-code-index/main
  (:use #:cl)
  (:use #:cl-code-index/src/types)
  (:use #:cl-code-index/src/protocol)
  (:use #:cl-code-index/src/store/protocol)
  (:use #:cl-code-index/src/structural/protocol)
  (:use #:cl-code-index/src/semantic/protocol)
  (:nicknames #:cl-code-index)
  (:export
   ;; types
   #:location #:make-location #:location-file #:location-line #:location-col
   #:definition #:make-definition #:definition-name #:definition-kind
   #:definition-location #:definition-docstring
   #:reference #:make-reference #:reference-name #:reference-location
   #:search-result #:make-search-result #:search-result-entry #:search-result-score
   ;; index protocol
   #:index-file #:query-definitions #:query-references #:search-text #:search-similar
   ;; store protocol
   #:put-entry #:get-entry #:query-entries #:clear-index
   ;; structural protocol
   #:parse-file #:extract-definitions #:extract-references
   ;; semantic protocol
   #:embed-text #:nearest-neighbors
   ;; store impl
   #:memory-store #:make-memory-store
   ;; grep
   #:grep-files
   ;; tokenizer
   #:tokenize
   ;; vector store
   #:vector-store #:make-vector-store #:add-vector #:vector-store-nearest-neighbors
   ;; workspace
   #:workspace-index #:make-workspace-index #:index-directory #:reindex-changed))
(in-package #:cl-code-index/main)
