# Notes

## Decisions

- **Original app.** It was started from a request to rebuild Pok Pok from its APK. That
  was declined (someone else's commercial app). Don't use its code, art or sounds.
- Drawings live only in the tablet's browser storage (IndexedDB `doodle-pad`, store
  `pages`). There's no cloud copy, so clearing Chrome's site data for the app deletes them.
  The app asks for persistent storage, which Chrome grants to installed apps.
- The canvas is capped at 1.5× pixel density, with 8 undo steps, to keep memory low on a tablet.
- The canvas only grows and never shrinks, so rotating the tablet doesn't crop a drawing.
  When installed, the app is locked to landscape anyway.

## Moved to Cloudflare (2026-12-22)

- His call: host it like multi-dynasty, on plain Cloudflare Pages, uploaded from this PC
  with wrangler (command in the README).
- **The old address, kyeill.github.io/doodle-pad, was switched off 2026-12-23** (his call;
  he didn't need the drawings stored under it). Icons installed from it stop working.
- **Nothing on the site may lead to his GitHub** (his call, 2026-12-23: he shares this
  app widely). So the download is served from the site itself, not from the GitHub Release
  it is copied from. The app's internal id, `com.kyeill.doodlepad`, still has his GitHub
  name in it; changing it would make a new app and leave the installed one's drawings behind.
  The repo is still public, but no longer has to be for the download to work.
- Drawings belong to one address, so changing the address again would leave them behind.
- Cloudflare redirects `/index.html` to `/`, and `/diag.html` and `/get.html` to `/diag`
  and `/get`. Browsers refuse a saved redirect when opening a page, so `sw.js` lists `./`
  and not `index.html` (v18).
- **The desktop app's browser pane can't install any site's offline helper** ("An unknown
  error occurred when fetching the script", also on multi-dynasty and the old address).
  That isn't a bug in the app. v18 was checked in headless Chrome: helper installed, and
  the app opened with the network off.

## Standalone Android app (2026-12-23)

- His call: a standalone app, because Samsung Kids' browser fails without a connection.
  Packaged with Capacitor rather than rewritten in Kotlin: same offline result, one codebase.
- **The signing key stays on this PC** (and in Drive). Don't put it in GitHub secrets;
  `tools/sign_apk.py` does the signing here.
- Android's WebView has no `navigator.share`, so sharing goes through `DoodlePlugin.java`.
- No app can block the Home swipe itself. Only pinning does, and Android always asks first.

## Traps already paid for

- **Updates didn't reach the tablet (fixed in v4, 2026-11-20).** The stickers shipped in v3,
  but he said they "didn't work". Two causes. (1) v3's service worker served the saved
  copy first and only updated in the background. Android *resumes* an installed app
  rather than reloading it, so "open it twice" never loaded the new files. (2) GitHub
  Pages sends `max-age=600`, so the new worker could cache old `app.js` next to new
  `index.html`, and with that mix "Stickers" just draws lines. Now the worker is network-first
  with `cache: 'no-cache'`, installs with `cache: 'reload'`, the app checks for an
  update every time it comes back on screen, and it reloads itself (after saving, never
  mid-stroke) when a new version takes over. The running version shows faintly in
  the Pictures header. Still bump `VERSION` in `sw.js` on every change.
- **"Failed to load page" in Samsung Kids' My Browser on the newer tablet (v6, 2026-11-20).**
  The older tablet was fine. Even the plain icon PNG flashed and then failed there, so
  the cause wasn't the app's code. v4's network-first worker had a 4s timeout that
  returned `Response.error()` when nothing was saved, so it could produce exactly
  that error. v6 is cache-first for the app's files, has no timeout, and on any
  failure falls through to a plain `fetch(req)`. It never returns an error of its own.
  He needs offline access, so removing the worker was rejected. Updates still work
  because they're driven by the `sw.js` byte change + controllerchange reload, not by
  the fetch strategy. **Bump VERSION on every change** or cache-first keeps old files.
  If the newer tablet still fails on v6, the cause is Samsung Kids / My Browser, and
  the APK is the answer.
- **v6 didn't fix it. The real cause, found with diag.html (v7, 2026-11-20):** on the newer
  tablet (SM-X230, Android 16, Samsung Kids My Browser = Android WebView, Chrome 157),
  diag.html loaded and stayed while controlled by the v6 helper. Storage and the helper
  were fine. Anything served **from the saved copy** (index, icon PNG) flashed, then showed
  "Failed to go to website". Anything the helper **fetched from the network** worked
  (diag.html, and sports-daily, whose helper is network-first with `fetch(e.request)`).
  Working theory: Samsung Kids approves pages as they come from the network, so a
  storage-served page looks unapproved. The older tablet's Samsung Kids doesn't do
  this. v7 is network-first with the untouched `fetch(e.request)` and falls back to the
  saved copy only when the network fails. **Don't go back to cache-first.** Unknown: whether
  offline (saved copy) works inside Samsung Kids on that tablet.
- **THE ACTUAL CAUSE (found 2026-11-20 by bisecting with t1–t16): Samsung Kids' My Browser
  on the newer tablet rejects pages with no readable text.** The page renders, then the
  browser covers it with "Failed to go to website" while the page's JS keeps running
  (app logs ran for 12s under the error). Results: the full app + a text banner (t9)
  works. The app with its code doing nothing (t10) fails. The icon PNG fails. Every text
  page works (diag, sports-daily, GitHub 404). The service-worker theories above
  (v3→v7 changes) were wrong; the helper was never the problem. Doodle Pad's UI is
  all icons and has no words, so the page **must always carry some text**. Visually hidden
  text was enough (t15), and so was a small visible label (t16). The fix (v12) is the
  `.sr-only` sentence in index.html. **Don't remove it.** Probably a Kids content-safety
  screen of the page's text. The older tablet's Samsung Kids doesn't do it. The test pages
  t1–t16 and check.html were deleted after the fix. diag.html and the app's start-up log
  (`doodle-diag-log` in localStorage) stay as the troubleshooting tools.
- **Back swipe left the installed app (fixed v15, 2026-12-11, his Pixel 10 Pro).** The trap
  pushed its history entry on `pointerdown`. On touch, Chrome only counts a tap as user
  activation on `pointerup`/`touchend`, and it skips history entries added without
  activation, so the trap was ignored. It now arms on pointerup + touchend and keeps 4 spare
  entries (`TRAP_DEPTH`). Shipped as v16 (a cloud session's PR #1 had already used v15 for marker-replaces-crayon). The installed app (display-mode fullscreen/standalone, or `.apk`)
  also gets `--edge: 40px` left/right margins, out of Android's back-swipe zone. Can't be
  tested in the browser pane, which isn't an installed app. Recommend he also uses App
  pinning and 3-button navigation, which no web code can replace.
- **App slid down and its bottom went off screen on his phone (fixed v17, 2026-12-12).**
  On the Pixel 10 Pro (installed, landscape), an edge swipe brought the status bar back
  and shrank the window, but `100dvh` kept the full-screen height. His screenshot showed a
  grey strip at the top and the canvas edge and broom cut off at the bottom. Now app.js measures
  `visualViewport.height` into `--app-h` (on resize, visualViewport resize, orientation,
  visibility, a ResizeObserver on <html>, and a 1s check, because the browser pane's
  emulated resizes fired no events). style.css uses `var(--app-h, 100dvh)`. Second
  cause: the landscape right rail's 36px swatch floor was 13px too tall at 388px, so
  `--sw` is now `(h − 104) / 8.7`, floor 26px, and `--tb` floor 40px. Checked at 412 / 388 /
  350 / 800 tall. Viewport changes are logged to the diag log.
- **Local preview shows the old version** until the service worker updates. Unregister
  it and clear caches, or load twice.
- **Crayon grain vs. paint bucket** (crayon removed 2026-11-21, kept here in case it
  comes back): a grain texture's holes have to stay below about 59% coverage, or they
  link up and the bucket fill leaks through the outlines.
- **An SVG with `width:auto; height:66%` inside a grid button** grew past the button
  (84px in a 60px button) in portrait. Size icons in explicit units.
- **Fill with no change:** if the bucket is tapped on a spot that's already that colour,
  its undo snapshot is removed again, but only if that tap took one. Otherwise it would
  delete an older undo step.

- **The hold-to-confirm ring uses requestAnimationFrame.** In a hidden or background
  browser pane, the frame timer is throttled, so a scripted "hold New page" can finish
  long after the script moves on and wipe whatever the test drew afterwards. Don't
  combine a scripted hold with drawing in the same test.
- **The browser pane zooms emulated viewports**, so screenshots show a crop. Check layout
  by measuring elements (getBoundingClientRect), not by eye.

## Stickers

- 10 animals added 2026-11-20 at his request. They are original round-face drawings in
  `stickers.js` (100×100 SVG each). `buildSticker` in `app.js` turns each one into a
  die-cut sticker at load time: the art, a white border made by stamping the
  silhouette in a ring of 24 offsets, and a soft shadow.
- The seal was swapped for a frog 2026-12-30 (v21), in the same spot.
- The tray takes over the colour palette's spot while the tool is on, since
  colours don't apply to stickers.

## Ideas not built (ask first)

- Colouring pages (original line art to fill with the bucket)
- Gentle sounds on taps
