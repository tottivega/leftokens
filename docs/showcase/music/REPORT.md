# Rosace

**In one sentence:** a stained-glass rose window that *is* the music you are hearing, because the sound wave itself is the line that draws it.

![the thirteen-petalled window](preview.png)

## How to open it

Double-click `index.html`. It is one file of about 65 KB, needs no network and loads nothing. Sound starts at the first
touch, because browsers insist on that; until then the windows are already moving and the page says
"You are looking at a sound. Touch it, and you will hear it."

## What is there

- **The window.** The left channel moves a point of light sideways, the right channel up and down. The line is the last
  few hundredths of a second of the sound. Each pane is coloured by how many times the sound has wound around it.
- **The piece.** 32 chords, about two minutes, written for this. Every note is a circle, and every chord is tuned in whole
  numbers chosen so that the circles close into a window of 4, 5, 7, 11 or 13 petals. The metre follows: a chord of seven is
  played in sevens. The long melody notes fit the window; the passing notes do not, so they crack it and it heals.
  In the middle come the plain figures: one note is a circle, an octave a triangle, a fifth a five-pointed star, a fourth seven points, and so on.
  It plays three ways in turn (as written, nearly bare with an echo, full), with new glass colours each time.
- **The ring of small windows** is the score. Each is one chord, and lights up as it is played. Tap one to go there.
- **Touch the glass** to play. Outward is higher. Only notes that fit are offered (2 to 7 for each chord), so it flowers instead of breaking. Keys `A` to `;` also play.
- **"slow it down"** (or space) sinks the sound like a stopping tape until the window comes apart into turning wheels, one per note, with note names and the tuning.
- **"your name"**: every letter you type becomes a note that fits, so each name grows its own window and its own few bars of music.
  "keep it" saves it as a picture. The name also goes into the page address, so `index.html#Olivia` opens on Olivia's window. Nothing leaves the page.

Other files: `preview.png` (a real frame of the page at 1600 x 1000, buttons hidden), `LEDGER.md` (choices and costs), `work/` (sources and
test scripts; the page does not need it; `work/README.md` says how to run them again). The page is built by `work/build.py` from `work/engine.js` and `work/page.html`; `index.html` itself is readable and commented.

## No one has listened to this

I cannot hear. The sound has only been measured. Whether the music moves anybody is the thing to judge first.

## What I checked, and how

Everything in this section was run on the final file unless it says otherwise.

**Sound** (three full passes rendered without a speaker from `index.html`, `work/render.js` and `work/listen.py`):

| Question | Result |
|---|---|
| Does it clip? | No. Highest peak -5.8 dBFS |
| Is it ever silent when it should sound? | No. The quietest tenth of a second is about 7 dB under the median |
| Clicks at note starts and ends? | None found. Energy above 9 kHz never rises over -70 dB |
| Clicks while someone plays, jumps, slows and types at random? | One real fault found and fixed: the volume moved in small steps while slowing down. Now the places where a fault would sit look like any other sample |
| Is the harmony what was written? | Every chord tone is found within 6 cents of where it was meant |
| Is the rhythm what was written? | 91% of note starts within 8 ms of their pulse; the rest are deliberate (a lower voice 30 ms behind) |
| Range | About 90% of the audible energy is between 200 Hz and 1 kHz, about 5% above (it was about 3.5%; I brightened the plucks). Still soft and round, closer to a glass harp than a piano. **It could be called dull** |
| Harsh moments | Checked with a roughness model; two rubs were rewritten; nothing worse than an ordinary passing note is left |
| On one speaker | Nothing cancels |

**Picture and sound are the same numbers.** While it was playing, points of the line about to be drawn were compared with the samples sent to the left speaker:
they agree to 0.00000005. Exceptions, for honesty: each drawing of the window fades over about a twentieth of a second instead of vanishing, so the eye
sees a few on top of one another; the line is drawn thinner where it is crowded; in the slowed-down view and in a kept picture the window is computed from the chord's notes alone,
without melody or echo; and so are the small windows. `preview.png` is a single drawing, so it is a little crisper than the page in motion.

**Browsers.** Run for real in Chromium, Firefox and WebKit (the engine of Safari), from the file, with clicks, strokes, slowing, silence and jumps, and with the
buffers sent to the sound card examined: no page errors and no network requests. In one Chromium run shortly before the last change, one of 502 pieces of sound was sent late; none in the last runs.

**Slow machines.** All testing was on a shared computer drawing without a graphics card. The page lowers its own resolution until it keeps up,
and gives up the finer glass altogether if it must. There were 0, 1 and 2 short gaps in the sound per 20-second run (Firefox, Chromium, WebKit) in the last round (up to 5 in earlier, badly overloaded ones), after which it buffers further ahead.
Making the sound takes 2 to 6% of one processor core here. Without WebGL a simpler glass is drawn.

**Rough handling.** Resizing from 200 x 200 to 1800 x 300 while playing, losing the graphics context, keyboard only, names with accents, Cyrillic, Chinese, digits, blanks and emoji.
Rubbing the glass hard showed a real fault, now fixed: copies of one note piled up until they drowned the chord and the window went blank cream. A re-plucked string now replaces its old sound.
17,576 three-letter names give 17,576 different windows (run on an earlier version; that part has not changed since).

**Phone layout.** Measured at 360 x 680 and 320 x 480, idle, playing, slowed and with a name: one button lay partly under the name field (fixed, the very last change, layout only); nothing else overlaps or leaves the screen.

**Flashing.** Measured at 60 drawings a second against the usual accessibility rule (no more than three flashes in a second), from four places in the piece (three of them before the last changes to the tone), playing by itself and being rubbed hard:
no part of the window came near it. If the system asks for less motion, the glass changes about twelve times more slowly. This is a measurement by script, not a certificate.

## What I did not check

- Real Safari, a real iPhone or Android phone, or a real graphics card. WebKit on Linux is close to Safari but not the same.
- How it looks in motion to a person. I saw stills and measured the change between frames; I have not watched it move.
- The on-screen keyboard with "your name" on a phone. The layout moves up for it in theory; I could not try it.
- Whether the picture lines up with the sound over Bluetooth headphones. It uses the delay the browser reports, which is often wrong for those.

## Weak spots I know of

- Three of the busiest chords (the 9th, 12th and 26th) are the least clear windows, more so while passing notes sound over them. They are now played plainer than the rest, which helped but did not cure it.
- Brightness is two numbers in the `pluck` line of `work/engine.js` (`1.5` and `.55`). Twice as bright as the original was tried and measured well (`1.9` and `.45`), but crumpled the glass more. An ear should choose.
- The change from one window to the next takes up to about 0.4 seconds of unsettled glass.

## Originality

Everything is generated or written here: music, tuning, drawing, code and text. No samples, fonts, images or libraries. Text uses a book face already on the reader's computer.
Drawing sound on an oscilloscope is an old art, and the star figures of plain intervals have been known since the harmonographs of the nineteenth century. Choosing the harmony by the symmetry
of the window, and glazing it, is what I believe is this piece's own; I did not search for earlier examples.
