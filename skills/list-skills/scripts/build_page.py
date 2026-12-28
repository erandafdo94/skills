#!/usr/bin/env python3
"""Render the skills catalog page from Claude's categorized labels plus the on-disk scan.

Usage: build_page.py labels.json out.html
Also writes skill-files.json next to out.html: every skill's Markdown files, which the page
loads when you open a skill to read it. Publish both files.
labels.json: [{"name", "category", "label", "source"?, "description"?}]
  - name: as list_skills.py --json prints it (e.g. "mattpocock-skills:tdd").
  - source/description: only for skills not on disk (built-in Claude Code skills): source "builtin".
Exits 1 and names any on-disk skill missing from labels.json, so none get dropped.
"""
import datetime
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from list_skills import collect  # noqa: E402

CATEGORIES = [
    "Engineering", "Code review & quality", "Infra & deploy", "Design & UI",
    "Writing & docs", "Research", "Data & charts", "Office files",
    "Marketing & SEO", "Productivity", "Claude setup", "Other",
]


def kind(source):
    if source.startswith("plugin:"):
        return "plugin"
    return {"other-agents": "agents"}.get(source, source)


def md_files(path):
    root = Path(path)
    if not root.is_dir():
        return []
    files = [f for f in root.rglob("*.md") if not any(p.startswith(".") or p == "node_modules" for p in f.relative_to(root).parts)]
    files.sort(key=lambda f: (f.name != "SKILL.md", len(f.relative_to(root).parts), str(f).lower()))
    return [{"path": str(f.relative_to(root)), "text": f.read_text(errors="replace")} for f in files]


def main():
    labels_path, out_path = sys.argv[1], sys.argv[2]
    labels = {e["name"]: e for e in json.loads(Path(labels_path).read_text())}

    disk = collect()
    loaded = {s["name"].split(":")[-1] for s in disk if s["source"] != "other-agents"}
    hidden = [s for s in disk if s["source"] == "other-agents" and s["name"] in loaded]
    disk = [s for s in disk if s not in hidden]

    missing = [s["name"] for s in disk if s["name"] not in labels]
    bad = [n for n, e in labels.items() if e.get("category") not in CATEGORIES]
    if missing or bad:
        if missing:
            print("Missing from labels.json: " + ", ".join(missing), file=sys.stderr)
        if bad:
            print("Unknown category for: " + ", ".join(bad) + "\nUse one of: " + ", ".join(CATEGORIES), file=sys.stderr)
        sys.exit(1)

    skills, seen, files = [], set(), {}
    for s in disk:
        e = labels[s["name"]]
        src = s["source"]
        skills.append({
            "name": s["name"], "label": e["label"], "category": e["category"],
            "source": kind(src), "enabled": s["enabled"],
            "plugin": src.split(":", 1)[1].split("@")[0] if src.startswith("plugin:") else "",
            "description": " ".join(s["description"].split()),
            "path": s["path"].replace(str(Path.home()), "~", 1),
        })
        files[s["name"]] = md_files(s["path"])
        skills[-1]["files"] = len(files[s["name"]])
        seen.add(s["name"])
    for n, e in labels.items():  # built-ins Claude listed that aren't on disk
        if n not in seen:
            skills.append({
                "name": n, "label": e["label"], "category": e["category"],
                "source": e.get("source", "builtin"), "enabled": True, "plugin": "",
                "description": " ".join(e.get("description", "").split()),
                "path": "", "files": 0,
            })
    skills.sort(key=lambda s: s["name"].split(":")[-1])

    data = {
        "generated": datetime.date.today().strftime("%-d %b %Y"),
        "categories": CATEGORIES, "hidden": len(hidden), "skills": skills,
    }
    blob = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")
    page = (Path(__file__).parent / "template.html").read_text().replace("__DATA__", blob)
    Path(out_path).write_text(page)
    files_path = Path(out_path).parent / "skill-files.json"
    files_path.write_text(json.dumps(files, ensure_ascii=False))
    counts = {}
    for s in skills:
        counts[s["source"]] = counts.get(s["source"], 0) + 1
    print(json.dumps({"out": out_path, "files": str(files_path), "total": len(skills), "by_source": counts}))


if __name__ == "__main__":
    main()
