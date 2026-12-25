# -*- coding: utf-8 -*-
"""בונה את Sources/data.json מתוך tools/sources ו-tools/foods.py.  python -X utf8 tools/build_data.py"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
SRC = HERE / "sources"
sys.path.insert(0, str(HERE))
from foods import GROUPS  # noqa: E402

N = r"[֑-ׇ]*"
SHEM = "יְיָ"


def shem(t):
    t = re.sub(f"י{N}ה{N}ו{N}ה{N}", SHEM, t)
    t = t.replace("י‑י", SHEM).replace("‑", "").replace("‏", "")
    t = re.sub(f"(?<![א-ת֑-ׇ])י{N}י{N}(?![א-ת])", SHEM, t)
    t = re.sub(r"(?<![א-ת])ה'(?![א-ת])", SHEM, t)
    return t


def clean(t):
    t = shem(t)
    t = re.sub(r"<br\s*/?>", "\n", t)
    t = re.sub(r"<[^>]+>", "", t)
    return re.sub(r"[ \t]+", " ", t).strip()


def runs(t):
    """פסקה -> רשימת קטעים; s=True להוראות (small)."""
    t = shem(t)
    t = re.sub(r"<br\s*/?>", "\n", t)
    out, depth = [], 0
    for tok in re.split(r"(<[^>]+>)", t):
        if tok.startswith("<small"):
            depth += 1
        elif tok.startswith("</small"):
            depth = max(0, depth - 1)
        elif tok.startswith("<") or not tok:
            continue
        else:
            s = depth > 0
            if out and out[-1]["s"] == s:
                out[-1]["t"] += tok
            else:
                out.append({"t": tok, "s": s})
    for r in out:
        r["t"] = re.sub(r"[ \t]+", " ", r["t"])
    return out


def load(name):
    return json.loads((SRC / f"{name}.json").read_text(encoding="utf-8"))["text"]


raw = (SRC / "brachon-data.js").read_text(encoding="utf-8")
brachon = json.loads(raw[raw.index("{"): raw.rindex("}") + 1])


def segs(*keys):
    return [runs(s) for k in keys for s in brachon[k]["segs"] if s.strip()]


enjoy = load("em_enjoy")
meal = load("sef_meal")
first = {"M": clean(enjoy[2]), "G": clean(enjoy[4]), "Z": clean(enjoy[6]),
         "A": clean(enjoy[8]), "S": clean(enjoy[10]), "L": clean(meal[5])}
first["R"], first["Z7"] = first["M"], first["Z"]

nefashot = {"edot": clean(enjoy[12]), "ashkenaz": clean(load("ash_nefashot")[4]),
            "sefard": clean(load("sef_nefashot")[2])}


def after_small(t):
    return clean(re.sub(r"^(\s*<small>.*?</small>)+", "", t))


def meein_ash():
    t = load("ash_meein")
    body = t[4]
    close = lambda a, b: [a, b]
    return {
        "start": clean(t[0]),
        "open": {k: after_small(t[i]).replace("—", "") for k, i in (("mez", 1), ("gefen", 2), ("etz", 3))},
        "middle": clean(body),
        "close": {"mez": close("וְעַל הַמִּחְיָה", "וְעַל הַמִּחְיָה"),
                  "gefen": close("וְעַל פְּרִי הַגָּֽפֶן", "וְעַל פְּרִי גַפְנָהּ"),
                  "etz": close("וְעַל הַפֵּרוֹת", "וְעַל פֵּרוֹתֶיהָ")},
        "chatima": clean(t[8]),
    }


def meein_sef():
    t = load("sef_meein")
    season = "\n".join(clean(x) for x in t[8:12])
    return {
        "start": clean(t[2]).rstrip(":"),
        "open": {k: after_small(t[i]).rstrip(":") for k, i in (("mez", 5), ("gefen", 3), ("etz", 4))},
        "middle": clean(t[7]) + "\n" + season + "\n" + re.sub(r" וְעַל:$", "", clean(t[12])),
        "close": {"mez": ["וְעַל הַמִחְיָה וְעַל הַכַּלְכָּלָה", "וְעַל הַמִחְיָה וְעַל הַכַּלְכָּלָה"],
                  "gefen": ["וְעַל פְּרִי הַגָּפֶן", "וְעַל פְּרִי גַפְנָהּ"],
                  "etz": ["וְעַל הַפֵּרוֹת", "וְעַל פֵּרוֹתֶיהָ"]},
        "chatima": "בָּרוּךְ אַתָּה יְיָ עַל הָאָרֶץ",
    }


def meein_em():
    t = load("em_meein")
    season = "\n".join(clean(x) for x in t[6:13])
    return {
        "start": clean(t[1]),
        "open": {k: after_small(t[i]).replace("(וְ)", "") for k, i in (("mez", 2), ("gefen", 3), ("etz", 4))},
        "middle": clean(t[5]) + "\n" + season + "\n" + clean(t[13]),
        "close": {"mez": ["וְעַל הַמִּחְיָה וְעַל הַכַּלְכָּלָה", "וְעַל מִחְיָתָהּ וְעַל כַּלְכָּלָתָהּ"],
                  "gefen": ["וְעַל פְּרִי הַגֶּֽפֶן", "וְעַל פְּרִי גַפְנָהּ"],
                  "etz": ["וְעַל הַפֵּרוֹת", "וְעַל פֵּרוֹתֶֽיהָ"]},
        "chatima": "בָּרוּךְ אַתָּה יְיָ, עַל הָאָרֶץ",
    }


nusach = {
    "edot": {"name": "עדות המזרח", "bentch": segs("em_mazon"), "meein": meein_em(), "nefashot": nefashot["edot"],
             "credit": "סידור עדות המזרח, מהדורת שלייסבו, CC0, דרך ספריא"},
    "ashkenaz": {"name": "אשכנז", "bentch": segs("ash_mazon"), "meein": meein_ash(), "nefashot": nefashot["ashkenaz"],
                 "credit": "ברכת המזון: סידור מצודה (1981), CC-BY. שאר הברכות: סידור אשכנז מהדורת דעת, נחלת הכלל. דרך ספריא"},
    "sefard": {"name": "ספרד", "bentch": segs("sef_mazon", "sef_mazon_end", "sef_mazon_shichecha"),
               "meein": meein_sef(), "nefashot": nefashot["sefard"],
               "credit": "סידור ספרד, תורת אמת, CC-BY-NC. סוף ברכת המזון: סידור מצודה (1981), CC-BY. דרך ספריא"},
}


def gem(n):
    out = ""
    for v, c in ((400, "ת"), (300, "ש"), (200, "ר"), (100, "ק"), (90, "צ"), (80, "פ"), (70, "ע"), (60, "ס"),
                 (50, "נ"), (40, "מ"), (30, "ל"), (20, "כ"), (10, "י"), (9, "ט"), (8, "ח"), (7, "ז"), (6, "ו"),
                 (5, "ה"), (4, "ד"), (3, "ג"), (2, "ב"), (1, "א")):
        while n >= v:
            if n in (15, 16):
                return out + ("טו" if n == 15 else "טז")
            out += c
            n -= v
    return out


def ref(s):
    a, b = map(int, s.split(":"))
    return f"שולחן ערוך אורח חיים, סימן {gem(a)}, סעיף {gem(b)}"


AFTER = {"L": "bentch", "M": "michya", "R": "nefashot", "G": "gefen", "Z": "nefashot", "Z7": "etz",
         "A": "nefashot", "S": "nefashot"}

foods, seen = [], set()
for i, f in enumerate(GROUPS):
    assert f["name"] not in seen, f["name"]
    seen.add(f["name"])
    item = {"id": f["name"], "name": f["name"], "aliases": f["aliases"], "cat": f["cat"], "code": f["code"],
            "after": AFTER[f["code"]], "source": ref(f["src"]), "note": f["note"]}
    if f["alt"]:
        item["alt"] = f["alt"]
        item["altNote"] = f["altnote"]
    foods.append(item)

cats = [["bread", "לחם ומאפה", "takeoutbag.and.cup.and.straw"], ["grain", "מזונות", "birthday.cake"],
        ["fruit", "פירות", "apple.logo"], ["veg", "ירקות", "carrot"], ["nuts", "קטניות ואגוזים", "leaf"],
        ["animal", "בשר, דג וחלב", "fish"], ["drink", "משקאות", "cup.and.saucer"], ["sweet", "ממתקים", "gift"]]

rules = [
    ["פרי הגדל על עץ: בורא פרי העץ.", ref("202:1")],
    ["מה שגדל מן האדמה: בורא פרי האדמה.", ref("203:1")],
    ["מה שאין גידולו מן הארץ (בשר, דג, ביצה, חלב, פטריות): שהכל.", ref("204:1")],
    ["תבשיל או מאפה מחמשת מיני דגן (שאינו לחם): בורא מיני מזונות.", ref("208:2")],
    ["מאכל מעורב: מברכים על העיקר, והוא פוטר את הטפל.", ref("212:1")],
    ["ספק ברכה: שהכל נהיה בדברו. כדאי לשאול רב.", ref("204:13")],
    ["ברכה אחרונה: רק כשאכל כזית.", ref("210:1")],
]

data = {"first": first, "nusach": nusach, "cats": cats, "foods": foods, "rules": rules}
out = HERE.parent / "Sources" / "data.json"
out.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
print("foods", len(foods), "bytes", out.stat().st_size, "disputed", sum(1 for f in foods if "alt" in f))
for k, v in nusach.items():
    m = v["meein"]
    print(k, len(v["bentch"]), "| open", m["open"], "| start", m["start"], "| mid-end", m["middle"][-90:], "|", m["chatima"])
print(first)
print(nefashot["ashkenaz"])
assert not re.search(f"י{N}ה{N}ו{N}ה", json.dumps(data, ensure_ascii=False))
