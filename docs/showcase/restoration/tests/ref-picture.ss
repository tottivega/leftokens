;; The ORIGINAL stack: run a problem, with windows placed where the restoration places them,
;; and hold still for a photograph.  Uses *pic-problem*.
(setup)
(define pic-place
  (lambda (x y w) (if w (tell w 'set-position x y))))
(tell *control-panel* 'set-position 0 24)
(pic-place 406 24 *temperature-window*) (pic-place 0 235 *comment-window*)
(pic-place 327 235 *memory-window*) (pic-place 614 24 *workspace-window*)
(pic-place 1426 24 *coderack-window*) (pic-place 1668 24 *vertical-themes-window*)
(pic-place 614 660 *slipnet-window*) (pic-place 1276 660 *top-themes-window*)
(pic-place 1276 836 *bottom-themes-window*) (pic-place 614 1020 *trace-window*)
(pause 4000)
(speed-slider-action #f 100)
(define break (lambda () (pause 1000) (system (format "ffmpeg -loglevel error -y -f x11grab -video_size 1900x1130 -i $DISPLAY -frames:v 1 ~a.png" *drv-out*)) (exit)))
(tell *control-panel* 'update-current-problem run1)
(tell *control-panel* 'switch-to-run-mode)
(apply init-mcat (tell *control-panel* 'get-current-problem))
(run-mcat)
