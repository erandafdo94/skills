---
name: list-skills
description: List every skill available locally, grouped by what it's for (engineering, architecture, cloud, productivity, UI/UX, writing, Claude setup), each with a short label and a tag for where it comes from, and refresh a searchable artifact page of them. Use when the user asks what skills they have, which skills are available or installed, to "list my skills", or whether a skill for something exists.
---

# List local skills

Get the data (on Windows use `python` if `python3` isn't found):

```bash
python3 ~/.claude/skills/list-skills/scripts/list_skills.py --json
```

Add `--filter <text>` when the user asks whether a skill for a topic exists. (Without `--json` the script prints a quick terminal view.)

Each entry's `source` gives its **source tag**:

| source | tag | how to run it |
|---|---|---|
| `installed` | 👤 | `/name` |
| `plugin:<id>` | 🧩 | `/plugin-name:skill` |
| `claude` | 🤖 | `/anthropic-skills:name` |
| `other-agents` | 🗂 | not loaded by Claude Code |

**Built-in Claude Code skills aren't on disk.** Take them from your own available-skills list in this session: every skill there that the script didn't return (e.g. `loop`, `simplify`, `code-review`, `init`, `security-review`, `schedule`, `run`, `update-config`, `claude-api`, `artifact-*`, `dataviz`). Tag them 🤖, run as `/name`.

## Categories

Put every loaded skill (👤 🧩 🤖) in exactly one category, chosen by you from its description. Use these, in this order; skip a category that ends up empty:

| category | what goes there |
|---|---|
| 🛠 Engineering | coding, debugging, testing, code review, PRs, git, CI |
| 🏛 Architecture & design | module design, domain modeling, specs, planning, tickets |
| ☁️ Cloud & infra | AWS, deploy, hosting, IaC, databases, networking |
| ⚡ Productivity | stand-ups, scheduling, loops, handoffs, research, triage |
| 🎨 UI/UX & visuals | UI design, landing pages, charts, prototypes, browser |
| 📄 Docs & writing | Word/PDF/PPT/Excel, docs, writing quality |
| 🤖 Claude setup | settings, hooks, keybindings, skills, plugins, Claude API |

If a skill fits two, pick its main use. Don't invent new categories.

## Searchable page (do this every run)

The skill keeps one searchable artifact page up to date. Do these steps, then show the chat list below.

1. **Labels.** [skills-data.json](skills-data.json) maps each skill name to `label` and `cat` (`eng`, `arch`, `cloud`, `prod`, `ui`, `docs`, `claude`, `agents`). Built-in Claude Code skills also have `"src": "builtin"` and a one-sentence `desc`. Reuse existing labels; only write new ones.
2. **Render.** Run `PYTHONIOENCODING=utf-8 python3 ~/.claude/skills/list-skills/scripts/render_page.py`.
   - `MISSING LABELS`: add those names to skills-data.json and run again.
   - Also add any built-in from your session list that's missing, and drop built-ins no longer there.
   - `STALE LABELS`: remove those entries.
3. **Copy** `page/index.html` into this session's scratchpad (publish tools can't attach files from `~/.claude`).
4. **Publish** with `publish_files`, `as: "index.html"`:
   - [artifact.json](artifact.json) exists: call `get_artifact` with its slug, then pass `slug`, `base_version` (its version) and `shared_live` (its read value, unless `owner`). If the artifact is gone or the call is refused, create a new one as below.
   - No artifact.json: omit slug, pass `title: "My Claude skills"`, `icon: "list"`. Save the returned `slug` and `url` to artifact.json.
5. **Link.** Put the artifact URL on the line under the headline in the chat output: `🔎 Search them all: <url>`. Say you updated (or created) it, never "published".

## Output format: ADHD-friendly

Do not paste the script output. Match [example-output.md](example-output.md) exactly: same headline line, emojis, headings and label style. That example cuts lists short with `…`; your real output lists every skill.

```
🧰 **N skills ready** · 👤 a yours · 🧩 b plugins · 🤖 c built-in · 🗂 d in ~/.agents
🔎 Search them all: <artifact url>

## 🛠 Engineering (n)
- `name`: label 👤
- `plugin-name:skill`: label 🧩

## …one section per category…

## 🗂 Other stuff in ~/.agents (d): not loaded by Claude Code
- `name`: label
- Copies of skills above: `name`, `name`, …
```

Rules:
- The label is **at most 5 words**, and you write it yourself from the description. Never copy description text.
- Write each skill's **name as typed**: plugin skills with their prefix (`mattpocock-skills:tdd`), claude.ai skills with `anthropic-skills:`.
- End each line with its **source tag**. Mark disabled plugin skills `(off)`.
- Put **near-duplicates on one line** (`grill-me` / `grilling` / `grill-with-docs`: stress-test a plan). If a 👤 and 🧩 skill share a name, show both names on that line.
- In 🗂, give a label only to skills not already shown above. Name the rest on one final line, `Copies of skills above: …`, alphabetically. Never hide them.
- Sort alphabetically within each category. No tables, paths or paragraphs.
- End with one tip line: `💡 Run any skill with /name, or just ask in plain words.`
