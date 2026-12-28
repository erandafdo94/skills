---
name: list-skills
description: Build or refresh a searchable Claude artifact page of every skill available locally — installed by the user, from plugins, built into Claude, and other agents' skills in ~/.agents — sorted into categories like engineering, productivity and design. Use when the user asks what skills they have, which skills are available or installed, to "list my skills", to update their skills page, or whether a skill for something exists.
---

# Skills catalog artifact

Output is one artifact titled **My skills**: a search box, category and source filters, and a row per skill. Create it the first time; after that, update the same artifact so the link never changes.

**Quick question only?** If the user just asks whether a skill for X exists, run `list_skills.py --filter X` and answer in chat in 1–3 lines. Skip the page unless they ask.

## 1. Get the data

```bash
python3 ~/.claude/skills/list-skills/scripts/list_skills.py --json
```

**Built-in Claude Code skills aren't on disk.** Take them from your own available-skills list in this session: every skill there that the script didn't return (e.g. `loop`, `simplify`, `code-review`, `init`, `security-review`, `schedule`, `run`, `update-config`, `claude-api`, `artifact-*`, `dataviz`).

## 2. Write labels.json

Write it in your scratchpad (or the cwd if there's none). One entry per skill from the script, plus each built-in:

```json
[
  {"name": "mattpocock-skills:tdd", "category": "Engineering", "label": "Test-first development"},
  {"name": "loop", "category": "Productivity", "label": "Repeat a task on a timer",
   "source": "builtin", "description": "Run a prompt on a recurring interval."}
]
```

- **mine**: skills from the user's own repo (`LIST_SKILLS_REPO`, default `~/Projects/skills`) come back with `source: mine` and show as "Made by me". Label them like any other.
- **name**: exactly as the script prints it. Skip `other-agents` entries whose last name part matches an already loaded skill; the build hides those.
- **label**: at most 5 words, written by you from the description. Never copy description text.
- **category**: exactly one of the list below. Pick by what the skill is for, not where it comes from.
- **source + description**: only for built-ins (`"source": "builtin"`), with a one-line description you write.

| category | goes here |
|---|---|
| Engineering | building features, TDD, debugging, architecture, APIs, codebase design |
| Code review & quality | review, cleanup, security review, unslop, PR prep |
| Infra & deploy | Railway, hosting, CI, cloud agents, scheduling infra |
| Design & UI | UI/UX, design systems, critique, accessibility, design-to-code |
| Writing & docs | copy, docs, PR bodies, CLAUDE.md, writing workflows |
| Research | deep research, user research, synthesis |
| Data & charts | dataviz, dashboards, market analysis |
| Office files | docx, pdf, pptx, xlsx, Google Workspace |
| Marketing & SEO | SEO, landing pages, conversion |
| Productivity | loops, reminders, morning brief, browsers, computer use, widgets |
| Claude setup | settings, keybindings, plugins, skills, MCP, approvals, Telegram |
| Other | nothing above fits |

## 3. Build the page

```bash
python3 ~/.claude/skills/list-skills/scripts/build_page.py <labels.json> <scratchpad>/my-skills.html
```

It also writes `skill-files.json` beside the page: every skill's Markdown files, which the page's reader loads. Publish both.

If it exits 1, it names skills you missed or bad categories. Fix `labels.json` and rerun. Don't edit the HTML by hand; change `scripts/template.html` if the design needs to change.

## 4. Publish: create or update

1. **Find the existing artifact.** Read `~/.claude/skills/list-skills/.artifact` (holds its URL or slug). If it's missing, list your own artifacts searching for the exact title `My skills`.
2. **Found it** → republish the new HTML to that same artifact (fetch its current version first if your tool needs a `base_version`). Keep the title and icon.
3. **Not found** (or the saved one was deleted) → publish a new artifact with title `My skills` and icon `list`.
4. **Save** the artifact's URL or slug to `~/.claude/skills/list-skills/.artifact`.

Use whichever artifact tool this session has: the `Artifact` tool (`publish` with `file_path`, `files: {"skill-files.json": <path>}`, plus `url` to update) or the claude-artifacts MCP (`publish_files` with `index.html` and `skill-files.json`, plus `slug` + `base_version` to update).

## 5. Reply

Two lines max: the link, and what changed (e.g. `Updated: 118 skills, 3 new: era-build, era-review, era-unslop`). For "what changed", compare against the skill names in the artifact before you republish, if you read it.
