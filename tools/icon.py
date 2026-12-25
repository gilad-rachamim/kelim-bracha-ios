# -*- coding: utf-8 -*-
"""אייקון: צלחת פורצלן לבנה, שוליים כחולים, רימון. python -X utf8 tools/icon.py"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

S = 4
W = 1024 * S
ROOT = Path(__file__).parent.parent
BLUE, BLUE_D = (31, 63, 166), (22, 44, 120)
IVORY, WHITE = (247, 245, 239), (255, 254, 250)
LEMON = (242, 194, 48)
RED, RED_D, SEED = (176, 30, 52), (128, 16, 38), (232, 74, 96)

img = Image.new("RGB", (W, W), LEMON)
d = ImageDraw.Draw(img)


def circle(cx, cy, r, **kw):
    d.ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], **kw)


circle(522, 536, 446, fill=(214, 166, 30))   # צל
circle(512, 512, 446, fill=WHITE)
circle(512, 512, 420, fill=BLUE)
circle(512, 512, 352, fill=WHITE)
for i in range(36):                           # עיטור נקודות על השוליים
    a = 2 * math.pi * i / 36
    circle(512 + 386 * math.cos(a), 512 + 386 * math.sin(a), 13, fill=WHITE)
circle(512, 512, 322, outline=BLUE, width=8 * S)
circle(512, 512, 296, fill=IVORY)


def poly(pts, fill):
    d.polygon([(x * S, y * S) for x, y in pts], fill=fill)


# כתר הרימון
poly([(440, 372), (424, 268), (470, 318), (512, 252), (554, 318), (600, 268), (584, 372)], RED_D)
circle(512, 560, 208, fill=RED)
# פתח עם גרגירים
circle(548, 586, 112, fill=IVORY)
for x, y in [(548, 586), (548, 530), (548, 642), (500, 558), (596, 558), (500, 614), (596, 614),
             (474, 586), (622, 586), (522, 508), (574, 508), (522, 664), (574, 664)]:
    circle(x, y, 25, fill=SEED)
    circle(x - 8, y - 8, 7, fill=(255, 190, 200))
d.arc([(512 - 170) * S, (560 - 170) * S, (512 + 170) * S, (560 + 170) * S], 190, 250, fill=(235, 140, 150), width=20 * S)

out = ROOT / "Assets.xcassets/AppIcon.appiconset/icon.png"
img.resize((1024, 1024), Image.LANCZOS).save(out)
print(out)
