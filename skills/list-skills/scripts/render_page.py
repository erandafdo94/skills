"""Render the searchable skills page.

Joins live skill data (list_skills.collect) with Claude-written labels and
categories from ../skills-data.json, then writes ../page/index.html.

Exit code 2 and a list of names when a skill has no label yet: add them to
skills-data.json and run again. Labels for skills no longer on disk are
reported as stale (built-ins, marked "src": "builtin", are kept).
"""
import datetime
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
from list_skills import collect  # noqa: E402

CATS = ["eng", "arch", "cloud", "prod", "ui", "docs", "claude", "agents"]


def tag(source):
    if source == "installed":
        return "you"
    if source.startswith("plugin:"):
        return "plugin"
    if source in ("claude", "builtin"):
        return "builtin"
    return "agents"


def main():
    labels = json.loads((ROOT / "skills-data.json").read_text(encoding="utf-8"))
    raw = collect()
    loaded = {s["name"].split(":")[-1] for s in raw if s["source"] != "other-agents"}
    rows, missing, seen = [], [], set()

    for s in raw:
        name, src = s["name"], s["source"]
        desc = " ".join(s["description"].split())
        if src == "other-agents" and name in loaded:
            twin = next(r["name"] for r in raw if r["source"] != "other-agents" and r["name"].split(":")[-1] == name)
            rows.append(dict(name=name, label="Copy of " + twin, cat="agents", src="agents", desc=desc, on=True, copy=True))
            continue
        meta = labels.get(name)
        if not meta:
            missing.append(name)
            continue
        seen.add(name)
        cat = "agents" if src == "other-agents" else meta["cat"]
        rows.append(dict(name=name, label=meta["label"], cat=cat, src=tag(src), desc=desc, on=bool(s["enabled"]), copy=False))

    for name, meta in labels.items():
        if meta.get("src") == "builtin":
            seen.add(name)
            rows.append(dict(name=name, label=meta["label"], cat=meta["cat"], src="builtin", desc=meta.get("desc", ""), on=True, copy=False))

    if missing:
        print("MISSING LABELS (add to skills-data.json):")
        for n in sorted(missing):
            print("  " + n)
        sys.exit(2)

    bad = sorted({r["cat"] for r in rows} - set(CATS))
    if bad:
        print("UNKNOWN CATEGORIES:", ", ".join(bad))
        sys.exit(2)

    stale = sorted(set(labels) - seen)
    rows.sort(key=lambda r: (CATS.index(r["cat"]), r["name"]))
    data = dict(rows=rows, updated=datetime.date.today().isoformat())
    blob = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")
    tpl = (ROOT / "page-template.html").read_text(encoding="utf-8")
    out = ROOT / "page" / "index.html"
    out.parent.mkdir(exist_ok=True)
    out.write_text(tpl.replace("/*DATA*/null", blob), encoding="utf-8")

    counts = {}
    for r in rows:
        counts[r["src"]] = counts.get(r["src"], 0) + 1
    print("WROTE", out)
    print("COUNTS", json.dumps(counts))
    if stale:
        print("STALE LABELS (skill gone, remove from skills-data.json):", ", ".join(stale))


if __name__ == "__main__":
    main()
