"""Pacing checker for a video BEFORE rendering: reads audio/words.json + the @S(...) shot list in shots.py.
python tools/pacing.py <slug> [--json] [--format NAME]

Owner shot gate: every complete sentence is one hard-cut shot lasting 1.2-3.5 s. Sentence-to-shot matching is recorded
and reviewed in SHOT_LIST.md; this checker validates aligned per-shot durations. Overall average/cut rate, phrase word
counts, inserts and shot-type variety are informational only.

Narration checks still use the format data from docs/FORMATS.json: wpm, words in first 15 s, total length and gaps.
Format = --format, else videos/<slug>/story.json "format", else FORMATS.json default.
Shot types are read from the description prefix and cams.* recipe; tag descriptions clearly."""
import json, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    import format_preset as FP
except Exception:   # FORMATS.json missing: keep the kit usable with the in_this_world numbers
    FP = None
FALLBACK = dict(name="in_this_world", wpm=(225, 290), w15=(50, 75), length=(60, 120), cpm=(17, 50), avg=(1.2, 3.5))


def fmt_targets(slug, argv):
    if FP is None:
        return FALLBACK
    n = FP.fmt_arg(argv, slug)
    p = FP.get(n)[1]
    return dict(name=n, wpm=tuple(p["narration"]["wpm_delivered"]), w15=tuple(p["narration"]["words_first_15s"]),
                length=tuple(p["length_s"]), cpm=tuple(p["cutting"]["cuts_per_min"]), avg=tuple(p["cutting"]["avg_shot_s"]))

STUDIO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TYPES = [  # (type, description keywords, cams recipe names)
    ("insert", ("INSERT", "MACRO", "PROP", "PHONE", "CALENDAR", "WRIST", "SCREEN", "SIGN"),
     ("insert", "macro", "prop_macro")),
    ("face", ("ECU", "MCU", "CLOSE", "CU", "FACE", "REACT", "TEAR"), ("close_up", "mcu", "ecu", "eye_med", "push_in")),
    ("aerial", ("AERIAL", "DRONE", "ESTABLISH", "WIDE", "CITY", "SKY"), ("aerial_glide", "aerial_dive", "establish",
                                                                      "fly_in_window", "pull_reveal", "crane")),
    ("low", ("LOW", "HERO", "DUTCH", "POWER"), ("ground_low", "hero_low", "dutch", "dutch_push")),
    ("top", ("TOP", "OVERHEAD", "MAP", "BIRD"), ("top_down", "overhead")),
    ("move", ("RUN", "CHASE", "TRACK", "FOLLOW", "WHIP", "TRUCK"), ("run_follow", "handheld_follow", "track_side", "truck",
                                                                    "whip_pan", "whip", "pov")),
    ("two", ("OTS", "TWO", "FACE-OFF", "DIALOG"), ("ots", "two_shot")),
    ("fx", ("FLASH", "TITLE", "GRAPHIC"), ()),
]


def classify(desc, body):
    d = desc.upper()
    head = d.split(":", 1)[0] if ":" in d[:24] else ""      # the type tag prefix ("AERIAL:", "MCU two-shot:") wins
    for part in (head, d):
        for name, kws, _ in TYPES:
            if part and any(re.search(r"(^|[^A-Z])" + re.escape(k) + r"($|[^A-Z])", part) for k in kws):
                return name
    for name, kws, _ in TYPES:
        if any(re.search(r"(^|[^A-Z])" + re.escape(k) + r"($|[^A-Z])", d) for k in kws):
            return name
    for c in re.findall(r"cams\.(\w+)\(", body):
        for name, _, recipes in TYPES:
            if c in recipes:
                return name
    return "other"


def parse_shots(src):
    pat = re.compile(r"@S\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(None|\d+)\s*(?:,\s*(?P<q>['\"])(.*?)(?P=q))?")
    ms = list(pat.finditer(src))
    out = []
    for k, m in enumerate(ms):
        body = src[m.end(): ms[k + 1].start() if k + 1 < len(ms) else len(src)]
        out.append(dict(id=int(m.group(1)), a=int(m.group(2)), b=None if m.group(3) == "None" else int(m.group(3)),
                        desc=m.group(5) or "", body=body))
    return out


def main(slug, as_json=False, argv=()):
    ft = fmt_targets(slug, list(argv))
    vdir = os.path.join(STUDIO, "videos", slug)
    words = json.load(open(os.path.join(vdir, "audio", "words.json"), encoding="utf-8"))
    end = words[-1]["end"] + 0.25
    shots = parse_shots(open(os.path.join(vdir, "shots.py"), encoding="utf-8").read())
    if not shots:
        print("no @S(...) shots found in shots.py"); return 1
    t = lambda i: 0.0 if i <= 0 else words[min(i, len(words) - 1)]["start"]
    for s in shots:
        s["t0"] = t(s["a"]); s["t1"] = end if s["b"] is None else t(s["b"])
        s["len"] = s["t1"] - s["t0"]
        s["nw"] = (len(words) if s["b"] is None else s["b"]) - s["a"]
        s["hold"] = "[hold]" in s["desc"].lower()
        s["type"] = classify(s["desc"], s["body"])
    n = len(shots)
    lens = [s["len"] for s in shots]
    avg = sum(lens) / n
    # wpm over the SPOKEN span (first word start -> last word end): a lead-in silence is not slow narration
    wpm = len(words) / max(words[-1]["end"] - words[0]["start"], 1e-3) * 60
    adir = os.path.join(vdir, "audio")
    placeholder = any(re.search(r"placeholder", f, re.I) for f in (os.listdir(adir) if os.path.isdir(adir) else []))
    w15 = sum(1 for w in words if w["start"] < 15)
    gaps = [(i, round(words[i + 1]["start"] - words[i]["end"], 2)) for i in range(len(words) - 1)
            if words[i + 1]["start"] - words[i]["end"] > 0.45]
    too_long = [s["id"] for s in shots if s["len"] > 3.5]
    holds = [s for s in shots if s["hold"]]
    short = [s["id"] for s in shots if s["len"] < 1.2]
    wordy = [s["id"] for s in shots if s["nw"] > 9 and not s["hold"]]
    on_phrase = 0
    for s in shots[1:]:
        prev = words[s["a"] - 1]["word"].strip() if s["a"] > 0 else "."
        if re.search(r"[.!?,;:]$", prev) or s["nw"] >= 2:
            on_phrase += 1
    phrase_pct = on_phrase / max(1, n - 1)
    ins = sum(1 for s in shots if s["type"] == "insert") / n
    types = {}
    for s in shots:
        types[s["type"]] = types.get(s["type"], 0) + 1
    repeats = sum(1 for a, b in zip(shots, shots[1:]) if a["type"] == b["type"] and a["type"] != "other") / max(1, n - 1)
    cpm = n / end * 60
    rows = [  # (name, value, status) status: ok / FIX (soft) / FAIL (hard)
        ("format", ft["name"], "info"),
        ("length (s)", f"{end:.1f} (format {ft['length'][0]}-{ft['length'][1]})",
         "ok" if ft["length"][0] <= end <= ft["length"][1] else "FIX"),
        ("narration wpm", f"{wpm:.0f} (format {ft['wpm'][0]}-{ft['wpm'][1]})"
         + (" (PLACEHOLDER voice: re-check after the real take)" if placeholder else ""),
         "ok" if ft["wpm"][0] <= wpm <= ft["wpm"][1] else ("info" if placeholder else "FIX")),
        ("words in first 15 s", f"{w15} (format {ft['w15'][0]}-{ft['w15'][1]})",
         "ok" if ft["w15"][0] <= w15 <= ft["w15"][1] else "FIX"),
        ("gaps over 0.45 s", str(gaps) if gaps else "none", "ok" if not gaps else "FIX"),
        ("shots", f"{n} ({cpm:.0f}/min; aggregate rate is informational)", "info"),
        ("average shot (s)", f"{avg:.2f} ({avg * 30:.0f} f, format {ft['avg'][0]}-{ft['avg'][1]})",
         "info"),
        ("cuts/min vs prior refs (legacy)", f"{cpm:.0f}/min, avg {avg:.2f} s", "info"),
        ("shots over 3.5 s", str(too_long) if too_long else "none", "ok" if not too_long else "FAIL"),
        ("shots under 1.2 s", str(short) if short else "none", "ok" if not short else "FAIL"),
        ("[hold] shots", f"{len(holds)} (still subject to 1.2-3.5 s)", "info"),
        ("words per shot > 9 (legacy)", str(wordy) if wordy else "none", "info"),
        ("cuts on a phrase (legacy)", f"{phrase_pct:.0%}", "info"),
        ("prop close-ups", f"{ins:.0%} (target ~28 %)", "ok" if 0.18 <= ins <= 0.38 else "FIX"),
        ("shot types", ", ".join(f"{k} {v}" for k, v in sorted(types.items(), key=lambda x: -x[1])),
         "ok" if len([k for k in types if k != "other"]) >= 5 else "FIX"),
        ("same type back-to-back", f"{repeats:.0%}", "ok" if repeats <= 0.15 else "FIX"),
    ]
    fails = [r for r in rows if r[2] == "FAIL"]
    fixes = [r for r in rows if r[2] == "FIX"]
    if as_json:
        print(json.dumps(dict(rows=rows, shots=[{k: s[k] for k in ("id", "t0", "len", "nw", "type", "hold", "desc")}
                                                 for s in shots]), indent=1))
    else:
        for name, val, st in rows:
            print(f"[{st:4s}] {name:24s} {val}")
        hist = [0] * 5
        for l in lens:
            hist[0 if l < 1 else 1 if l < 1.5 else 2 if l < 2 else 3 if l < 2.5 else 4] += 1
        print("        length histogram  <1.0 {:.0%} | 1-1.5 {:.0%} | 1.5-2 {:.0%} | 2-2.5 {:.0%} | 2.5+ {:.0%}"
              "   (REF1: 11/32/26/21/11 %)".format(*[h / n for h in hist]))
        print("PACING OK" if not fails and not fixes else
              ("PACING FAIL: fix the FAIL items before rendering" if fails else "PACING: soft issues (FIX) above"))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], "--json" in sys.argv, sys.argv[2:]))
