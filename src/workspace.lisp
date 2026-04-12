(defpackage #:cl-code-index/src/workspace
  (:use #:cl
        #:cl-code-index/src/types
        #:cl-code-index/src/store/protocol
        #:cl-code-index/src/store/memory
        #:cl-code-index/src/structural/text/grep)
  (:export #:workspace-index #:make-workspace-index
           #:index-directory #:reindex-changed))
(in-package #:cl-code-index/src/workspace)

(defclass workspace-index ()
  ((root-dir :initarg :root-dir :reader ws-root-dir)
   (store :initarg :store :reader ws-store)
   (mtimes :initform (make-hash-table :test #'equal)
            :reader ws-mtimes)
   (lock :initform (bt2:make-lock :name "workspace-index-lock")
          :reader ws-lock)))

(defun make-workspace-index (root-dir &key (store (make-memory-store)))
  (make-instance 'workspace-index
                 :root-dir (namestring (truename root-dir))
                 :store store))

(defun list-files (directory &key patterns recursive)
  "List files under DIRECTORY matching PATTERNS (list of wildcard strings).
When RECURSIVE, descend into subdirectories."
  (let ((results '())
        (pats (or patterns '("*.*"))))
    (dolist (pat pats)
      (let ((wild (if recursive
                      (merge-pathnames (make-pathname :directory '(:relative :wild-inferiors)
                                                     :name :wild :type :wild)
                                       directory)
                      (merge-pathnames pat directory))))
        (dolist (f (directory wild))
          (when (and (pathname-name f) (not (find f results :test #'equal)))
            (push f results)))))
    (nreverse results)))

(defun file-mtime (file)
  (file-write-date file))

(defun index-single-file (ws file)
  "Index a single file: extract text lines and store references."
  (let ((filepath (namestring file)))
    (bt2:with-lock-held ((ws-lock ws))
      (clear-index (ws-store ws) :file filepath)
      (setf (gethash filepath (ws-mtimes ws)) (file-mtime file)))
    (with-open-file (stream file :direction :input :if-does-not-exist nil)
      (when stream
        (loop :for line = (read-line stream nil nil)
              :for line-num :from 1
              :while line
              :do (let ((trimmed (string-trim '(#\Space #\Tab) line)))
                    (when (plusp (length trimmed))
                      (let* ((key (format nil "~A:~D" filepath line-num))
                             (ref (make-reference
                                   :name trimmed
                                   :location (make-location
                                              :file filepath
                                              :line line-num
                                              :col 0))))
                        (put-entry (ws-store ws) key ref)))))))))

(defun index-directory (ws &key patterns recursive)
  "Index all files in the workspace root matching PATTERNS."
  (let ((files (list-files (ws-root-dir ws)
                           :patterns patterns
                           :recursive recursive)))
    (dolist (f files)
      (index-single-file ws f))
    (length files)))

(defun reindex-changed (ws)
  "Re-index files whose mtime has changed since last index."
  (let ((count 0))
    (bt2:with-lock-held ((ws-lock ws))
      (maphash (lambda (filepath old-mtime)
                 (let ((current (ignore-errors (file-mtime (pathname filepath)))))
                   (when (and current (not (eql current old-mtime)))
                     (bt2:with-lock-held ((ws-lock ws))
                       (declare (ignore)))
                     (incf count))))
               (ws-mtimes ws)))
    ;; Re-index outside the mtime lock to avoid nesting
    (let ((to-reindex '()))
      (bt2:with-lock-held ((ws-lock ws))
        (maphash (lambda (filepath old-mtime)
                   (let ((current (ignore-errors (file-mtime (pathname filepath)))))
                     (when (and current (not (eql current old-mtime)))
                       (push filepath to-reindex))))
                 (ws-mtimes ws)))
      (dolist (filepath to-reindex)
        (index-single-file ws (pathname filepath)))
      (length to-reindex))))
