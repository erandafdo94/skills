#!/usr/bin/env python3
"""List skills installed locally for Claude Code."""
import argparse
import json
import os
import re
import sys
from pathlib import Path

HOME = Path.home()
CLAUDE = HOME / ".claude"


def parse_frontmatter(path):
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return {}
    m = re.match(r"^---\s*\n(.*?)\n---", text, re.S)
    if not m:
        return {}
    meta, key = {}, None
    for line in m.group(1).splitlines():
        kv = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if kv:
            key, val = kv.group(1), kv.group(2).strip()
            if val in (">", "|", ">-", "|-"):
                val = ""
            meta[key] = val.strip("'\"")
        elif key and line.startswith((" ", "\t")):
            meta[key] = (meta[key] + " " + line.strip()).strip()
    return meta


def scan(skills_dir, source, prefix="", enabled=True, skill_dirs=None):
    out = []
    if skill_dirs is not None:
        files = [d / "SKILL.md" for d in skill_dirs if (d / "SKILL.md").is_file()]
    elif skills_dir.is_dir():
        files = sorted(skills_dir.glob("*/SKILL.md"))
    else:
        return out
    for skill_md in files:
        meta = parse_frontmatter(skill_md)
        name = meta.get("name") or skill_md.parent.name
        out.append({
            "name": prefix + name,
            "source": source,
            "enabled": enabled,
            "description": meta.get("description", ""),
            "path": str(skill_md.parent),
        })
    return out


def plugin_skills():
    out = []
    installed = CLAUDE / "plugins" / "installed_plugins.json"
    try:
        plugins = json.loads(installed.read_text()).get("plugins", {})
    except (OSError, ValueError):
        return out
    try:
        enabled_map = json.loads((CLAUDE / "settings.json").read_text()).get("enabledPlugins", {})
    except (OSError, ValueError):
        enabled_map = {}
    for plugin_id, installs in plugins.items():
        short = plugin_id.split("@")[0]
        enabled = enabled_map.get(plugin_id, False)
        for inst in installs if isinstance(installs, list) else [installs]:
            path = Path(inst.get("installPath", ""))
            dirs = None
            try:
                manifest = json.loads((path / ".claude-plugin" / "plugin.json").read_text())
                listed = manifest.get("skills")
                if isinstance(listed, str):
                    listed = [listed]
                if isinstance(listed, list):
                    dirs = []
                    for rel in listed:
                        p = (path / rel).resolve()
                        # an entry may be one skill dir or a dir of skill dirs
                        dirs += [p] if (p / "SKILL.md").is_file() else sorted(x.parent for x in p.glob("*/SKILL.md"))
            except (OSError, ValueError):
                pass
            out += scan(path / "skills", "plugin:" + plugin_id, short + ":", enabled, dirs)
    return out


def project_dirs():
    seen, cur = [], Path.cwd().resolve()
    while True:
        d = cur / ".claude" / "skills"
        if d.is_dir() and d.resolve() != (CLAUDE / "skills").resolve():
            seen.append(d)
        if cur.parent == cur:
            break
        cur = cur.parent
    return seen


def buckets(root):
    if not root.is_dir():
        return []
    return sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith("."))


def synced_plugin_skills():
    """Plugins synced from the claude.ai account: ~/.claude/plugins/synced/<bucket>/<plugin>/."""
    out = []
    for bucket in buckets(CLAUDE / "plugins" / "synced"):
        for plugin in buckets(bucket):
            try:
                name = json.loads((plugin / ".claude-plugin" / "plugin.json").read_text()).get("name")
            except (OSError, ValueError):
                continue
            name = name or plugin.name
            out += scan(plugin / "skills", "plugin:" + name + " (claude.ai)", name + ":")
    return out


def collect():
    # installed = skills the user put in ~/.claude/skills themselves, or project skills
    skills = [s for s in scan(CLAUDE / "skills", "installed") if s["name"] != "synced"]
    for d in project_dirs():
        skills += scan(d, "installed")
    # mine = skills the user wrote, kept in their skills repo (LIST_SKILLS_REPO, default ~/Projects/skills)
    repo = Path(os.environ.get("LIST_SKILLS_REPO", HOME / "Projects" / "skills")) / "skills"
    have = {s["name"]: s for s in skills}
    for s in scan(repo, "mine"):
        if s["name"] in have:
            have[s["name"]]["source"] = "mine"
        else:
            s["enabled"] = False  # in the repo but not installed, so Claude can't run it yet
            skills.append(s)
    skills += plugin_skills()
    skills += synced_plugin_skills()
    # claude = Anthropic's skills synced from the claude.ai account (invoked as anthropic-skills:name)
    for bucket in buckets(CLAUDE / "skills" / "synced"):
        skills += scan(bucket, "claude", "anthropic-skills:")
    skills += scan(HOME / ".agents" / "skills", "other-agents")
    return skills


SECTIONS = {
    "mine": ("✍️", "Made by you", "from your skills repo"),
    "installed": ("👤", "Installed by you", ""),
    "plugin": ("🧩", "From plugins", ""),
    "claude": ("🤖", "Built into Claude (from your claude.ai account)", "type as anthropic-skills:<name>"),
    "other-agents": ("🗂 ", "Other stuff in ~/.agents", "not loaded by Claude Code"),
}

LEADS = re.compile(
    r"^(use (this skill )?(when(ever)?|any time|before)[^,.;:]*[,.;:]\s*|"
    r"read this( skill)? before[^,.;:]*[,.;:]\s*|this skill should be used when[^,.;:]*[,.;:]\s*)",
    re.I,
)


def short(desc, limit=55):
    """First clause of a description, trimmed to a glanceable length."""
    d = " ".join(desc.split())
    d = LEADS.sub("", d) or d
    d = re.split(r"(?<=[.!?])\s|\s[—–-]\s|;|:\s|\(", d)[0].rstrip(" .,")
    if len(d) > limit:
        d = d[:limit].rsplit(" ", 1)[0].rstrip(" ,") + "…"
    return d[:1].upper() + d[1:]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--filter", default="")
    ap.add_argument("--full", action="store_true")
    args = ap.parse_args()

    skills = collect()
    if args.filter:
        f = args.filter.lower()
        skills = [s for s in skills if f in s["name"].lower() or f in s["description"].lower()]

    if args.json:
        json.dump(skills, sys.stdout, indent=2)
        print()
        return

    if not skills:
        print("No skills found.")
        return

    # other-agents copies of skills Claude Code already loads are noise: count them, don't list them
    loaded = {s["name"].split(":")[-1] for s in skills if s["source"] != "other-agents"}
    dupes = [s for s in skills if s["source"] == "other-agents" and s["name"] in loaded]
    skills = [s for s in skills if s not in dupes]

    groups = {}
    for s in skills:
        key = "plugin" if s["source"].startswith("plugin:") else s["source"]
        groups.setdefault(key, []).append(s)

    usable = sum(len(v) for k, v in groups.items() if k != "other-agents")
    print("🧰 %d skills you can use right now" % usable)

    for key, (icon, title, note) in SECTIONS.items():
        items = groups.get(key)
        if not items:
            continue
        print("\n%s %s (%d)" % (icon, title, len(items)))
        if key == "plugin":
            prefixes = sorted({s["name"].split(":")[0] for s in items})
            print("   type as %s" % ", ".join(p + ":<name>" for p in prefixes))
        elif note:
            print("   " + note)
        width = max(len(s["name"].split(":")[-1]) for s in items)
        for s in sorted(items, key=lambda s: s["name"]):
            name = s["name"].split(":")[-1]
            desc = " ".join(s["description"].split()) if args.full else short(s["description"])
            flag = "  (disabled)" if not s["enabled"] else ""
            print("   • %-*s  %s%s" % (width, name, desc, flag))

    if dupes:
        print("\n   + %d more in ~/.agents/skills that are copies of the above (hidden)" % len(dupes))


if __name__ == "__main__":
    main()
