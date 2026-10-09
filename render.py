#!/usr/bin/env python3
"""Render frames for a seamless Ubuntu-logo live wallpaper.

The logo turns 120 degrees clockwise per loop. Because it has three-fold
symmetry, and each dot's colour is phase-shifted by a third, the last frame
flows straight back into the first.

Usage: render.py OUTPUT_DIR [--width W] [--height H] [--frame N]
"""
import argparse
import math
import os

import cairo

FPS = 30
LOOP_S = 30                      # one 120-degree turn (a full turn takes 3 loops)
FRAMES = FPS * LOOP_S
COLOR_PERIOD = LOOP_S / (4 / 3)  # LOOP_S / COLOR_PERIOD must be 1/3 mod 1

# Logo geometry in the units of the 32x32 Ubuntu logo SVG
LOGO_SCALE = 20 / 1080           # SVG unit as a fraction of screen height
RING_R = 9.7
RING_W = 2.75
DOT_ORBIT = 9.04
DOT_R = 3.35
GAP_R = 4.8                      # ring is cut away within this radius of each dot
DOT0_ANGLE = math.radians(182.7)

BG_INNER = (0x5E, 0x27, 0x50)    # light aubergine
BG_OUTER = (0x2C, 0x00, 0x1E)    # Ubuntu dark aubergine
RING = (1, 1, 1)
PALETTE = [(0xE9, 0x54, 0x20),   # Ubuntu orange
           (0xF9, 0x9B, 0x11),   # warm yellow
           (0xFF, 0xFF, 0xFF),   # white
           (0xC7, 0x16, 0x2B)]   # red


def rgb(c):
    return tuple(v / 255 for v in c)


def smooth(t):
    return t * t * (3 - 2 * t)


def colour_at(phase):
    """Smoothly cycle through PALETTE; phase in [0, 1) is one full cycle."""
    x = (phase % 1.0) * len(PALETTE)
    i = int(x)
    f = smooth(x - i)
    a, b = rgb(PALETTE[i]), rgb(PALETTE[(i + 1) % len(PALETTE)])
    return tuple(a[k] + (b[k] - a[k]) * f for k in range(3))


def background(w, h):
    surf = cairo.ImageSurface(cairo.FORMAT_RGB24, w, h)
    cr = cairo.Context(surf)
    g = cairo.RadialGradient(w / 2, h / 2, 0, w / 2, h / 2, math.hypot(w, h) / 2)
    g.add_color_stop_rgb(0, *rgb(BG_INNER))
    g.add_color_stop_rgb(1, *rgb(BG_OUTER))
    cr.set_source(g)
    cr.paint()
    return surf


def frame(cr, bg, n, w, h):
    t = n / FPS
    rot = math.radians(120) * n / FRAMES        # clockwise (y points down)
    cx, cy = w / 2, h / 2
    u = h * LOGO_SCALE

    cr.set_source_surface(bg)
    cr.paint()

    dots = []
    for i in range(3):
        a = DOT0_ANGLE + rot + math.radians(120) * i
        dots.append((cx + DOT_ORBIT * u * math.cos(a),
                     cy + DOT_ORBIT * u * math.sin(a),
                     colour_at(t / COLOR_PERIOD + i / 3)))

    # Soft glow under each dot, drawn first so it doesn't tint the ring
    for x, y, c in dots:
        glow = cairo.RadialGradient(x, y, DOT_R * u * 0.8, x, y, DOT_R * u * 2.6)
        glow.add_color_stop_rgba(0, *c, 0.35)
        glow.add_color_stop_rgba(1, *c, 0)
        cr.set_source(glow)
        cr.arc(x, y, DOT_R * u * 2.6, 0, 2 * math.pi)
        cr.fill()

    # Ring, with gaps cut out around each dot
    cr.push_group()
    cr.set_source_rgb(*RING)
    cr.set_line_width(RING_W * u)
    cr.arc(cx, cy, RING_R * u, 0, 2 * math.pi)
    cr.stroke()
    cr.set_operator(cairo.OPERATOR_CLEAR)
    for x, y, _ in dots:
        cr.arc(x, y, GAP_R * u, 0, 2 * math.pi)
        cr.fill()
    cr.pop_group_to_source()
    cr.paint()

    # Dots
    for x, y, c in dots:
        cr.set_source_rgb(*c)
        cr.arc(x, y, DOT_R * u, 0, 2 * math.pi)
        cr.fill()


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("out", help="directory to write fNNNN.png frames into")
    p.add_argument("--width", type=int, default=1920)
    p.add_argument("--height", type=int, default=1080)
    p.add_argument("--frame", type=int, help="render only this frame (for previews)")
    args = p.parse_args()

    w, h = args.width, args.height
    os.makedirs(args.out, exist_ok=True)
    bg = background(w, h)
    surf = cairo.ImageSurface(cairo.FORMAT_RGB24, w, h)
    cr = cairo.Context(surf)
    frames = [args.frame] if args.frame is not None else range(FRAMES)
    for n in frames:
        frame(cr, bg, n, w, h)
        surf.write_to_png(os.path.join(args.out, f"f{n:04d}.png"))
        if args.frame is None and n % 100 == 0:
            print(f"  frame {n}/{FRAMES}", flush=True)


if __name__ == "__main__":
    main()
