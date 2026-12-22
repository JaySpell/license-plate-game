#!/usr/bin/env python3
"""Renders the 1024x1024 app icon with no third-party libraries.

The mark is a cluster of miniature license plates: a 3x3 grid of little plates,
each with a coloured state band and two letters, and one of them checked off in
the rare-plate red with a green tick. The grid is the game — fifty-one plates,
one tile each.

Pure stdlib (zlib + struct + math) so it runs anywhere, including a Linux box
with no pip. Shapes are signed-distance fields sampled per pixel with a 1px
antialiasing ramp, and every pass is clipped to its own bounding box so the
whole 1024x1024 image renders in a few seconds.

    python3 tools/make_icon.py
"""
import math
import os
import struct
import zlib

SIZE = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "PlateState", "Assets.xcassets",
                   "AppIcon.appiconset", "AppIcon-1024.png")

# Palette
TOP = (0.055, 0.145, 0.235)       # deep navy
BOTTOM = (0.075, 0.290, 0.270)    # teal
PLATE = (0.968, 0.970, 0.958)     # plate white
INK = (0.085, 0.125, 0.190)       # plate lettering
CHECK = (0.145, 0.620, 0.400)     # spot green
RARE = (0.740, 0.240, 0.280)      # "once in a trip" red
SHADOW = (0.0, 0.0, 0.0)

NORTHEAST = (0.24, 0.36, 0.70)
MIDWEST = (0.78, 0.46, 0.16)
SOUTH = (0.68, 0.25, 0.30)
WEST = (0.13, 0.48, 0.45)
DISTRICT = (0.36, 0.36, 0.42)

# Miniature plates: (code, band colour). The middle one is the spotted plate.
GRID = [
    ("WA", WEST), ("MT", MIDWEST), ("NY", NORTHEAST),
    ("CA", WEST), ("TX", SOUTH), ("FL", SOUTH),
    ("ME", NORTHEAST), ("HI", RARE), ("AK", WEST),
    ("OH", MIDWEST), ("IN", MIDWEST), ("CO", WEST),
    ("UT", WEST), ("ID", WEST), ("DC", DISTRICT),
]
SPOTTED_INDEX = 7

# 5x5 stroke font, coordinates in a 0..4 x 0..5 box (y down).
GLYPHS = {
    "A": [[(0, 5), (0, 1.6), (1.5, 0), (2.5, 0), (4, 1.6), (4, 5)], [(0.2, 3.2), (3.8, 3.2)]],
    "C": [[(4, 0.9), (2.8, 0), (1.2, 0), (0, 1.2), (0, 3.8), (1.2, 5), (2.8, 5), (4, 4.1)]],
    "D": [[(0, 0), (0, 5)], [(0, 0), (2.5, 0), (4, 1.5), (4, 3.5), (2.5, 5), (0, 5)]],
    "E": [[(4, 0), (0, 0), (0, 5), (4, 5)], [(0, 2.5), (3, 2.5)]],
    "F": [[(4, 0), (0, 0), (0, 5)], [(0, 2.3), (2.8, 2.3)]],
    "H": [[(0, 0), (0, 5)], [(4, 0), (4, 5)], [(0, 2.5), (4, 2.5)]],
    "I": [[(0, 0), (4, 0)], [(2, 0), (2, 5)], [(0, 5), (4, 5)]],
    "K": [[(0, 0), (0, 5)], [(4, 0), (0.5, 2.5)], [(1.2, 2.2), (4, 5)]],
    "L": [[(0, 0), (0, 5), (4, 5)]],
    "M": [[(0, 5), (0, 0), (2, 2.7), (4, 0), (4, 5)]],
    "N": [[(0, 5), (0, 0), (4, 5), (4, 0)]],
    "O": [[(1.2, 0), (2.8, 0), (4, 1.3), (4, 3.7), (2.8, 5), (1.2, 5),
           (0, 3.7), (0, 1.3), (1.2, 0)]],
    "T": [[(0, 0), (4, 0)], [(2, 0), (2, 5)]],
    "U": [[(0, 0), (0, 3.6), (1.4, 5), (2.6, 5), (4, 3.6), (4, 0)]],
    "W": [[(0, 0), (0.8, 5), (2, 1.8), (3.2, 5), (4, 0)]],
    "X": [[(0, 0), (4, 5)], [(4, 0), (0, 5)]],
    "Y": [[(0, 0), (2, 2.6), (4, 0)], [(2, 2.6), (2, 5)]],
}


def clamp(v, lo=0.0, hi=1.0):
    return lo if v < lo else hi if v > hi else v


def mix(a, b, t):
    if t <= 0:
        return a
    if t >= 1:
        return b
    return (a[0] + (b[0] - a[0]) * t,
            a[1] + (b[1] - a[1]) * t,
            a[2] + (b[2] - a[2]) * t)


def sd_rounded_box(px, py, cx, cy, half_w, half_h, radius):
    """Signed distance from a rounded box centred at (cx, cy)."""
    qx = abs(px - cx) - (half_w - radius)
    qy = abs(py - cy) - (half_h - radius)
    outside = math.hypot(max(qx, 0.0), max(qy, 0.0))
    inside = min(max(qx, qy), 0.0)
    return outside + inside - radius


def sd_segment(px, py, ax, ay, bx, by):
    pax, pay = px - ax, py - ay
    bax, bay = bx - ax, by - ay
    denom = bax * bax + bay * bay
    h = clamp((pax * bax + pay * bay) / denom) if denom else 0.0
    return math.hypot(pax - bax * h, pay - bay * h)


def coverage(distance):
    """1 inside, 0 outside, smooth over one pixel."""
    return clamp(0.5 - distance)


class Canvas:
    """Flat RGB byte buffer with float-colour compositing."""

    def __init__(self):
        self.buf = bytearray(SIZE * SIZE * 3)

    def put(self, x, y, colour):
        i = (y * SIZE + x) * 3
        self.buf[i] = int(clamp(colour[0]) * 255 + 0.5)
        self.buf[i + 1] = int(clamp(colour[1]) * 255 + 0.5)
        self.buf[i + 2] = int(clamp(colour[2]) * 255 + 0.5)

    def blend(self, x, y, colour, alpha):
        if alpha <= 0.0:
            return
        i = (y * SIZE + x) * 3
        t = clamp(alpha)
        self.buf[i] = int(clamp(self.buf[i] / 255.0 + (colour[0] - self.buf[i] / 255.0) * t) * 255 + 0.5)
        self.buf[i + 1] = int(clamp(self.buf[i + 1] / 255.0 + (colour[1] - self.buf[i + 1] / 255.0) * t) * 255 + 0.5)
        self.buf[i + 2] = int(clamp(self.buf[i + 2] / 255.0 + (colour[2] - self.buf[i + 2] / 255.0) * t) * 255 + 0.5)


def bounds(px0, py0, px1, py1):
    x0 = max(0, int(math.floor(px0)))
    y0 = max(0, int(math.floor(py0)))
    x1 = min(SIZE - 1, int(math.ceil(px1)))
    y1 = min(SIZE - 1, int(math.ceil(py1)))
    return x0, y0, x1, y1


def background(canvas):
    cx = cy = SIZE / 2.0
    for y in range(SIZE):
        base = mix(TOP, BOTTOM, y / (SIZE - 1.0))
        for x in range(SIZE):
            dx, dy = (x + 0.5 - cx) / cx, (y + 0.5 - cy) / cy
            vignette = clamp(math.hypot(dx, dy) / 1.28)
            canvas.put(x, y, mix(base, (0.012, 0.042, 0.062), 0.44 * vignette * vignette))


def plate_geometry():
    cols, rows = 3, 5
    half_w, half_h = 125.0, 62.5
    gap = 26.0
    total_w = cols * half_w * 2 + (cols - 1) * gap
    total_h = rows * half_h * 2 + (rows - 1) * gap
    left = (SIZE - total_w) / 2.0 + half_w
    top = (SIZE - total_h) / 2.0 + half_h
    centres = []
    for row in range(rows):
        for col in range(cols):
            centres.append((left + col * (half_w * 2 + gap),
                            top + row * (half_h * 2 + gap)))
    return centres, half_w, half_h


def draw_plate(canvas, cx, cy, half_w, half_h, code, band, spotted):
    radius = 17.0
    band_h = 25.0
    body = RARE if spotted else PLATE
    ink = PLATE if spotted else INK
    band_colour = PLATE if spotted else band

    # Drop shadow, then the plate body, its band and the name bar.
    x0, y0, x1, y1 = bounds(cx - half_w - 24, cy - half_h - 8,
                            cx + half_w + 24, cy + half_h + 40)
    shadow_cy = cy + 11.0
    band_bottom = cy - half_h + band_h
    for y in range(y0, y1 + 1):
        py = y + 0.5
        for x in range(x0, x1 + 1):
            px = x + 0.5
            shade = coverage(sd_rounded_box(px, py, cx, shadow_cy, half_w + 2.0,
                                            half_h + 2.0, radius + 2.0) - 18.0)
            if shade > 0:
                canvas.blend(x, y, SHADOW, 0.20 * shade)

            a_body = coverage(sd_rounded_box(px, py, cx, cy, half_w, half_h, radius))
            if a_body <= 0:
                continue
            canvas.blend(x, y, body, a_body)

            a_band = coverage(py - band_bottom) * a_body
            if a_band > 0:
                canvas.blend(x, y, band_colour, a_band)

            d_bar = sd_rounded_box(px, py, cx, cy - half_h + band_h / 2.0, 27.0, 4.0, 3.0)
            a_bar = coverage(d_bar) * a_body
            if a_bar > 0:
                canvas.blend(x, y, (1.0, 1.0, 1.0), (0.55 if spotted else 0.80) * a_bar)

    # Two letters, centred in the field below the band.
    unit = 12.4
    stroke = 0.72 * unit
    span = 9.5 * unit                       # 4 wide + 1.5 gap + 4 wide
    origin_x = cx - span / 2.0
    field_h = 2.0 * half_h - band_h
    # Centre on the ink, not on the stroke centrelines.
    origin_y = (cy - half_h + band_h
                + (field_h - (5.0 * unit + 2.0 * stroke)) / 2.0 + stroke)

    segments = []
    for ox, letter in ((origin_x, code[0]), (origin_x + 5.5 * unit, code[1])):
        for polyline in GLYPHS[letter]:
            for (ax, ay), (bx, by) in zip(polyline, polyline[1:]):
                segments.append((ox + ax * unit, origin_y + ay * unit,
                                 ox + bx * unit, origin_y + by * unit))

    lx0, ly0, lx1, ly1 = bounds(origin_x - stroke, origin_y - stroke,
                                origin_x + span + stroke, origin_y + 5.0 * unit + stroke)
    for y in range(ly0, ly1 + 1):
        py = y + 0.5
        for x in range(lx0, lx1 + 1):
            px = x + 0.5
            d = min(sd_segment(px, py, *s) for s in segments) - stroke
            a = coverage(d)
            if a > 0:
                canvas.blend(x, y, ink, a)

    # The spotted plate gets a green tick badge on its bottom-right corner.
    if spotted:
        bcx, bcy, br = cx + half_w - 20.0, cy + half_h - 16.0, 35.0
        bx0, by0, bx1, by1 = bounds(bcx - br - 8, bcy - br - 8, bcx + br + 8, bcy + br + 8)
        tick = [(bcx - 16, bcy + 1, bcx - 4, bcy + 13),
                (bcx - 4, bcy + 13, bcx + 17, bcy - 12)]
        for y in range(by0, by1 + 1):
            py = y + 0.5
            for x in range(bx0, bx1 + 1):
                px = x + 0.5
                # A thin white rim first, then the green disc, then the tick.
                rim = coverage(math.hypot(px - bcx, py - bcy) - (br + 4.0))
                if rim > 0:
                    canvas.blend(x, y, (1.0, 1.0, 1.0), 0.85 * rim)
                a_circle = coverage(math.hypot(px - bcx, py - bcy) - br)
                if a_circle <= 0:
                    continue
                canvas.blend(x, y, CHECK, a_circle)
                d_tick = min(sd_segment(px, py, *s) for s in tick) - 7.0
                a_tick = coverage(d_tick)
                if a_tick > 0:
                    canvas.blend(x, y, (1.0, 1.0, 1.0), a_tick)


def render():
    canvas = Canvas()
    background(canvas)

    centres, half_w, half_h = plate_geometry()
    grid = [(cx, cy, code, band) for (cx, cy), (code, band) in zip(centres, GRID)]
    for index, (cx, cy, code, band) in enumerate(grid):
        draw_plate(canvas, cx, cy, half_w, half_h, code, band, index == SPOTTED_INDEX)
    return canvas


def write_png(path, width, height, rgb_rows):
    raw = b"".join(b"\x00" + r for r in rgb_rows)

    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(raw, 9))
           + chunk(b"IEND", b""))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as handle:
        handle.write(png)
    return len(png)


if __name__ == "__main__":
    canvas = render()
    stride = SIZE * 3
    rows = [bytes(canvas.buf[y * stride:(y + 1) * stride]) for y in range(SIZE)]
    size = write_png(OUT, SIZE, SIZE, rows)
    print(f"wrote {OUT} ({size} bytes)")
