"""Make the web app's icons in docs/ from assets/logo.png, the drawing itself.

- maskable-*: full colour to the edge, for Android to cut to its own shape.
- icon-*: corners already rounded, for whatever shows the picture as it is.
- favicon-32: the white circle alone, for the browser tab.
The Android app makes its own from assets/logo.png (see .github/workflows/apk.yml).

Run by hand when the drawing changes (needs Pillow), then bump VERSION in docs/sw.js.
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LOGO = Image.open(ROOT / "assets" / "logo.png").convert("RGB")
BIG, CIRCLE = LOGO.width, 0.36                                   # how far the circle reaches from the centre


def cut(draw):
    hole = Image.new("L", (BIG, BIG), 0)
    draw(ImageDraw.Draw(hole))
    img = LOGO.copy()
    img.putalpha(hole)
    return img


rounded = cut(lambda d: d.rounded_rectangle([0, 0, BIG - 1, BIG - 1], radius=BIG * 0.22, fill=255))
a, b = BIG * (0.5 - CIRCLE), BIG * (0.5 + CIRCLE)
circle = cut(lambda d: d.ellipse([a, a, b, b], fill=255)).crop((int(a), int(a), int(b) + 1, int(b) + 1))
for size in (192, 512):
    LOGO.resize((size, size), Image.LANCZOS).save(ROOT / "docs" / f"maskable-{size}.png")
    rounded.resize((size, size), Image.LANCZOS).save(ROOT / "docs" / f"icon-{size}.png")
circle.resize((32, 32), Image.LANCZOS).save(ROOT / "docs" / "favicon-32.png")
