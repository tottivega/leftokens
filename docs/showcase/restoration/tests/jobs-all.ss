;; Every seeded problem in Metacat's own demo menu (demos.ss), plus its commented-out extras.
(load (string-append *drv-root* "tests/trace-driver.ss"))
(drv-main
  (list
    (list "run1" run1 1) (list "run2" run2 1) (list "run3" run3 1) (list "run4" run4 1)
    (list "run5" run5 1) (list "run6" run6 1) (list "run7" run7 3) (list "run8" run8 3)
    (list "abc-xyd" abc-xyd 1) (list "abc-wyz" abc-wyz 1) (list "abc-dyz" abc-dyz 1)
    (list "rst-xyu" rst-xyu 1) (list "rst-wyz" rst-wyz 1) (list "abc-mrrkkk" abc-mrrkkk 1)
    (list "eqe-baaab" eqe-baaab 1) (list "eqe-aaabaaa" eqe-aaabaaa 1) (list "eqe-qeeeq" eqe-qeeeq 2)
    (list "fig5.4-top" fig5.4-top 2) (list "fig5.4-bottom" fig5.4-bottom 2) (list "fig5.5-bottom" fig5.5-bottom 2)
    (list "fig5.7" fig5.7 1) (list "fig5.8" fig5.8 1) (list "fig5.10" fig5.10 2) (list "fig5.11" fig5.11 2)
    (list "misc1" misc1 1) (list "misc2" misc2 1) (list "misc3" misc3 3) (list "misc4" misc4 2) (list "misc5" misc5 3)))
(exit)
