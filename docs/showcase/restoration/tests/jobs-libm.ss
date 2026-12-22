;; Does the maths library agree to the last bit?  Writes ten functions over a grid.
(let ((p (open-output-file (format "~a.libm" *drv-out*) 'truncate)))
  (do ((i 1 (+ i 1))) ((> i 20000))
    (let ((x (* i 0.0031415926)))
      (fprintf p "~s ~s ~s ~s ~s ~s ~s ~s ~s ~s\n" i (sin x) (cos x) (atan x) (sqrt x) (expt x 5/3)
        (tan x) (acos (/ x 63.0)) (exp (- x)) (log x))))
  (close-output-port p))
(let ((p (open-output-file (format "~a.summary" *drv-out*) 'truncate))) (close-output-port p))
