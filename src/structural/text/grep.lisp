(defpackage #:cl-code-index/src/structural/text/grep
  (:use #:cl
        #:cl-code-index/src/types)
  (:export #:grep-files))
(in-package #:cl-code-index/src/structural/text/grep)

(defun grep-files (pattern files &key regex case-insensitive)
  "Search FILES for PATTERN. Returns list of search-result.
When REGEX is true, PATTERN is a cl-ppcre regex; otherwise literal substring match.
CASE-INSENSITIVE applies to both modes."
  (let ((scanner (when regex
                   (cl-ppcre:create-scanner pattern
                                            :case-insensitive-mode case-insensitive)))
        (results '()))
    (dolist (file files (nreverse results))
      (when (probe-file file)
        (with-open-file (stream file :direction :input :if-does-not-exist nil)
          (when stream
            (loop :for line-text = (read-line stream nil nil)
                  :for line-num :from 1
                  :while line-text
                  :do (let ((match-pos (if regex
                                           (cl-ppcre:scan scanner line-text)
                                           (if case-insensitive
                                               (search (string-downcase pattern)
                                                       (string-downcase line-text))
                                               (search pattern line-text)))))
                        (when match-pos
                          (push (make-search-result
                                 :entry (make-reference
                                         :name line-text
                                         :location (make-location
                                                    :file (namestring file)
                                                    :line line-num
                                                    :col match-pos))
                                 :score 1.0)
                                results))))))))))
