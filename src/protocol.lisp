(defpackage #:cl-code-index/src/protocol
  (:use #:cl)
  (:export
   #:index-file
   #:query-definitions
   #:query-references
   #:search-text
   #:search-similar))
(in-package #:cl-code-index/src/protocol)

(defgeneric index-file (indexer file)
  (:documentation "Index a single file, extracting definitions and references."))

(defgeneric query-definitions (indexer &key name kind file)
  (:documentation "Query indexed definitions, filtering by name pattern, kind, or file."))

(defgeneric query-references (indexer &key name file)
  (:documentation "Query indexed references, filtering by name pattern or file."))

(defgeneric search-text (indexer pattern &key regex case-insensitive files)
  (:documentation "Search indexed files for text matching PATTERN."))

(defgeneric search-similar (indexer query &key limit)
  (:documentation "Search for semantically similar entries using embeddings."))
