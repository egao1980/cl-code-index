# cl-code-index

Code indexing library for Common Lisp. Provides structural text search, in-memory storage, and a vector store for semantic similarity (brute-force cosine).

## Features

- **Types**: `location`, `definition`, `reference`, `search-result` structs
- **Store**: Thread-safe in-memory hash-table store with query/filter
- **Grep**: Literal and regex text search across files via cl-ppcre
- **Tokenizer**: Whitespace/punctuation tokenizer
- **Vector Store**: In-memory vector store with cosine similarity search
- **Workspace**: Directory indexing with incremental mtime-based reindex

## Dependencies

- `alexandria`, `bordeaux-threads`, `cl-ppcre`
- `rove` (tests)

## Usage

```lisp
(ql:quickload :cl-code-index)

;; Grep files
(cl-code-index:grep-files "defun" '("src/foo.lisp"))

;; Vector similarity
(let ((vs (cl-code-index:make-vector-store)))
  (cl-code-index:add-vector vs "doc1" #(1.0 0.0 0.0))
  (cl-code-index:vector-store-nearest-neighbors vs #(0.9 0.1 0.0) :limit 5))

;; Workspace indexing
(let ((ws (cl-code-index:make-workspace-index "/path/to/project/")))
  (cl-code-index:index-directory ws :patterns '("*.lisp") :recursive t)
  (cl-code-index:reindex-changed ws))
```

## Tests

```sh
sbcl --non-interactive --eval '(require :asdf)' \
  --eval '(asdf:test-system :cl-code-index)'
```

## License

MIT
