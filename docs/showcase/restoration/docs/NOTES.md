# Restoration notes: what was broken, what I did

## The shape of it

```
 Marshall's 44 .ss files, unmodified            vendor/dl/Metacat/
 ------------------------------------------------------------------
 stand-in for SWL: threads, widgets, `send'     src/swl-shim.ss   (Scheme, new)
 Chez Scheme 10.2 kernel + bytecode as wasm     built by tools/
 small Tk: canvas, packer, menus, windows       src/tk.js         (JavaScript, new)
 the browser
```

`metacat.ss`, the loader each user had to edit, is the one original file not executed: the build reads its list of
files and supplies the settings (`tools/compile.ss`).

Marshall had made this possible. In porting from SGL he pushed all drawing through one procedure, `tcl-eval`, using about a dozen
Tk canvas commands. So the dead layer could be replaced underneath without touching the program.

## What had to be rebuilt

- **Threads.** SWL had its own preemptive threads made of continuations and timer interrupts. So does the stand-in. A browser
  page may not block, so Scheme runs in slices of 14 ms and its whole state is a continuation in between.
- **Text measurement.** Metacat lays out its windows by asking Tk how wide text is. Browsers measure differently, so I measured
  every font size in real Tk 8.6 once (`tools/dump-metrics.sh`) and use that table. Letters are drawn one by one at Tk's positions.
- **Speed.** Chez's portable bytecode, interpreted in WebAssembly, was slow (thesis Run 2: 4.7 s). Translating the bytecode to C
  first ("pbchunks") made it 2.5 s. The cost is size: the page is 8 MB.

## Traps, for whoever does this next

- Tk calls a slider's action once when the slider is created. Metacat depends on it: that is the *only* place `%flash-pause%`
  is ever defined.
- Metacat erases a shape by redrawing it in the background colour. With a browser's antialiasing that leaves ghosts, so the
  stand-in also removes the shape being erased.
- It recolours a line by drawing the same line again on top. Smoothed lines let the old colour through, so only the topmost of identical
  lines is drawn (`hiddenByTwin` in `src/tk.js`).
- A timer interrupt halfway through writing a message to the page corrupts it. Messages are written with interrupts off.
- Portable bytecode without libffi can only call C functions of certain shapes. Hence the two-step `host_ask`/`host_answer`.
- The first problem of a session on the *original* stack is drawn while its windows are still settling, in another
  thread. Comparisons have to wait a few seconds first.

## Known differences from the original

1. While running, the input box shows green "running..." on black, as the program asks. Tk 8.6 overrides those colours with grey when
   a box is disabled.
2. Windows have a default arrangement and shrink to fit the screen, using Metacat's own `(setup scale)`. The original left placement to the
   window manager. Add `#scale=100` to the address for full size.
3. Additions that are not Metacat: the About panel, the bar at the bottom, window frames. "Scheme prompt" stands in for SWL's repl window.
4. The Control Panel cannot be closed (that quit the program).
5. "Save commentary" downloads a file instead of opening a save dialog.
6. Buttons and scrollbars imitate classic Tk; they are not pixel copies.
7. If Metacat halts on a bug of its own (next section), the bar at the bottom says so and offers "Carry on". In the original
   the buttons simply stay disabled (read from its code, not seen on screen).
8. Sines, cosines and the like still differ from Linux's in the last binary digit about once in a thousand (it was once in thirty before
   they were computed in quad precision, `src/host.c`). That could in principle move a dot by one pixel. It happened in at least 5 of the 69 comparison
   problems before that change, and in none since.

## A bug in the original, left as it is

Now and then Metacat stops with `Ooops: bad message "get-all-descriptors" sent to object of type workspace-string`. When it hits a snag it
collects the concepts involved from the objects in the snag (`trace.ss`, `get-snag-concept-pattern`). Letters and groups can answer
`get-all-descriptors` (`workspace-objects.ss`), but the object can also be a whole string, and strings cannot. Version 1.0 from 2003 has the same code.
To see it: `mno nno accccc 280073561`, which halts after 1819 codelets, on the original stack too.
I did not repair it: the point was to run Marshall's program as he left it. A repair is probably one method in `workspace-strings.ss`, but
what a string should answer is for him to say.
