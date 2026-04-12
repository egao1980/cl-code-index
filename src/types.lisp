(defpackage #:cl-code-index/src/types
  (:use #:cl)
  (:import-from #:alexandria #:define-constant)
  (:export
   #:location #:make-location #:location-p #:location-file #:location-line #:location-col
   #:definition #:make-definition #:definition-p #:definition-name #:definition-kind
   #:definition-location #:definition-docstring
   #:reference #:make-reference #:reference-p #:reference-name #:reference-location
   #:search-result #:make-search-result #:search-result-p #:search-result-entry #:search-result-score
   #:+definition-kinds+))
(in-package #:cl-code-index/src/types)

(defstruct location
  (file "" :type string)
  (line 0 :type fixnum)
  (col 0 :type fixnum))

(defstruct definition
  (name "" :type string)
  (kind :unknown :type keyword)
  (location (make-location) :type location)
  (docstring nil :type (or null string)))

(defstruct reference
  (name "" :type string)
  (location (make-location) :type location))

(defstruct search-result
  (entry nil)
  (score 0.0 :type single-float))

(define-constant +definition-kinds+
    '(:function :macro :variable :class :struct :method :generic :package :system :type :constant :unknown)
  :test #'equal
  :documentation "Recognized definition kinds.")
