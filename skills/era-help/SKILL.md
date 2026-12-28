---
name: era-help
description: List the era skills and suggest which one fits what you are doing now.
disable-model-invocation: true
argument-hint: "Optional: what you are about to do"
---

Show the user this table. If they described what they are about to do, recommend one skill for it first, in one line with the reason.

| Skill | Use it when |
|---|---|
| `/era-init` | Starting a new repo (scaffolds the architecture you pick) or setting up an existing one: writes `CONVENTIONS.md` |
| `/era-grill` | A requirement is blurry: grills it into a spec in `docs/specs/` |
| `/era-architect` | A requirement or problem needs a design: which approach, which trade-off |
| `/era-ui` | You need a new UI designed in Doop, before any code |
| `/era-code-to-ui` | A screen exists in code and you want it in Doop, 1:1 |
| `/era-code-improve-ui` | A screen exists in code and you want a better design for it in Doop |
| `/era-doop-to-code` | The Doop design is ready and you want it built |
| `/era-build` | You have a requirement to build, with tests |
| `/era-debug` | Something is broken or slow |
| `/era-unslop` | AI-written code needs cleaning before review |
| `/era-review` | Your branch is done: critical, major and minor issues, and whether it is PR-ready |
| `/era-ship` | The PR is approved and you want a safe release plan, or to verify a deploy |
| `/era-codebase-check` | You want a health audit of the whole repo |
| `/era-agent-docs` | You are writing or editing a skill, `CLAUDE.md` or `AGENTS.md` |
| `/era-retro` | At the end of a session, to turn corrections into rules |
| `/era-update` | You want the latest era skills from the repo in `~/.claude/skills` |

Work that is not a feature or a bug:

- **Large refactor, migration or upgrade**: `/era-architect` to plan it, then `/era-build` one task at a time.
- **Hotfix**: `/era-debug` (it cuts the `hotfix/` branch), then `/era-review` and `/era-ship`.
- **Spans several repos**: `/era-architect` plans every repo; `/era-build` builds them one at a time, contract side first.

Every skill runs on its own. None needs another to have run first.
