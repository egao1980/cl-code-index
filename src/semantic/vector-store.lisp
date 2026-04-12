(defpackage #:cl-code-index/src/semantic/vector-store
  (:use #:cl
        #:cl-code-index/src/types)
  (:export #:vector-store #:make-vector-store
           #:add-vector #:vector-store-nearest-neighbors))
(in-package #:cl-code-index/src/semantic/vector-store)

(defclass vector-store ()
  ((vectors :initform (make-hash-table :test #'equal)
            :reader vs-vectors)
   (lock :initform (bt2:make-lock :name "vector-store-lock")
         :reader vs-lock)))

(defun make-vector-store ()
  (make-instance 'vector-store))

(defun add-vector (store id vector)
  "Add VECTOR (a simple-array of single-float) with ID to STORE."
  (bt2:with-lock-held ((vs-lock store))
    (setf (gethash id (vs-vectors store)) vector)))

(defun cosine-similarity (a b)
  "Compute cosine similarity between vectors A and B."
  (declare (type (simple-array single-float (*)) a b))
  (let ((dot 0.0)
        (norm-a 0.0)
        (norm-b 0.0))
    (declare (single-float dot norm-a norm-b))
    (loop :for i :below (min (length a) (length b))
          :do (let ((ai (aref a i))
                    (bi (aref b i)))
                (incf dot (* ai bi))
                (incf norm-a (* ai ai))
                (incf norm-b (* bi bi))))
    (let ((denom (* (sqrt norm-a) (sqrt norm-b))))
      (if (zerop denom) 0.0 (/ dot denom)))))

(defun vector-store-nearest-neighbors (store query-vector &key (limit 10))
  "Find LIMIT nearest neighbors to QUERY-VECTOR in STORE by cosine similarity.
Returns list of search-result sorted by descending score."
  (bt2:with-lock-held ((vs-lock store))
    (let ((scored '()))
      (maphash (lambda (id vec)
                 (push (make-search-result
                        :entry id
                        :score (cosine-similarity query-vector vec))
                       scored))
               (vs-vectors store))
      (let ((sorted (sort scored #'> :key #'search-result-score)))
        (subseq sorted 0 (min limit (length sorted)))))))
