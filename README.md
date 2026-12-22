# Doodle Pad

A drawing app for little kids (built for ages 2 and 4) on a Galaxy tablet. It's an
original app, installed from the browser to the home screen. It works offline, and every
drawing stays on the tablet itself. No account, no ads, no internet needed after the
first load.

- Live app: https://doodle-pad.pages.dev (Cloudflare Pages, since 2026-12-22)
- Old address: https://kyeill.github.io/doodle-pad/ (GitHub Pages, still on; see
  "Moved to Cloudflare" in NOTES.md before switching it off)

## What's on screen

- **Left: tools.** Paint bucket (fills an enclosed shape), marker (solid line;
  selected when the app opens), rainbow (changes colour as you draw), stars
  (stamps stars along the line), stickers, eraser. The crayon was swapped back to the
  marker 2026-11-21.
- **Right: 12 colours, 3 brush sizes, undo, pictures, new page.**
- **Stickers:** with the Stickers tool on, the colours change to 10 animal faces
  (top row / left column: panda, sloth, tiger, lion, seal; bottom row / right column:
  koala, fox, bunny, pig, otter). Touch the page and
  the sticker appears under the finger. Drag it into place, and it sticks when the
  finger lifts. The size buttons set small, medium or big. Each one gets a slight
  random tilt.
- Several fingers can draw at once, so both kids can draw together.

## Toddler-proofing

- **New page** (the broom) and **delete picture** only work if you *hold* the button (an orange
  ring fills up). A quick tap just wiggles it.
- Nothing is ever lost by accident: every page saves itself automatically and shows
  up under **Pictures**. Tap a picture to keep drawing on it.
- Pinch-zoom, text selection, long-press menus and pull-to-refresh are disabled.
- When installed, Android back swipes stay in the app (they only close the Pictures
  screen), even several in a row, and the buttons sit 40px in from the left and
  right edges, out of the back-swipe zone.
- Wide touches (a resting palm) are ignored.

## Saving a drawing to the tablet's photos

Pictures → the share button (arrow) on a picture → pick Gallery, Google Photos, Messages, etc.

## Files

Everything the site serves is in `docs/` (served as-is; there's no build step).

| File | What it is |
| --- | --- |
| `index.html` | Layout and the hand-drawn tool icons |
| `style.css` | Look and the landscape/portrait layouts |
| `app.js` | Drawing, brushes, stickers, paint bucket, undo, saving, Pictures |
| `stickers.js` | The animal sticker drawings (original SVG faces). Add an animal by adding an entry |
| `sw.js` | Offline support. **Bump `VERSION` on every change** or tablets keep the old copy |
| `manifest.webmanifest` | Home-screen install settings (full screen, landscape) |
| `icon-*.png` | Home-screen icon |

## Publishing

```bash
export PATH="/c/Program Files/nodejs:/c/Users/kyleh/AppData/Roaming/npm:$PATH"
cd "/c/Users/kyleh/My Drive/Documents/Claude/doodle-pad"
wrangler pages deploy docs --project-name doodle-pad --branch main
```

Bump `VERSION` in `docs/sw.js` first. **Pushing to GitHub does not update the Cloudflare
site**; it only updates the old address. Do both, so the two stay the same. If wrangler
has signed out, Kyle has to approve `wrangler login` in his browser. If it ever writes a
`wrangler.jsonc`, delete it.

Local preview: the `doodle-pad` entry in the root `.claude/launch.json` (port 8779).
