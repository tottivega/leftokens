wm withdraw .
puts "scaling [tk scaling] [winfo fpixels . 1i]"
foreach {f s st} {helvetica 8 bold helvetica 8 italic helvetica 10 bold helvetica 10 normal helvetica 12 bold helvetica 14 bold times 8 italic times 12 normal times 18 bold times 24 normal helvetica 18 {bold italic} helvetica 34 bold times 34 {bold italic} times 7 italic} {
 set F [list $f $s {*}$st]
 puts "$f $s $st: [font metrics $F] | w(Metacat)=[font measure $F Metacat] w(M)=[font measure $F M] w(abc -> abd)=[font measure $F {abc -> abd}] | [font actual $F]"
}
canvas .c; set i [.c create text 0 0 -text "Metacat" -anchor nw -font {helvetica 12 bold}]; puts "bbox [.c bbox $i]"
exit
