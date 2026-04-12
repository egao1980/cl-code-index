(defpackage #:cl-code-index/src/store/protocol
  (:use #:cl)
  (:export
   #:put-entry
   #:get-entry
   #:query-entries
   #:clear-index))
(in-package #:cl-code-index/src/store/protocol)

(defgeneric put-entry (store key entry)
  (:documentation "Store ENTRY under KEY in the index store."))

(defgeneric get-entry (store key)
  (:documentation "Retrieve an entry by KEY from the index store."))

(defgeneric query-entries (store &key kind name file)
  (:documentation "Query entries filtered by KIND, NAME pattern, or FILE."))

(defgeneric clear-index (store &key file)
  (:documentation "Clear all entries, or only entries for FILE if specified."))
