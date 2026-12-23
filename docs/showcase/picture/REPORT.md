# The last boat home

**In one sentence:** a small fishing town stacked on a rock in the sea, living through its evenings by itself in your browser: windows light one by one, the boats come in, and one window at the top stays lit until the last of them is home.

**To see it:** double-click `index.html`. One file, 3.65 MB, no network, nothing to install. `preview.png` (1600×1000) is a frame from the second night.

## What happens if you leave it open
A day takes about six and a half minutes. It always opens just after sunset.

| After opening | First night |
|---|---|
| 0:00 | Sunset. Lamps come on; the first boats are on their way in. Each crew walks up the stairs with a lantern, and a window lights where they stop. |
| 0:40 | Dark. Snow begins, and by 1:30 it lies on the roofs. |
| 1:10 | Someone leaves the cottage beside the lighthouse with a lantern, walks down to the end of the pier in a red coat, and waits. |
| 1:55 | The fifth boat ties up. Two people, one in yellow oilskins, climb home with one lantern, and the windows beside the stairs light as they pass. |
| 2:50 | They are in. The town goes dark. |
| 4:00 | Sunrise on snowy roofs. The snow melts during the day. |

- **The next nights** are different: paper lanterns, rain, northern lights, fog, then round again. The last boat and the climb home happen every night.
- **By day** people use the stairs, gulls circle, the boats are out near the horizon, and now and then a whale comes up to the left of the town.

## What answers to touch (nothing on screen says so)
- Tap a window: it goes on or off.
- Tap the evening or night sky: someone on the quay lets a paper lantern go. The first few rise by themselves.
- Pull the sky sideways: the hours move with your hand, forwards or back. The left and right arrow keys do the same. This is the quick way to see the other nights.
- Stroke the sea: ripples, and at night the water glows.

## How it was made
The town is built by a program (`src/town.py`: 76 houses, 490 windows) and path traced here with Blender's Cycles renderer, once per light: six positions of the sun, three parts of the sky, the street lamps, and the windows in six groups. A second set, seen through a mirrored camera, gives the reflections. Those light layers are packed into `index.html` and mixed live by a WebGL shader, so a lit window throws its own light on the wall opposite. Sky, clouds, sea, weather, smoke, boats, people and the beam are drawn live.

**Originality.** Everything in the file was made here. No fonts, images, sounds, models or libraries from anyone else are embedded. Blender, NumPy, SciPy and Pillow were used as tools; none of their content is in the file. There is no sound.

## What was checked, and how
All on a software renderer inside a sandbox. The scripts are in `src/`. The checks marked † were run on exactly the delivered `index.html` (sha1 `1da55c11…`); the others on earlier builds.

- **Browsers †:** starts with no errors in Chromium, Firefox 162 and WebKit 27.2 (the engine of Safari, Linux build). The Firefox and WebKit pictures were compared by eye one build earlier and match. `browsers.sh`
- **Touch †:** window taps, sky pull, sky tap, sea stroke and cursors, no errors. The only file requested was `index.html` itself. `touch.py`
- **Hard conditions †:** `hard.py`
  - without WebGL, a still picture shows instead;
  - without float buffers, it still runs;
  - in a phone-sized window, the page does not scroll;
  - inside another page, it starts even at zero size and lets a thumb scroll past;
  - resizing gives no errors.
- **Graphics taken away †:** phones sometimes do this to a page in the background. The context was removed on purpose four times: the piece came back at the same hour three times, then settled for the still picture instead of reloading for ever. A shader broken on purpose also led to the still picture. `lost.py`
- **Loading †:** a soft first frame shows after about 0.1 s and the piece is alive after 1 to 2 s, or 2.5 to 5.5 s with the processor slowed four times (the spread is other work on this shared machine). `load.py`
- **Sharp phones †:** the piece draws at 2.5 pixels per screen point (it was 2, and looked soft). With slow frames faked, it stepped down to 2, then 1.4, and went back up when neither helped. `phone.py`
- **Looked at by eye:** every night at several hours; sizes from 360×640 to 2560×1080, including phone portrait and landscape, tablet and square.
- **Sudden jumps in the picture:** the clock was stepped through all five days and nights and frames compared, with nothing flagged. The hours of the first two nights, the third night and the third day were done just before the last change, which only affects how many pixels a phone draws; the rest on the delivered file. Earlier runs found a jump at noon, since fixed, and once flagged the third evening around 19:40, which turned out to be the lighthouse beam sweeping past. Steps were 0.2 h, so a very small jump could be missed. `jumps.py`
- **Left running:** a run at 60× speed gave no errors and steady memory of about 11 MB.

## What was not checked
- **No real phone, no real Safari, no real graphics card.** Smoothness on real machines is therefore **unmeasured**. The software renderer here manages about two frames a second at 1280×800, which says little about a real card.
- As protection, it lowers its own resolution when frames come slowly, and drops to 30 frames a second after 50 seconds untouched. On a machine under 10 frames a second the story also runs slower than the times above.
- The code needs a browser from about 2022 on (Safari 15.4 or later, judged from the features used, not tested).

## What failed on the way
- Two full bakes were lost: one ran out of memory while removing noise, one had the end of the breakwater cut off by the frame.
- Loading first took about 3 s (8 to 11 s on a slowed processor), because pictures were decoded one at a time on the main thread. Fixed.
- On the first night, snow used to arrive too late to settle before the reunion, which left the most important moment grey. Fixed.
- Losing the graphics context used to restart the story at sunset, and could have reloaded for ever on a failing driver. Fixed.

## Known weak spots
- People are only a few pixels tall on an ordinary screen. They show best on a sharp phone or a large display; elsewhere the story reads through the lanterns.
- If the page has to reload itself, windows you tapped and lanterns you released are forgotten.
- Boats turn in 48 drawn directions, so a slow turn seen close up has slight steps.
- With "reduce motion" set in the system, the lighthouse beam turns more slowly and its flare is off. The rest still moves.

## Rebuilding
Only sky, sea or behaviour (`src/shaders.js`, `src/app.js`): run `src/build.py`. To change the town, run from this folder:

```
uv venv .v/b --python 3.11 && uv pip install -p .v/b bpy==4.5.4 numpy pillow scipy OpenEXR
uv venv .v/p && uv pip install -p .v/p playwright pillow numpy
PLAYWRIGHT_BROWSERS_PATH=.v/br .v/p/bin/playwright install chromium firefox webkit
sh src/bake_all.sh              # about 45 minutes on two cores
.v/b/bin/python src/boats.py
.v/b/bin/python src/pack.py 1.3
sh src/preview.sh               # preview, fallback still, first frame, index.html
```
These lines were written from what was done here; they were not re-run from an empty folder. `src/shot.py` takes stills at any hour, for example `.v/p/bin/python src/shot.py a 1300x812 "h=22&w=0&t=45"` writes `shots/a.png` (`w`: 0 snow, 1 paper lanterns, 2 rain, 3 northern lights, 4 fog).

`.v/` (about 3.8 GB) holds only the tools, renderer and test browsers; delete it freely. `work/full` holds the rendered light layers that `pack.py` needs.
