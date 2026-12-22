;; Loaded after metacat.ss, both on the author's original stack and on the restoration.
;; Runs seeded problems to completion and writes a trace that must be IDENTICAL in both:
;;   - every codelet run, in order, with the temperature
;;   - every canvas command the graphics code issues (the picture, as a list of strokes)
;;   - the commentary text
;; Needs *drv-out* (output file prefix) and *drv-jobs* (list of (name tokens number-of-stops)).

(define *drv-log* #f)
(define *drv-draw* #f)
(define *drv-draw-count* 0)
(define *drv-k* #f)

(define drv-now (lambda () (let ((t (current-time))) (+ (time-second t) (/ (time-nanosecond t) 1e9)))))

;; log canvas commands.  Widgets print differently in each system, so the
;; canvas is identified by its size-independent creation number.
(define *drv-canvases* '())
(define drv-canvas-id
  (lambda (c)
    (let ((e (assq c *drv-canvases*)))
      (if e (cdr e)
	(let ((n (length *drv-canvases*)))
	  (set! *drv-canvases* (cons (cons c n) *drv-canvases*))
	  n)))))
(define drv-arg
  (lambda (a)
    (cond
      ((symbol? a) (symbol->string a))
      ((string? a) (format "~s" a))
      ((and (number? a) (exact? a)) (number->string a))
      ((number? a) (format "~a" (/ (round (* 1000 a)) 1000)))
      (else "_"))))		; colours and fonts are objects
(define *drv-real-tcl-eval* tcl-eval)
(define drv-wrap-tcl!
  (lambda ()
    (set! tcl-eval
      (lambda args
	(if *drv-draw*
	  (begin
	    (set! *drv-draw-count* (+ 1 *drv-draw-count*))
	    (fprintf *drv-draw* "~a" (drv-canvas-id (car args)))
	    (for-each (lambda (a) (fprintf *drv-draw* " ~a" (drv-arg a))) (cdr args))
	    (fprintf *drv-draw* "\n")))
	(apply *drv-real-tcl-eval* args)))))

(define step-mcat
  (lambda ()
    (let ((codelet (tell *coderack* 'choose-codelet)))
      (if *drv-log*
	(fprintf *drv-log* "~a ~a ~a\n" *codelet-count*
	  (tell codelet 'get-codelet-type-name) *temperature*))
      (tell codelet 'run)
      (set! *codelet-count* (+ 1 *codelet-count*))
      (if (and *drv-cap* (>= *codelet-count* *drv-cap*)) (*drv-k* (quote capped)))
      'done)))

(define *drv-stops-left* 0)
(define *drv-cap* #f)		; stop a run after this many codelets
(define break
  (lambda ()
    (set! *drv-stops-left* (- *drv-stops-left* 1))
    (fprintf *drv-log* "STOP at ~a temperature ~a\n" *codelet-count* *temperature*)
    (if (<= *drv-stops-left* 0) (*drv-k* 'done) 'continue)))

;; Metacat ends a run this way when it trips over one of its own bugs.  Log it and go on with the next problem.
(define report-error-and-halt
  (lambda (message object)
    (fprintf *drv-log* "HALTED at ~a: ~a sent to ~a\n" *codelet-count* (2nd message) (tell object 'object-type))
    (*drv-k* 'halted)))

(define drv-run
  (lambda (name tokens stops)
    (let ((t0 (drv-now)))
      (set! *drv-log* (open-output-file (format "~a.~a.trace" *drv-out* name) 'truncate))
      (set! *drv-draw* (open-output-file (format "~a.~a.draw" *drv-out* name) 'truncate))
      (set! *drv-draw-count* 0)
      (set! *drv-stops-left* stops)
      (tell *memory* 'clear)	; "the Episodic Memory should be cleared at the beginning of each run"
      (tell *control-panel* 'update-current-problem tokens)
      (call/cc
	(lambda (k)
	  (set! *drv-k* k)
	  (apply init-mcat (tell *control-panel* 'get-current-problem))
	  (run-mcat)))
      (fprintf *drv-log* "COMMENTARY\n")
      (for-each (lambda (l) (fprintf *drv-log* "~a\n" l)) (tell *comment-window* 'get-lines))
      (close-output-port *drv-log*) (close-output-port *drv-draw*)
      (let ((n *codelet-count*) (d *drv-draw-count*))
	(set! *drv-log* #f) (set! *drv-draw* #f)
	(let ((op (open-output-file (format "~a.summary" *drv-out*) 'append)))
	  (fprintf op "~a ~s: ~a codelets, ~a canvas commands, ~a s\n" name tokens n d
	    (/ (round (* 10 (- (drv-now) t0))) 10))
	  (close-output-port op))))))

(define drv-main
  (lambda (jobs)
    (setup)
    (pause 4000)		; let the start-up resize and slider events settle
    (speed-slider-action #f 100)
    (set! %flash-pause% 0)
    (drv-wrap-tcl!)
    (for-each (lambda (j) (drv-run (car j) (cadr j) (caddr j))) jobs)))
