#!/usr/bin/env python3
"""Renders the 1024x1024 app icon with no third-party libraries.

Pure stdlib (zlib + struct + math) so it runs anywhere, including a Linux box
with no pip. Shapes are signed-distance fields sampled per pixel with a 1px
antialiasing ramp.

    python3 tools/make_icon.py
"""
import math
import os
import struct
import zlib

SIZE = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "PlateTrip", "Assets.xcassets",
                   "AppIcon.appiconset", "AppIcon-1024.png")


def clamp(v, lo=0.0, hi=1.0):
    return lo if v < lo else hi if v > hi else v


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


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


def render():
    top = (0.055, 0.145, 0.235)      # deep navy
    bottom = (0.075, 0.290, 0.270)   # teal
    plate = (0.965, 0.968, 0.955)
    frame = (0.106, 0.267, 0.510)    # plate-frame blue
    check = (0.145, 0.620, 0.400)    # spot green
    shadow = (0.0, 0.0, 0.0)

    cx = cy = SIZE / 2.0
    half_w, half_h = 372.0, 212.0
    radius = 56.0
    band = 26.0

    # Check mark geometry, relative to plate centre.
    p0 = (cx - 146.0, cy + 4.0)
    p1 = (cx - 42.0, cy + 96.0)
    p2 = (cx + 152.0, cy - 104.0)
    stroke = 44.0

    rows = []
    for y in range(SIZE):
        row = bytearray()
        for x in range(SIZE):
            px, py = x + 0.5, y + 0.5

            # Background: vertical gradient plus a soft corner vignette.
            colour = mix(top, bottom, y / (SIZE - 1.0))
            dx, dy = (px - cx) / cx, (py - cy) / cy
            vignette = clamp((dx * dx + dy * dy) ** 0.5 / 1.30)
            colour = mix(colour, (0.01, 0.04, 0.06), 0.42 * vignette * vignette)

            # Plate drop shadow: the same box, offset down, soft edge.
            shade = coverage(sd_rounded_box(px, py - 26.0, cx, cy, half_w + 6.0,
                                            half_h + 6.0, radius + 6.0) - 18.0)
            if shade > 0:
                colour = mix(colour, shadow, 0.28 * shade)

            # Plate body.
            d_plate = sd_rounded_box(px, py, cx, cy, half_w, half_h, radius)
            a_plate = coverage(d_plate)
            if a_plate > 0:
                colour = mix(colour, plate, a_plate)

            # Frame: a rounded ring just inside the plate edge.
            d_ring = abs(sd_rounded_box(px, py, cx, cy, half_w - 18.0,
                                        half_h - 18.0, radius - 10.0))
            a_ring = coverage(d_ring - band / 2.0) * coverage(d_plate)
            if a_ring > 0:
                colour = mix(colour, frame, a_ring * 0.92)

            # Check mark: two capsules with round caps.
            d_check = min(sd_segment(px, py, p0[0], p0[1], p1[0], p1[1]),
                          sd_segment(px, py, p1[0], p1[1], p2[0], p2[1])) - stroke
            a_check = coverage(d_check)
            if a_check > 0:
                colour = mix(colour, check, a_check)

            row += bytes((int(clamp(colour[0]) * 255 + 0.5),
                          int(clamp(colour[1]) * 255 + 0.5),
                          int(clamp(colour[2]) * 255 + 0.5),
                          255))
        rows.append(bytes(row))
    return b"".join(rows)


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
    # Render rows as full-width RGB, then hand them to the encoder.
    data = render()
    stride = SIZE * 4
    rows = [data[i:i + stride][: SIZE * 3] for i in range(0, len(data), stride)]
    # render() emits RGBA; convert to RGB by dropping alpha.
    rgb_rows = []
    for y in range(SIZE):
        line = data[y * stride:(y + 1) * stride]
        rgb_rows.append(bytes(b for i, b in enumerate(line) if i % 4 != 3))
    size = write_png(OUT, SIZE, SIZE, rgb_rows)
    print(f"wrote {OUT} ({size} bytes)")
