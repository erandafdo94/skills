---
name: era-help
description: List the era skills and suggest which one fits what you are doing now.
disable-model-invocation: true
argument-hint: "Optional: what you are about to do"
---

Show the user this table. If they described what they are about to do, recommend one skill for it first, in one line with the reason.

| Skill | Use it when |
|---|---|
| `/era-init` | Setting up a new or existing repo for the era skills: writes `CONVENTIONS.md`, changes no code |
| `/era-architect` | A requirement needs a design decision: which pattern, which trade-off |
| `/era-build` | You have one task to implement |
| `/era-debug` | Something is broken or slow |
| `/era-unslop` | AI-written code needs cleaning before review |
| `/era-pr-ready` | Your branch is done and you want a PR-readiness score (0% breaking to 100% clean) |
| `/era-ship` | The PR is approved and you want a safe release plan, or to verify a deploy |
| `/era-codebase-check` | You want a health audit of the whole repo |
| `/era-agent-docs` | You are writing or editing a skill, `CLAUDE.md` or `AGENTS.md` |
| `/era-retro` | At the end of a session, to turn corrections into rules |
| `/era-update` | You want the latest era skills from the repo in `~/.claude/skills` |

Every skill runs on its own. None needs another to have run first.
