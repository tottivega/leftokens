# Sundowning

**In plain words:** a poem in glass letters on a sunlit wall, where at noon the shadows spell a
carer's note about an old woman, and as the sun goes down the same shadows slide apart and spell
what she says.

**Open it:** double-click `index.html`. One file, 51 KB, no network. `preview.png` is the still.
`preview-moving.webp` (2 MB, about 16 seconds, loops) is a film of the real page, for places that cannot run it.

## What you will see

- At noon each shadow lies behind its own letter and you read a note left for whoever is sitting
  with her tonight: *she may bite / it hurts / she hums / do not say no*.
- The sun drops. The shadows slide away from the glass, scatter, and settle at sundown into other
  words: *this is not my house but those are my hands*. About nine seconds, the first time.
- There are three notes (June, October, January), then a day of light on an empty wall, then it
  starts again. A little under two minutes in all.
- **It answers you.** Drag anywhere, or drag the small sun, and you hold the light. Let go and it
  goes down anyway. Tap to hurry it on. Point at a word, or press and hold one on a phone, and
  thin lines show which letters of the note it was made from. Arrow keys, Home, End and Enter work.
- Once each sundown it shows you this itself, for one word: *mother*, from the letters of *moved her* and
  *hymn at*. On a phone, where both readings do not fit, the view steps back from the wall to do it.

"Sundowning" is the clinical word for the confusion that comes on at dusk in dementia.

## The words, with every effect turned off

| The note | The same letters at sundown |
|---|---|
| i moved her shoes / a hymn at one / tea at eight | my mother is at the gate and i have one shoe |
| she may bite / it hurts / she hums / do not say no | this is not my house but those are my hands |
| heating on / she is sad by ten / she will not know me | be kind to the woman in the glass she is only new |
| fold the towels / a walk at ten / she fibs / hum | but the note has walked off the wall miss |
| | |
| he was a sailor / i am late / the doctor rings after ten | all the coats on the stairs are waiting for me dear |
| she fell in may / bolt the shed / heating on / no oven | no somebody has left the evening on in the hall |
| a story after two / she hits / her knives are in the tin | so they have taken the stairs in for the winter sir |
| he died at noon / she shouts in bed / bolt the gate | but no one has told the bees he is dead tonight |
| | |
| so long a night / she hummed at one / i was there at dawn | and the woman in the glass has gone without me dear |
| she had the key at one / i let nobody in / let us know | the bees think he is not dead only late you know |
| i washed the tin / do have her photos / no more notes | then the door is open and i have two shoes mother |

## How it was made

- **The rule.** A letter stands at some distance from the wall. The sun leans; its shadow lands at
  *position + distance x lean*. Each letter's distance is chosen once, so that it is right at noon and
  right again at sundown. Nothing is swapped, faded or added on the way. That is only possible if each
  sundown line is an exact anagram of its note line, so every line is. 414 letters, none spare.
- **The words.** I wrote sets of sentences with interchangeable parts: plausible things a carer would
  write, plausible things she would say. A program (`words/`) searched the combinations for pairs that
  use identical letters. I chose from long lists of mostly silly matches, changed the targets, finished
  some by hand and set the order. No language model scored or completed lines inside that program.
- **The picture.** The wall, window, tree and glass are all drawn by code when the page opens.

## What I checked, and how

| Check | Result |
|---|---|
| Every pair is an exact anagram; the build stops if not, and a second script re-reads the finished file | all 11 pass |
| Positions computed from *x + distance x lean* spell both readings; every distance is positive | all pass |
| Chromium: dragging, releasing, tapping, keys, reduced motion, no JavaScript | all pass |
| Chromium as a phone, with touch events: press and hold a word, drag, the step back, turning the phone | all pass |
| Eight phone and tablet sizes, 320 to 768 wide: the traced word and all its threads are on screen | all pass |
| WebKit (the engine in Safari), Linux build: the same interaction checks, and watched live at phone size | all pass |
| Firefox: noon, sundown and the phone step back looked at, **using the fallback renderer only** (see below) | works |
| Shapes looked at: 375x667, 390x844, 667x375, 740x360, 820x1180, 844x390, 1200x480, 1280x640, 1440x900, 1920x1080, 2560x1300 | fine |
| Timing, first visit: note readable at about 1 s, starts to move at 4.6 s, sundown words formed at about 9 s | measured |
| Network requests | none |

All the Chromium checks were run on the exact `index.html` here. After the WebKit run, one line of the poem changed
(the second line of the third note) and nothing else, so WebKit has not seen that line. Firefox was looked at just
before the last small edits to the code (its glass letters moved half a pixel). The film was made just before them too; they do not
change anything it shows. WebKit needs system libraries: `tools/libs.sh` fetches them without root on Ubuntu.

To run them again (downloads a test browser, about 100 MB, the first time):

```
uv run --no-project --with playwright playwright install --only-shell chromium
uv run --no-project --with playwright python tools/verify.py
uv run --no-project --with playwright python tools/touch.py chromium
uv run --no-project --with playwright python tools/finger.py
uv run --no-project --with playwright python tools/phones.py
```

### Found and fixed along the way

- At sundown the sun kept creeping, so on a phone a few letters sat a pixel or two out of place late in the wait.
  They now lock while the words are being read.
- Arrow keys did nothing until the sun had been focused with Tab. They now work straight away.
- On a phone nothing showed that the two texts share their letters. The view now steps back and traces a word:
  usually the same ones as on a laptop. (A first version could only manage *not* and *the*.)
- With "reduce motion" on, no word was ever traced. Now one is, as a still view.
- The third note said *do take the doll / best honey in a tin / she knew you*, which no carer would write. It now says
  *she had the key at one / i let nobody in / let us know*, from the same 38 letters.

## What I did not check

- **Firefox with a graphics card.** The sandbox gave Firefox no WebGL, so it used the simpler 2D
  renderer I wrote for machines without it. The main renderer is plain WebGL 1 and should work there,
  but I have not seen it. Worth ten seconds of your time.
- **Real phones, real Safari on a Mac or iPhone, and real frame rates.** Everything ran on a software
  renderer. The page lowers its own resolution if frames are slow; that did trigger in WebKit here.
- No one with experience of dementia care has read it. If it goes on a public page, that is worth doing.

## Known limits

- On a narrow phone the type is about 16 px, because an anagram line cannot be broken in two without
  breaking the optics. It is smaller still, 11 to 13 px, for the few seconds of the step back.
- There is no comma or capital anywhere: 26 letters, nothing else, because a comma would need a partner too.
- With "reduce motion" set, the sun does not move by itself. Tapping steps through the poem.
- If the browser has neither WebGL nor canvas, or no JavaScript, the poem appears as plain text.
  Screen readers get that text too.

## Files

- `index.html`, `preview.png`, `preview-moving.webp`: the piece, its still, and its film (made by `tools/moving.py`)
- `src/`: poem, engine, template, build script. Rebuild with
  `uv run --no-project --with fonttools,brotli python src/build.py`
- `words/`: the anagram search and the sentence sets, as working files (needs numpy and wordfreq; its long
  output lists and environment were deleted). `tools/`: the checks and screenshot scripts
- `fonts/`: the original typeface file the build cuts down
- `FONT-LICENCE.txt`: the typeface is Newsreader (SIL Open Font License 1.1), cut down to a to z and
  embedded. The licence is also inside `index.html`. Everything else was written or drawn here.
- `LEDGER.md`: directions considered, plan, costs
