Verdict: impressive

A carer's note in glass letters on a sunlit wall. As the sun sets, each letter's shadow slides away and the same letters spell what the woman with dementia says. The idea, the constraint and the subject need each other, it looks lovely, and nearly every claim I re-tested was true. The weak spots are some padding in the lines, a payoff that arrives right at the end of the ten-second window, and a phone version that shows less of the trick. None is a reason not to use it.

## Findings, most important first

**1. The form carries the meaning, and the trick is honest.**
I read the engine and recounted the letters in `index.html` with my own script. All 11 pairs are exact anagrams, 414 letters in total, as claimed. Shadows are drawn at position + distance x lean, with no swapping of letters. The instructions about her and her own voice are literally the same material. That answers "something a page cannot do" better than an animated poem would.

**2. The best lines are really good printed plainly; about half carry some filler.**
- Strong: "this is not my house but those are my hands", "be kind to the woman in the glass she is only new", "no somebody has left the evening on in the hall". The shoe that goes from one to two and the "no more notes" ending give it a real arc.
- Weaker: five of the 11 sundown lines end in a form of address (miss, dear, sir, dear, mother), and another ends in "you know". The search files show why: one pattern in `words/` offers "tonight|here|yet|sir|miss|again" as interchangeable endings. "Mother" earns its place. "Sir" and "miss" can pass as confusion, but they also use up spare letters.
- The note side pads too: "hum" as a whole instruction, "heating on" twice, and many "at one" / "at ten".
- "No one has told the bees" rests on a well-known folk custom (telling the bees of a death), also the subject of an 1858 Whittier poem. It is apt, but it is not a fresh image.

**3. The ten-second test is passed, but only just.**
I drove the page's own clock at an exact 60 frames a second. The shadows leave noon at 4.7 s and the sundown words are formed at 9.1 s, matching the report. The full loop is 97 s. So a visitor first sees a handsome but quiet wall, with the right half of a laptop screen empty, for nearly five seconds. On a slow machine it is later: the code caps each time step, so low frame rates stretch the poem. In my software-rendered run (about 5 frames a second) the words were still scattering at 12 s.

**4. The phone version works but loses part of the idea.**
At 390x844 the noon and sundown texts are each readable, but never together. The "step back" shows the threads for "mother" while cropping both texts at the screen edges, and it comes several seconds after the words settle. The report admits the two readings do not fit and that the type is small. Anyone who leaves before the step back may just see letters rearranging.

**5. The glass note is hard to read at sundown.**
On a laptop the original note stays on the dark wall only as thin, broken outlines. It suits the mood, but comparing the two texts, which is the pleasure of the piece, takes effort. The threads, on hover or shown once automatically, help a lot.

**6. It is robust.** What I ran on the delivered file:
- Chromium, laptop and phone sizes: no errors, and the only request was the file itself (51 KB).
- Drag holds the sun and release lets it go on; Home and End work; hovering a word draws its threads.
- Reduced motion stays still until tapped. With JavaScript off, a clean text version appears.
- Firefox without WebGL: the fallback looks nearly as good as the main version.
- WebKit at phone size: it loads and draws. The report says WebKit had not seen the final file; it now has, though I looked only at the first note, not the changed line.

**7. The report is unusually candid.** It names its own gaps (Firefox with a graphics card, real phones, no reader with dementia-care experience). One small overstatement: it dates the notes "June, October, January", but no date appears in the piece. A viewer sees only a leafy, a thinning and a bare tree.

**8. Originality.** Shadows that spell words are an established art form; the sculptor Fred Eerdekens is known for it. Anagram poems are also an old form. Two quick searches found nobody combining them so that one set of letters casts two texts, but that is not proof. The report mentions neither precedent. The typeface is Newsreader, under an open licence that is included.

**Before publishing:** the subject is an ill, frightened person, with lines such as "she may bite" and "she hits". I think it is handled with tenderness, but the report's own advice is right: have someone who knows dementia care read it first.

## What I could not check

- Real phones, real Safari, Firefox with a graphics card, and real frame rates. Everything here used a software renderer.
- The report's full list of screen sizes, and its own test scripts, which I did not re-run; I wrote separate checks instead.
- `preview-moving.webp`, which I did not open. `preview.png` is striking and matches what the page shows.
- Whether strangers understand the subject without the title, which appears only in the browser tab.
