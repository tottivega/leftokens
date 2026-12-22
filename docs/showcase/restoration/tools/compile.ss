;; Compiles the shim and the UNMODIFIED Metacat sources to portable bytecode, one boot file.
;;   scheme --script tools/compile.ss <root/>
(define c:root (car (command-line-arguments)))
(define c:src (string-append c:root "vendor/dl/Metacat/"))
(define c:out (string-append c:root "build/so/"))
(define c:n 0)
(define c:sos '())
(define c:compile
  (lambda (f)
    (set! c:n (+ c:n 1))
    (let ((so (format "~a~a.so" c:out c:n)))
      (compile-file f so)
      (load so)
      (set! c:sos (cons so c:sos)))))
(generate-inspector-information #f)
(generate-procedure-source-information #f)
(enable-cross-library-optimization #f)

;; The settings that metacat.ss asks each user to edit:
(with-output-to-file (string-append c:out "config.ss")
  (lambda ()
    (for-each pretty-print
      '((define *platform* 'linux)
	(define *metacat-directory* "/")
	(define *file-dialog-directory* "/")
	(define *tcl/tk-version* 8.6)
	(define *tcl/tk-version-8_3?* #t))))
  'truncate)

(c:compile (string-append c:root "src/swl-shim.ss"))
(c:compile (string-append c:root "src/metrics.ss"))
(c:compile (string-append c:out "config.ss"))
;; the files metacat.ss loads, in its order
(define c:files
  (let ((p (open-input-file (string-append c:src "metacat.ss"))))
    (let loop ((acc '()))
      (let ((x (read p)))
	(cond ((eof-object? x) (reverse acc))
	  ((and (pair? x) (eq? (car x) 'load)) (loop (cons (cadr x) acc)))
	  (else (loop acc)))))))
(for-each (lambda (f) (c:compile (string-append c:src f))) c:files)
(c:compile (string-append c:root "src/host.ss"))
(apply make-boot-file (string-append c:root "build/metacat.boot") '("petite") (reverse c:sos))
