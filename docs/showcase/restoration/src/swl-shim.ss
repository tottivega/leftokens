;; swl-shim.ss -- a stand-in for the Scheme Widget Library (SWL), just large
;; enough to run Metacat 1.2 without changing a line of Metacat.
;;
;; The original program ran on SWL (Oscar Waddell et al., Indiana University),
;; which drove Tcl/Tk through a C library.  Neither exists in a browser.  This
;; file supplies, under the same names, the parts of SWL that Metacat uses:
;;   - green threads (thread-fork, thread-sleep, thread-break, message queues)
;;   - widget classes, `create', `send', `pack', `define-class'
;;   - swl:tcl-eval, which forwards Tk canvas commands to src/tk.js
;; It was written from Metacat's usage and SWL's documented behaviour; no SWL
;; code is copied.
;;
;; Part of the 2026 browser restoration of Metacat.  GPL v2 or later.

;;------------------------------------------------------------------
;; Talking to the host (JavaScript, or nothing at all when headless)

(define swl:host-send (lambda (str) (void)))	; string of records
(define swl:host-ask (lambda (str) ""))		; synchronous question
(define swl:headless? #t)

(define swl:out (open-output-string))
(define swl:out-count 0)
(define swl:flush
  (lambda ()
    (when (> swl:out-count 0)
      (set! swl:out-count 0)
      (let ((s (get-output-string swl:out)))
	(swl:host-send s)))))

(define swl:num->string
  (lambda (n)
    (cond
      ((fixnum? n) (number->string n))
      ((integer? n) (number->string (exact n)))
      (else (number->string (inexact n))))))

(define swl:field
  (lambda (x)
    (cond
      ((string? x) x)
      ((symbol? x) (symbol->string x))
      ((number? x) (swl:num->string x))
      ((widget? x) (number->string (widget-id x)))
      ((rgb? x) (rgb->hex x))
      ((font? x) (font-key x))
      ((eq? x #t) "1")
      ((eq? x #f) "")
      ((list? x) (swl:join (map swl:field x) ","))
      (else (format "~a" x)))))

(define swl:join
  (lambda (l sep)
    (if (null? l) ""
      (apply string-append (car l)
	(map (lambda (s) (string-append sep s)) (cdr l))))))

;; one record: fields separated by U+001F, terminated by U+001E
(define swl:tell
  (lambda (first . rest)
    (unless swl:headless?
      ;; the timer must not switch threads in the middle of a record
      (critical-section
	(display (swl:field first) swl:out)
	(for-each
	  (lambda (x) (write-char #\x1f swl:out) (display (swl:field x) swl:out))
	  rest)
	(write-char #\x1e swl:out)
	(set! swl:out-count (+ swl:out-count 1))
	(when (> swl:out-count 400) (swl:flush))))
    (void)))

(define swl:ask
  (lambda args
    (swl:flush)
    (swl:host-ask (swl:join (map swl:field args) "\x1f;"))))

;;------------------------------------------------------------------
;; Colours and fonts

(define-record-type rgb (fields r g b))
(define rgb->hex
  (lambda (c)
    (let ((h (lambda (n) (let ((s (number->string n 16))) (if (< n 16) (string-append "0" s) s)))))
      (string-append "#" (h (rgb-r c)) (h (rgb-g c)) (h (rgb-b c))))))

(define-record-type font (fields family size style key))

(define swl:make-font
  (lambda (family size style)
    (let* ((style (cond ((null? style) '()) ((symbol? style) (list style)) (else style)))
	   (style (filter (lambda (s) (memq s '(bold italic))) style))
	   (serif? (memq family '(times |times new roman|)))
	   (fam (cond (serif? "T") ((eq? family 'courier) "C") (else "H"))))
      (make-font family size style
	(string-append fam (if (memq 'bold style) "b" "-") (if (memq 'italic style) "i" "-")
	  (number->string size))))))

;; Font metrics were measured once from the real Tk 8.6 (tools/dump-metrics.sh)
;; so that text is laid out exactly as the original toolkit laid it out.
;; key -> #(linespace ascent widths-of-chars-32-to-126)
(define swl:metrics (make-hashtable string-hash string=?))

(define swl:font-metrics
  (lambda (f)
    (or (hashtable-ref swl:metrics (font-key f) #f)
	(let* ((key (font-key f)) (size (font-size f))
	       (try (lambda (n) (hashtable-ref swl:metrics
				  (string-append (if (char=? (string-ref key 0) #\C) "H" (substring key 0 1))
				    (substring key 1 3) (number->string n)) #f)))
	       ;; outside the measured range: use the nearest measured size
	       (m (if (> size 0)
		    (or (try size) (try (max 5 (min 40 size))))
		    (or (try size) (try (min -4 (max -72 size)))))))
	  (hashtable-set! swl:metrics key m)
	  m))))

(define swl:text-width
  (lambda (f str)
    (let* ((w (vector-ref (swl:font-metrics f) 2)) (n (string-length str)))
      (let loop ((i 0) (sum 0))
	(if (= i n) sum
	  (let ((c (- (char->integer (string-ref str i)) 32)))
	    (loop (+ i 1) (+ sum (if (<= 0 c 94) (vector-ref w c) (vector-ref w 0))))))))))

(define swl:font-families (lambda () '(times helvetica courier)))
(define swl:version "1.3")

;;------------------------------------------------------------------
;; Threads.  Real SWL had preemptive threads built on continuations and timer
;; interrupts; so does this.  The browser calls (swl:pump ms) over and over.

(define-record-type thread
  (fields name (mutable resume) (mutable wake) (mutable ready?)))

(define swl:threads-list '())
(define swl:current-thread #f)
(define swl:scheduler-k #f)
(define swl:slice-end 0)

(define swl:now			; milliseconds, as a flonum
  (lambda ()
    (let ((t (current-time 'time-monotonic)))
      (+ (* 1000.0 (time-second t)) (/ (time-nanosecond t) 1e6)))))

(define swl:make-thread!
  (lambda (name thunk)
    (let ((t (make-thread name thunk 0.0 #t)))
      (set! swl:threads-list (append swl:threads-list (list t)))
      t)))

;; leave the current thread, to be continued by calling resume
(define swl:switch-out
  (lambda ()
    (set-timer 0)
    (let ((k swl:scheduler-k)) (k 'switched))))

(define swl:suspend-until
  (lambda (wake)
    (call/cc
      (lambda (k)
	(let ((t swl:current-thread))
	  (thread-resume-set! t (lambda () (k (void))))
	  (thread-wake-set! t wake)
	  (swl:switch-out))))))

(define thread-self (lambda () swl:current-thread))

(define thread-sleep
  (lambda (ms)
    (when swl:current-thread
      (swl:suspend-until (+ (swl:now) (inexact ms))))))

(define thread-fork
  (lambda (thunk) (swl:make-thread! 'forked (lambda () (thunk) (thread-kill)))))

(define thread-kill
  (lambda ()
    (set! swl:threads-list (remq swl:current-thread swl:threads-list))
    (swl:switch-out)))

;; Make another thread run thunk now, then go on with whatever it was doing.
(define thread-break
  (lambda (t reason thunk)
    (if (eq? t swl:current-thread)
      (thunk)
      (let ((old-resume (thread-resume t)) (old-ready (thread-ready? t)) (old-wake (thread-wake t)))
	(thread-resume-set! t
	  (lambda ()
	    (thunk)
	    (thread-ready?-set! t old-ready)
	    (thread-wake-set! t old-wake)
	    (thread-resume-set! t old-resume)
	    (swl:switch-out)))
	(thread-wake-set! t 0.0)
	(thread-ready?-set! t #t)))))

(define-record-type msgq (fields name (mutable items) (mutable waiter)))
(define thread-make-msg-queue (lambda (name) (make-msgq name '() #f)))
(define thread-msg-waiting? (lambda (q) (not (null? (msgq-items q)))))
(define thread-send-msg
  (lambda (q m)
    (msgq-items-set! q (append (msgq-items q) (list m)))
    (when (msgq-waiter q)
      (thread-ready?-set! (msgq-waiter q) #t)
      (msgq-waiter-set! q #f))))
(define thread-receive-msg
  (lambda (q)
    (let loop ()
      (if (null? (msgq-items q))
	(begin
	  (msgq-waiter-set! q swl:current-thread)
	  (thread-ready?-set! swl:current-thread #f)
	  (swl:suspend-until 0.0)
	  (loop))
	(let ((m (car (msgq-items q))))
	  (msgq-items-set! q (cdr (msgq-items q)))
	  m)))))

(define swl:timer-ticks 2000)
(define swl:handle-timer
  (lambda ()
    (if (and swl:current-thread (> (swl:now) swl:slice-end))
      (swl:suspend-until 0.0)
      (set-timer swl:timer-ticks))))

(define swl:run-thread
  (lambda (t)
    (call/cc
      (lambda (return)
	(set! swl:scheduler-k return)
	(set! swl:current-thread t)
	(set-timer swl:timer-ticks)
	((thread-resume t))
	(set-timer 0)))
    (set! swl:current-thread #f)))

;; Run threads for about `budget' ms.  Returns the number of ms until something
;; needs doing (0 = call again at once, -1 = nothing to do until an event).
(define swl:pump
  (lambda (budget)
    (let ((end (+ (swl:now) budget)))
      (set! swl:slice-end end)
      (let loop ()
	(let ((now (swl:now)))
	  (let find ((l swl:threads-list) (soonest #f))
	    (cond
	      ((null? l)
	       (cond
		 ((not soonest) (swl:flush) -1)
		 ;; for very short sleeps it is quicker to wait right here
		 ((and (< (- soonest now) 3.0) (< soonest end))
		  (let spin () (when (< (swl:now) soonest) (spin)))
		  (loop))
		 (else (swl:flush) (max 0 (- soonest now)))))
	      ((not (thread-ready? (car l))) (find (cdr l) soonest))
	      ((<= (thread-wake (car l)) now)
	       (let ((t (car l)))
		 ;; round robin
		 (set! swl:threads-list (append (remq t swl:threads-list) (list t)))
		 (swl:run-thread t)
		 (if (< (swl:now) end) (loop) (begin (swl:flush) 0))))
	      (else
		(find (cdr l)
		  (if soonest (min soonest (thread-wake (car l))) (thread-wake (car l))))))))))))

;; The thread in which user-interface callbacks run, one after another.
(define swl:event-queue (thread-make-msg-queue 'events))
(define swl:event-loop
  (lambda ()
    (let loop ()
      (let ((thunk (thread-receive-msg swl:event-queue)))
	(call/cc
	  (lambda (k)
	    (set! swl:event-abort (lambda () (k (void))))
	    (thunk)))
	(loop)))))
(define swl:event-abort #f)
(define swl:event-thread #f)
(define swl:post (lambda (thunk) (thread-send-msg swl:event-queue thunk)))

;; The thread Metacat calls *repl-thread*.  When idle it waits for thread-break.
(define swl:repl-thread #f)
(define swl:repl-idle (lambda () (thread-ready?-set! swl:repl-thread #f) (swl:suspend-until 0.0)))

(define swl:reset		; replaces (reset): abandon the current job
  (lambda ()
    (cond
      ((eq? swl:current-thread swl:repl-thread)
       (thread-resume-set! swl:repl-thread (lambda () (let loop () (swl:repl-idle) (loop))))
       (thread-ready?-set! swl:repl-thread #f)
       (swl:switch-out))
      ((eq? swl:current-thread swl:event-thread) (swl:event-abort))
      (else (thread-kill)))))
(define reset swl:reset)

(define swl:start-threads
  (lambda ()
    (set! swl:repl-thread
      (swl:make-thread! 'repl (lambda () (let loop () (swl:repl-idle) (loop)))))
    (set! swl:event-thread (swl:make-thread! 'events swl:event-loop))
    (timer-interrupt-handler swl:handle-timer)
    (base-exception-handler
      (lambda (c)
	(display-condition c (console-output-port))
	(newline (console-output-port))
	(flush-output-port (console-output-port))
	(swl:tell 'error (call-with-string-output-port (lambda (p) (display-condition c p))))
	(if swl:current-thread (swl:reset) (void))))))

;;------------------------------------------------------------------
;; Widgets

(define-record-type swl-class (fields name base maker))
(define-record-type widget
  (fields id class (mutable parent) (mutable children) props (mutable methods)))

(define swl:next-id 0)
(define swl:widgets (make-eqv-hashtable))

(define-syntax swl:define-classes
  (syntax-rules ()
    ((_ (name base) ...) (begin (define name (make-swl-class 'name base #f)) ...))))

(swl:define-classes
  (<widget> #f) (<toplevel> <widget>) (<frame> <widget>) (<scrollframe> <widget>)
  (<canvas> <widget>) (<label> <widget>) (<button> <widget>) (<entry> <widget>)
  (<text> <widget>) (<scale> <widget>) (<scrollbar> <widget>) (<menu> <widget>)
  (<menu-item> <widget>) (<command-menu-item> <menu-item>) (<check-menu-item> <menu-item>)
  (<cascade-menu-item> <menu-item>) (<separator-menu-item> <menu-item>)
  (<font> #f) (<rgb> #f))

(define swl:subclass?
  (lambda (c d) (and c (or (eq? c d) (swl:subclass? (swl-class-base c) d)))))
(define isa?
  (lambda (x class) (and (widget? x) (swl:subclass? (widget-class x) class))))

(define swl:prop (lambda (w name) (hashtable-ref (widget-props w) name #f)))
(define swl:prop! (lambda (w name v) (hashtable-set! (widget-props w) name v)))

(define make (lambda (class . args) (apply swl:create class (append args (list '())))))

;; the name the JavaScript side knows a class by
(define swl:host-class-name
  (lambda (c)
    (if (swl-class-maker c)
      (swl:host-class-name (swl-class-base c))
      (let ((s (symbol->string (swl-class-name c)))) (substring s 1 (- (string-length s) 1))))))

(define swl:create
  (lambda (class . args+opts)
    (let* ((r (reverse args+opts)) (opts (car r)) (args (reverse (cdr r))))
      (cond
	((eq? class <font>) (apply swl:make-font args))
	((eq? class <rgb>) (apply make-rgb args))
	(else
	  (set! swl:next-id (+ swl:next-id 1))
	  (let ((w (make-widget swl:next-id class #f '() (make-eq-hashtable) '())))
	    (hashtable-set! swl:widgets swl:next-id w)
	    (let ((args
		    (if (swl-class-maker class)
		      (let-values (((base-args methods) (apply (swl-class-maker class) w args)))
			(widget-methods-set! w methods)
			base-args)
		      args)))
	      (if (eq? class <menu>)
		(begin
		  (swl:prop! w 'items (car args))
		  (swl:tell 'new w "menu" "")
		  (swl:tell 'items w (car args)))
		(let ((parent (if (null? args) #f (car args))))
		  (widget-parent-set! w parent)
		  (when parent (widget-children-set! parent (cons w (widget-children parent))))
		  (swl:tell 'new w (swl:host-class-name class) (or parent ""))))
	      (when (eq? class <scrollframe>)
		(for-each
		  (lambda (o)
		    (let ((sb (make-widget 0 <scrollbar> w '() (make-eq-hashtable) '())))
		      (swl:prop! sb 'orientation o)
		      (swl:prop! w o sb)))
		  '(horizontal vertical)))
	      (for-each (lambda (o) (apply swl:send w (car o) (cdr o))) opts)
	      ;; Tk calls a new scale's command once with its initial value, and Metacat
	      ;; depends on it: that is the only place its speed settings get defined.
	      (when (eq? class <scale>)
		(swl:post
		  (lambda () ((swl:prop w 'action) w (or (swl:prop w 'value) 0)))))
	      w)))))))

(define-syntax create
  (lambda (x)
    (define option
      (lambda (o)
	(syntax-case o ()
	  ((k v ...)
	   (let* ((s (symbol->string (syntax->datum #'k)))
		  (m (string->symbol (string-append "set-" (substring s 0 (- (string-length s) 1)) "!"))))
	     (with-syntax ((m (datum->syntax #'k m))) #'(list 'm v ...)))))))
    (syntax-case x ()
      ((_ class . rest)
       (let loop ((l #'rest) (args '()))
	 (syntax-case l ()
	   (() (with-syntax (((a ...) (reverse args))) #'(swl:create class a ... '())))
	   ((w opt ...) (and (identifier? #'w) (eq? (syntax->datum #'w) 'with))
	    (with-syntax (((a ...) (reverse args)) ((o ...) (map option #'(opt ...))))
	      #'(swl:create class a ... (list o ...))))
	   ((a . more) (loop #'more (cons #'a args)))))))))

(define-syntax send
  (syntax-rules () ((_ obj msg arg ...) (swl:send obj 'msg arg ...))))

(define-syntax send-base		; Metacat only passes on unhandled mouse presses
  (syntax-rules () ((_ self msg arg ...) (void))))

(define-syntax define-class
  (lambda (x)
    (syntax-case x ()
      ((k (name arg ...) (base barg ...) (_ivars (iv init) ...) _inherited _inheritable _private _protected
	 (_public (m formals b0 b1 ...) ...))
       (with-syntax ((self (datum->syntax #'k 'self)))
	 #'(define name
	     (make-swl-class 'name base
	       (lambda (self arg ...)
		 (let* ((iv init) ...)
		   (values (list barg ...)
		     (list (cons 'm (lambda formals b0 b1 ...)) ...)))))))))))

(define-syntax swl:options->alist
  (syntax-rules () ((_ (k v) ...) (list (cons 'k v) ...))))
(define-syntax pack
  (syntax-rules () ((_ w opt ...) (swl:pack w (swl:options->alist opt ...)))))

(define swl:pack
  (lambda (w opts)
    (let ((get (lambda (k d) (let ((e (assq k opts))) (if e (cdr e) d)))))
      (swl:prop! w 'packed #t)
      (swl:tell 'pack w (get 'side: 'top) (get 'fill: 'none) (get 'expand: #f) (get 'anchor: 'center)))))

(define show
  (lambda (w)
    (if (isa? w <toplevel>)
      (swl:tell 'show w)
      (unless (swl:prop w 'packed) (swl:pack w '())))))
(define hide
  (lambda (w)
    (if (isa? w <toplevel>)
      (swl:tell 'hide w)
      (begin (swl:prop! w 'packed #f) (swl:tell 'unpack w)))))

(define insert (lambda (w str) (swl:tell 'insert w str)))

;; #(k1 v1) style event-case, as used by the canvas mouse handler
(define-syntax event-case
  (syntax-rules (else modifier=)
    ((_ ((modifier= mods)) clause ...) (let ((m mods)) (swl:event-clauses m clause ...)))))
(define-syntax swl:event-clauses
  (syntax-rules (else)
    ((_ m) (void))
    ((_ m (else e ...)) (begin e ...))
    ((_ m (((s ...) ...) e ...) clause ...)
     (if (or (and (memq 's m) ...) ...) (begin e ...) (swl:event-clauses m clause ...)))))

;; A scrollbar exists when the scroll region is larger than what is visible.
(define swl:scrollbars
  (lambda (frame)
    (let ((c (find (lambda (w) (isa? w <canvas>)) (reverse (widget-children frame)))))
      (if (not c) '()
	(let ((region (or (swl:prop c 'scroll-region) '(0 0 0 0)))
	      (vw (or (swl:prop c 'visible-width) (swl:prop c 'width) 0))
	      (vh (or (swl:prop c 'visible-height) (swl:prop c 'height) 0)))
	  (append
	    (if (> (- (caddr region) (car region)) vw) (list (swl:prop frame 'horizontal)) '())
	    (if (> (- (cadddr region) (cadr region)) vh) (list (swl:prop frame 'vertical)) '())))))))

(define swl:setters (make-eq-hashtable))	; set-foo! -> foo
(define swl:getters (make-eq-hashtable))	; get-foo -> foo
(define swl:strip
  (lambda (table msg prefix suffix)
    (or (hashtable-ref table msg #f)
	(let* ((s (symbol->string msg)) (n (string-length s))
	       (p (string-length prefix)) (q (string-length suffix))
	       (v (if (and (> n (+ p q)) (string=? (substring s 0 p) prefix)
			   (string=? (substring s (- n q) n) suffix))
		    (string->symbol (substring s p (- n q))) 'no)))
	  (hashtable-set! table msg v)
	  v))))

(define swl:send
  (lambda (w msg . args)
    (cond
      ((widget? w)
       (let ((m (assq msg (widget-methods w))))
	 (if m (apply (cdr m) args) (swl:widget-send w msg args))))
      ((font? w)
       (case msg
	 ((get-family) (font-family w))
	 ((get-size) (font-size w))
	 ((get-style) (font-style w))
	 ((get-actual-values) (values (font-family w) (font-size w) (font-style w)))
	 (else (error 'send "unknown font message ~s" msg))))
      (else (error 'send "~s is not a widget (message ~s)" w msg)))))

(define swl:widget-send
  (lambda (w msg args)
    (case msg
      ((raise lower set-focus delete-all vscroll select-range set-view!)
       (unless (= (widget-id w) 0) (apply swl:tell msg w args)))
      ((insert) (swl:tell 'insert w (car args)))
      ((set-geometry!) (swl:tell 'geometry w (car args)))
      ((get-geometry) (if swl:headless? "100x100+0+0" (swl:ask 'geometry w)))
      ((get-width)
       (if (isa? w <scrollbar>) 15
	 (if swl:headless? (or (swl:prop w 'width) 0) (string->number (swl:ask 'width w)))))
      ((get-height)
       (if (isa? w <scrollbar>) 15
	 (if swl:headless? (or (swl:prop w 'height) 0) (string->number (swl:ask 'height w)))))
      ((get-string) (if swl:headless? "" (swl:ask 'string w)))
      ((get-parent) (widget-parent w))
      ((get-menu-items) (swl:prop w 'items))
      ((for-children)
       (if (isa? w <scrollframe>)
	 (for-each (car args) (append (swl:scrollbars w) (widget-children w)))
	 (for-each (car args) (widget-children w))))
      ((set-scroll-region!)
       (swl:prop! w 'scroll-region args)
       (apply swl:tell 'prop w 'scroll-region args))
      ((destroy)
       (when (hashtable-ref swl:widgets (widget-id w) #f)
	 (let ((h (swl:prop w 'destroy-request-handler)))
	   (when (or (not h) (h w))
	     (swl:forget w)
	     (swl:tell 'destroy w)))))
      ((configure mouse-press) (void))
      (else
	(let ((setter (swl:strip swl:setters msg "set-" "!")))
	  (if (not (eq? setter 'no))
	    (begin
	      (swl:prop! w setter (car args))
	      (unless (procedure? (car args)) (apply swl:tell 'prop w setter args)))
	    (let ((getter (swl:strip swl:getters msg "get-" "")))
	      (if (eq? getter 'no)
		(error 'send "unknown message ~s to ~s" msg (swl-class-name (widget-class w)))
		(swl:prop w getter)))))))))

(define swl:forget
  (lambda (w)
    (hashtable-delete! swl:widgets (widget-id w))
    (for-each swl:forget (widget-children w))))

;;------------------------------------------------------------------
;; Tcl.  Metacat calls Tk directly only for canvas commands.

(define swl:tcl->scheme (lambda (x) x))
(define swl:sync-display (lambda () (void)))
(define swl:screen-size '(1280 . 1024))
(define swl:screen-width (lambda () (car swl:screen-size)))
(define swl:screen-height (lambda () (cdr swl:screen-size)))

(define swl:arg-after
  (lambda (key args) (let ((m (memq key args))) (and m (cadr m)))))

(define swl:tcl-eval
  (lambda (win cmd . args)
    (case cmd
      ((bbox)			; of a text item just created on the hidden canvas
       (let* ((item (car args)) (m (swl:font-metrics (cdr item))))
	 ;; Tk pads the bounding box of text by one pixel left and right
	 (list -1 0 (+ 1 (swl:text-width (cdr item) (car item))) (vector-ref m 0))))
      ((canvasx) (if swl:headless? "0.0" (swl:ask 'canvasx win (car args))))
      ((canvasy) (if swl:headless? "0.0" (swl:ask 'canvasy win (car args))))
      ((create)
       (if (eq? win *hidden-canvas*)
	 (cons (swl:arg-after '-text args) (swl:arg-after '-font args))
	 (begin (apply swl:tell 'c win cmd args) #f)))
      (else (unless (eq? win *hidden-canvas*) (apply swl:tell 'c win cmd args)) #f))))

;; "Save commentary to file": the program writes an ordinary file; the browser
;; then offers it as a download.
(define swl:pending-download #f)
(define-syntax swl:file-dialog
  (syntax-rules ()
    ((_ title mode opt ...) (begin (set! swl:pending-download "metacat-commentary.txt") swl:pending-download))))
(define swl:offer-download
  (lambda ()
    (when swl:pending-download
      (let ((f swl:pending-download))
	(set! swl:pending-download #f)
	(when (file-exists? f)
	  (swl:tell 'download f (call-with-input-file f get-string-all)))))))

;;------------------------------------------------------------------
;; Events from the host.  Each is a string: type, widget id, arguments.

(define swl:split
  (lambda (s ch)
    (let loop ((i (- (string-length s) 1)) (end (string-length s)) (acc '()))
      (cond
	((< i 0) (cons (substring s 0 end) acc))
	((char=? (string-ref s i) ch) (loop (- i 1) i (cons (substring s (+ i 1) end) acc)))
	(else (loop (- i 1) end acc))))))

(define swl:handle-event
  (lambda (str)
    (let* ((f (swl:split str #\x1f))
	   (type (string->symbol (car f)))
	   (w (hashtable-ref swl:widgets (or (string->number (cadr f)) -1) #f))
	   (args (cddr f)))
      (case type
	((eval) (swl:eval-string (car args)))
	((mouse)
	 (when w
	   (swl:post
	     (lambda ()
	       (swl:send w 'mouse-press (string->number (car args)) (string->number (cadr args))
		 (map string->symbol (swl:split (caddr args) #\,)))))))
	((configure)
	 (when w
	   (let ((cw (string->number (car args))) (ch (string->number (cadr args))))
	     (swl:prop! w 'visible-width cw)
	     (swl:prop! w 'visible-height ch)
	     ;; Tk reports the size including the one-pixel focus border
	     (swl:post (lambda () (swl:send w 'configure (+ cw 2) (+ ch 2)))))))
	((action)
	 (when w
	   (swl:post
	     (lambda ()
	       (when (isa? w <check-menu-item>) (swl:prop! w 'selected (not (swl:prop w 'selected)))
		 (swl:tell 'prop w 'selected (swl:prop w 'selected)))
	       (let ((a (swl:prop w 'action)))
		 (when a (apply a w (map string->number args))))
	       (swl:offer-download)))))
	((close) (when w (swl:post (lambda () (swl:send w 'destroy)))))
	(else (void))))))

(define swl:eval-string			; typed into the repl window
  (lambda (str)
    (thread-break swl:repl-thread #f
      (lambda ()
	(let ((p (open-input-string str)) (out (console-output-port)))
	  (let loop ()
	    (let ((x (read p)))
	      (unless (eof-object? x)
		(let ((v (interpret x)))
		  (unless (eq? v (void)) (pretty-print v out)))
		(loop))))
	  (flush-output-port out))))))
