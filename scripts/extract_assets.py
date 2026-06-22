#!/usr/bin/env python3
"""Crop and copy PPT mockup assets into the Flutter app's assets/images/ tree.

The PPT media images are AI-generated mockups used for design reference.
This script extracts the regions we want to ship as placeholder assets.
Run once: `python3 scripts/extract_assets.py`
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "input/260225_Gameplay_vDraft (1) (Copy)/ppt/media"
DST = ROOT / "assets/images"


def open_src(name):
    return Image.open(SRC / name).convert("RGBA")


def trim_whitespace(im, thresh=245):
    """Trim near-white borders, preserving transparency channel."""
    bg = Image.new("RGBA", im.size, (255, 255, 255, 255))
    comp = Image.alpha_composite(bg, im).convert("L")
    bbox = comp.point(lambda p: 0 if p >= thresh else 255).getbbox()
    return im.crop(bbox) if bbox else im


def save(im, rel_path):
    out = DST / rel_path
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out)
    print(f"  {rel_path}  {im.size[0]}x{im.size[1]}")


print("Splash:")
# image2.png — full hero, as-is
im2 = open_src("image2.png")
save(im2, "splash/hero.png")

print("\nDomain icons (from image5.png — 5 icons in a row):")
im5 = open_src("image5.png")
# Five circular icons laid out horizontally across the 1536-wide canvas.
# Visually, each is in its own fifth, roughly centered.
domains = ["literature", "art", "geography", "history", "science"]
w, h = im5.size
slice_w = w // 5
for i, name in enumerate(domains):
    box = (i * slice_w, 0, (i + 1) * slice_w, h)
    tile = im5.crop(box)
    tile = trim_whitespace(tile)
    save(tile, f"domains/{name}.png")

print("\nUI chrome:")
# UI bar crops: skip whitespace-trim — bar interiors are light fills and the
# trim shaves them off. Use precise percentage boxes instead.

# image9.png — coin bar at top, three domain icons below.
im9 = open_src("image9.png")
w, h = im9.size
coin_bar = im9.crop((int(w * 0.12), int(h * 0.10), int(w * 0.72), int(h * 0.38)))
save(coin_bar, "ui/coin_bar.png")

# image10.png — two XP bars stacked; take the top bar.
im10 = open_src("image10.png")
w, h = im10.size
xp_bar = im10.crop((int(w * 0.05), int(h * 0.08), int(w * 0.95), int(h * 0.48)))
save(xp_bar, "ui/xp_bar.png")

# image11.png — Certainty bar (wooden frame with red/green gauge).
im11 = open_src("image11.png")
w, h = im11.size
certainty = im11.crop((int(w * 0.08), int(h * 0.20), int(w * 0.92), int(h * 0.82)))
save(certainty, "ui/certainty_bar.png")

# image12.png — two buttons; Back (left ~1/3) and Next Question (right ~2/3)
im12 = open_src("image12.png")
w, h = im12.size
back_btn = im12.crop((int(w * 0.08), int(h * 0.38), int(w * 0.30), int(h * 0.62)))
back_btn = trim_whitespace(back_btn)
save(back_btn, "ui/button_back.png")
next_btn = im12.crop((int(w * 0.37), int(h * 0.38), int(w * 0.78), int(h * 0.62)))
next_btn = trim_whitespace(next_btn)
save(next_btn, "ui/button_next.png")

# image13.png — question mark icon (whole image is the icon with whitespace)
im13 = open_src("image13.png")
qmark = trim_whitespace(im13)
save(qmark, "ui/icon_question.png")

# image14.png — coin stack (left half) + XP coin (right half)
im14 = open_src("image14.png")
w, h = im14.size
coin_stack = im14.crop((int(w * 0.15), int(h * 0.20), int(w * 0.50), int(h * 0.80)))
coin_stack = trim_whitespace(coin_stack)
save(coin_stack, "ui/icon_coin.png")
xp_coin = im14.crop((int(w * 0.52), int(h * 0.20), int(w * 0.85), int(h * 0.80)))
xp_coin = trim_whitespace(xp_coin)
save(xp_coin, "ui/icon_xp.png")

# image15.png — full portrait (Hemingway sample)
im15 = open_src("image15.png")
save(im15, "ui/author_sample.png")

print("\nLibrary:")
# image16.png — full library room background
im16 = open_src("image16.png")
save(im16, "library/room_bg.png")

# image20.png, image21.png, image22.png — three clock furniture items
im20 = trim_whitespace(open_src("image20.png"))
save(im20, "library/items/grandfather_clock.png")
im21 = trim_whitespace(open_src("image21.png"))
save(im21, "library/items/cuckoo_clock.png")
im22 = trim_whitespace(open_src("image22.png"))
save(im22, "library/items/wall_clock.png")

print("\nLeaderboard:")
# image19.png — leaderboard hero, full
im19 = open_src("image19.png")
im19 = trim_whitespace(im19)
save(im19, "leaderboard/hero.png")

print("\nNav icons (image4.png — Home / Library / Settings in a row):")
im4 = open_src("image4.png")
w, h = im4.size
nav_slice = w // 3
for i, name in enumerate(["home", "library", "settings"]):
    tile = im4.crop((i * nav_slice, 0, (i + 1) * nav_slice, h))
    tile = trim_whitespace(tile)
    save(tile, f"ui/nav_{name}.png")

print("\nMockup references (not for direct shipping — design reference only):")
# Save the full home and library screen mockups for developer reference.
# These are NOT loaded by the app; they live alongside the extracted assets
# so the implementer can compare screens to the PPT targets.
save(open_src("image17.png"), "mockups/home_screen_reference.png")
save(open_src("image18.png"), "mockups/library_screen_reference.png")

print("\nDone.")
