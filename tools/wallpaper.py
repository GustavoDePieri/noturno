#!/usr/bin/env python3
"""Draws the Noturno wallpaper (original artwork, no source images).
Usage: wallpaper.py OUTPUT.jpg [WIDTH HEIGHT]"""
import sys
import numpy as np
from PIL import Image, ImageFilter

out = sys.argv[1]
W, H = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (3840, 2160)
rng = np.random.default_rng(23)
k = H / 2160
horizon = int(H * .70)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)


def ramp(t, stops):
    p = [s[0] for s in stops]
    return np.stack([np.interp(t, p, [int(s[1][i:i + 2], 16) for s in stops]) for i in (1, 3, 5)], -1).astype(np.float32)


# sky
sky = ramp(np.arange(H) / horizon, [(0, '#080a18'), (.30, '#0e1330'), (.58, '#1b2660'), (.80, '#34479c'), (.93, '#5a6fd0'), (1, '#8a97e6')])
img = np.repeat(sky[:, None, :], W, 1)

# soft light on the horizon, off centre
gx, gy = W * .34, horizon * 1.0
g = np.exp(-(((xx - gx) / (W * .30)) ** 2 + ((yy - gy) / (H * .17)) ** 2))
img += g[..., None] * np.array([92, 74, 60], np.float32)

# stars: many faint, few bright. Kept apart so the lake does not mirror them
base_sky = img.copy()
n = 1100
sx, sy = rng.integers(0, W, n), (rng.random(n) ** 1.5 * horizon * .86).astype(int)
stars = np.zeros((H, W), np.float32)
stars[sy, sx] = rng.random(n) ** 3 * 235 + 25
soft = np.asarray(Image.fromarray(np.clip(stars, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1 * k)), np.float32) * 5.5
big = np.zeros((H, W), np.uint8)
for _ in range(26):
    a, b = rng.integers(0, W), int(rng.random() ** 1.3 * horizon * .7)
    big[b, a] = 255
soft += np.asarray(Image.fromarray(big).filter(ImageFilter.GaussianBlur(2.2 * k)), np.float32) * 26
img += (soft * np.clip(1.15 - yy / horizon, 0, 1))[..., None] * np.array([.86, .92, 1], np.float32)

# crescent moon and its glow
mx, my, r = W * .335, H * .245, 78 * k
d = np.hypot(xx - mx, yy - my)
cut = np.hypot(xx - (mx + r * .52), yy - (my - r * .20))
img += (np.exp(-d / (r * 2.6)) * 58 + np.exp(-d / (r * 9)) * 26)[..., None] * np.array([.72, .82, 1.15], np.float32)
moon = np.clip(r - d + .5, 0, 1) * np.clip(cut - r * .93 + .5, 0, 1)
img = img * (1 - moon[..., None]) + np.array([240, 243, 255], np.float32) * moon[..., None]

extra, img, open_sky = img - base_sky, base_sky, np.ones((H, W, 1), np.float32)


def ridge(seed, base, amp, rough, scale):
    r = np.random.default_rng(seed)
    x, y, a, f = np.arange(W) / W, np.zeros(W), 1.0, scale
    for _ in range(9):
        pts = r.random(int(f) + 3)
        t = x * f
        i = t.astype(int)
        u = t - i
        u = u * u * (3 - 2 * u)
        y += a * (pts[i] * (1 - u) + pts[i + 1] * u - .5)
        a *= rough
        f *= 2.05
    return horizon - base * H - y * amp * H


# mountains, far to near
for seed, base, amp, rough, scale, top, bottom in [
        (5, .135, .150, .47, 3.2, '#40519f', '#6474c8'),
        (11, .085, .125, .46, 4.0, '#2f3d86', '#4a5cb0'),
        (29, .045, .085, .47, 5.0, '#1c2658', '#2f3d80'),
        (41, .012, .042, .50, 7.0, '#0d1230', '#161e48')]:
    line = ridge(seed, base, amp, rough, scale)
    m = np.clip(yy - line[None, :] + .5, 0, 1)[..., None]
    t = np.clip((yy - line[None, :]) / (H * .16), 0, 1)
    a, b = (np.array([int(c[i:i + 2], 16) for i in (1, 3, 5)], np.float32) for c in (top, bottom))
    col = a + (b - a) * t[..., None]
    img = img * (1 - m) + col * m
    open_sky *= 1 - m
    img += (np.exp(-(((xx - gx) / (W * .28)) ** 2)) * np.clip(t, 0, 1) * m[..., 0] * 12)[..., None] * np.array([1, .8, .7], np.float32)

# lake: mirrored and darkened, with ripples that grow towards the viewer
land = img[:horizon].copy()
depth = np.arange(H - horizon)
rip = np.random.default_rng(3)
water = np.empty((H - horizon, W, 3), np.float32)
phase = rip.random(6) * 6.28
for dd in depth:
    f = dd / (H - horizon)
    src = horizon - 1 - int(dd * 1.55 + (rip.random() - .5) * f * 34 * k)
    row = land[max(0, min(horizon - 1, src))]
    sh = int(sum(np.sin(dd / (3.2 * k * (1 + f * 5)) * (j + 1) * .7 + phase[j]) for j in range(6)) * (1 + f * 6) * k)
    water[dd] = np.roll(row, sh, 0)
water = np.asarray(Image.fromarray(np.clip(water, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.4 * k)), np.float32)
fd = (depth / (H - horizon))[:, None, None]
water = water * (.80 - .42 * fd) + np.array([10, 14, 38], np.float32) * (.20 + .42 * fd)
gl = np.exp(-(((xx[horizon:] - mx) / (W * .012 * (1 + 3.2 * fd[..., 0]))) ** 2)) * (.55 + .45 * np.sin(yy[horizon:] / (3.4 * k) + np.sin(xx[horizon:] / (70 * k)) * 1.6)) * (1 - fd[..., 0]) ** .7
water += gl[..., None] * np.array([70, 80, 104], np.float32)
img[:horizon] += (extra * open_sky)[:horizon]
img[horizon:] = water
haze = np.exp(-((yy - horizon) / (H * .012)) ** 2)[..., None]
img += haze * np.array([26, 30, 52], np.float32)

# fine grain hides the steps in the gradients
img += rng.normal(0, 1.5, (H, W, 1)).astype(np.float32)
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(out, quality=93, subsampling=0)
