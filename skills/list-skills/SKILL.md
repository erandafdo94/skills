---
name: list-skills
description: List every skill available locally, grouped by where it comes from — installed by the user, from plugins, built into Claude, and other agents' skills in ~/.agents — each with a short label. Use when the user asks what skills they have, which skills are available or installed, to "list my skills", or whether a skill for something exists.
---

# List local skills

Get the data:

```bash
python3 ~/.claude/skills/list-skills/scripts/list_skills.py --json
```

Add `--filter <text>` when the user asks whether a skill for a topic exists. (Without `--json` the script prints a quick terminal view.)

Each entry's `source` tells you which section it goes in:

| source | section |
|---|---|
| `installed` | 👤 Installed by you (`~/.claude/skills`, plus project `.claude/skills`) |
| `plugin:<id>` | 🧩 From plugins (installed plugins, plus plugins synced from claude.ai) |
| `claude` | 🤖 Built into Claude, "from your claude.ai account" part |
| `other-agents` | 🗂 Other stuff in `~/.agents` (Claude Code doesn't load these) |

**Built-in Claude Code skills aren't on disk.** Take them from your own available-skills list in this session: every skill there that the script didn't return (e.g. `loop`, `simplify`, `code-review`, `init`, `security-review`, `schedule`, `run`, `update-config`, `claude-api`, `artifact-*`, `dataviz`). They go in 🤖 Built into Claude, "ships with Claude Code" part.

## Output format: ADHD-friendly

Show exactly four sections, in this order. Do not paste the script output. Match [example-output.md](example-output.md) exactly: same headline line, emojis, headings, sub-headings and label style. That example cuts lists short with `…`; your real output lists every skill.

```
🧰 **N skills ready** · 👤 a yours · 🧩 b plugins · 🤖 c built-in · 🗂 d in ~/.agents

## 👤 Installed by you (a)
- `name`: label

## 🧩 From plugins (b)
**plugin-name** (n): type as `plugin-name:skill`
- `skill`: label

## 🤖 Built into Claude (c)
**Ships with Claude Code** (n)
- `name`: label
**From your claude.ai account** (n): type as `anthropic-skills:name`
- `name`: label

## 🗂 Other stuff in ~/.agents (d): not loaded by Claude Code
- `name`: label
```

Rules:
- The label is **at most 5 words**, and you write it yourself from the description. Never copy description text.
- In 🧩, give each plugin its own bold sub-heading, with the biggest plugin first. Put near-duplicates on one line (`grill-me` / `grilling` / `grill-with-docs`: stress-test a plan). Mark disabled plugins `(off)`.
- In 🗂, list only skills not already shown above, and end with `+ N copies of skills above (hidden)`.
- Sort alphabetically within each group. No tables, paths or paragraphs.
- End with one tip line: `💡 Run any skill with /name, or just ask in plain words.`
