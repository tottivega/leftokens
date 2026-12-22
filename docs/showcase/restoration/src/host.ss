;; host.ss -- last file in the boot image: connects the shim to the page.
;; Part of the 2026 browser restoration of Metacat.  GPL v2 or later.

(define host:start
  (lambda (width height scale)
    (set! swl:headless? #f)
    (set! swl:host-send (foreign-procedure "host_send" (string) void))
    (let ((ask (foreign-procedure "host_ask" (string) int))
	  (answer (foreign-procedure "host_answer" (u8*) void)))
      (set! swl:host-ask
	(lambda (str)
	  (let* ((n (ask str)) (buf (make-bytevector n)))
	    (if (= n 0) "" (begin (answer buf) (utf8->string buf)))))))
    (set! swl:screen-size (cons width height))
    (current-eval interpret)
    (swl:start-threads)
    (thread-break swl:repl-thread #f
      (lambda ()
	(setup scale)
	(swl:tell 'ready)))))

(define host:pump (lambda (ms) (inexact (swl:pump ms))))

(define host:event
  (lambda (str)
    (let ((f (swl:split str #\x1f)))
      (cond
	((string=? (car f) "start") (apply host:start (map string->number (cdr f))))
	;; used by the automated tests: run a Scheme file headless in this same image
	((string=? (car f) "headless")
	 (swl:start-threads)
	 (current-eval interpret)
	 (thread-break swl:repl-thread #f
	   (lambda () (load (cadr f)) (printf "HEADLESS-DONE~n"))))
	(else (swl:handle-event str))))))
