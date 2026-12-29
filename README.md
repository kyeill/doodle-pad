# Doodle Pad

A drawing app for little kids (built for ages 2 and 4) on a Galaxy tablet. It's an
original app, installed from the browser to the home screen. It works offline, and every
drawing stays on the tablet itself. No account, no ads, no internet needed after the
first load.

- Live app: https://doodle-pad.pages.dev (Cloudflare Pages, since 2026-12-22)
- Android app: https://doodle-pad.pages.dev/get (download and install steps)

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
| `icon-*.png`, `maskable-*.png`, `favicon-32.png` | Home-screen icon (rounded, and one Android cuts to shape) and the browser tab one, made by `tools/icons.py` from `assets/logo.png` |

## Publishing

```bash
cd "/c/Users/kyleh/My Drive/Documents/Claude/doodle-pad"
bash tools/publish_site.sh
```

Always use the script: it adds the Android app at `/doodle-pad.apk`. Uploading `docs`
alone with `wrangler pages deploy docs` would remove the download.

Bump `VERSION` in `docs/sw.js` first. **Pushing to GitHub does not update the
site.** If wrangler
has signed out, Kyle has to approve `wrangler login` in his browser. If it ever writes a
`wrangler.jsonc`, delete it.

## The Android app

A standalone app with all of `docs/` packed inside, so it never needs the internet or a
browser. It adds what a web page can't do: it offers to pin itself when opened (not on
Samsung, where Samsung Kids does the locking), claims side-edge swipes, and never leaves
on Back. Its drawings are separate from the web version's.

To release a new version, commit and push, then run this in Git Bash:

```bash
bash tools/release_apk.sh
```

GitHub builds it unsigned (`apk.yml`), this PC signs it, and it goes up as a pre-release.
`apk-test.yml` then opens it on an emulated tablet with the internet off, and only a pass
makes it the download: `publish_site.sh` then copies it to the site. Tablets don't update by themselves: download and install again.

| File | What it is |
| --- | --- |
| `android-overrides/` | Our Android code: `MainActivity.java` (kid-proofing), `DoodlePlugin.java` (share sheet, version) |
| `tools/release_apk.sh` | Build, sign, publish, test |
| `tools/publish_site.sh` | Upload the site with the newest tested app beside it |
| `tools/sign_apk.py` | Signs with the key in `signing/` (no Java needed) |
| `tools/test_apk.sh` | What the emulator test checks |
| `signing/` | The key and its password. Not in git; backed up by Google Drive. **If lost, installed apps can't be updated** |

Local preview: the `doodle-pad` entry in the root `.claude/launch.json` (port 8779).
