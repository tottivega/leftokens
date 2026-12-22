(load (string-append *drv-root* "tests/trace-driver.ss"))
(drv-main (list (list "run1" run1 1)))
(exit)
