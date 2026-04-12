(defpackage #:cl-code-index/src/structural/text/tokenizer
  (:use #:cl)
  (:export #:tokenize))
(in-package #:cl-code-index/src/structural/text/tokenizer)

(defun tokenize (text)
  "Split TEXT into tokens on whitespace and punctuation boundaries.
Returns a list of non-empty lowercase strings."
  (let ((tokens '())
        (current (make-string-output-stream)))
    (flet ((flush-token ()
             (let ((tok (get-output-stream-string current)))
               (when (plusp (length tok))
                 (push (string-downcase tok) tokens)))))
      (loop :for ch :across text
            :do (cond
                  ((or (char= ch #\Space) (char= ch #\Tab)
                       (char= ch #\Newline) (char= ch #\Return))
                   (flush-token))
                  ((member ch '(#\( #\) #\[ #\] #\{ #\} #\; #\, #\. #\: #\' #\" #\`))
                   (flush-token))
                  (t
                   (write-char ch current))))
      (flush-token))
    (nreverse tokens)))
