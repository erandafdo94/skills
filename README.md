# Era skills for Claude Code

AI agents write code fast, but they guess at vague requirements and drift from how your repo does things. These skills make Claude Code **ask first, follow your conventions, and review its own work**.

I'm a backend engineer and built them for my own .NET and React work, so the examples and defaults lean that way.

## The flow

```mermaid
flowchart LR
  init["/era-init"] --> grill["/era-grill"] --> arch["/era-architect"] --> build["/era-build"] --> review["/era-review"] --> ship["/era-ship"]
```

Every skill also runs on its own, so you can skip steps. They share context through files in your repo: `CONVENTIONS.md`, `docs/adr/` and `docs/specs/`. See the [full flow](docs/era-flow.md), including the UI path.

## Install

```sh
git clone https://github.com/erandafdo94/skills era-skills
mkdir -p ~/.claude/skills
cp -R era-skills/skills/* ~/.claude/skills/
```

This overwrites skills with the same names. To install only some, copy their folders plus `era-shared`, which several of them read.

## Try it

In Claude Code, open a repo and run:

```
/era-init
/era-grill let customers cancel an order
```

`era-grill` asks up to 3 questions a round, each with a recommended answer. For example:

> ❓ **Q1** - **Cut-off**: Should cancelling be blocked once the order has shipped?
>
> ➡️ Yes. After that it is a return, which is a different process.

When nothing is left to guess, it writes a spec with Given/When/Then cases that `/era-build` can turn into code and tests. Not sure where to start? Run `/era-help`.

## Skills

### Build a feature

| Skill | What it does |
|---|---|
| [era-init](skills/era-init/SKILL.md) | Scaffold a new repo, or set up an existing one, and write `CONVENTIONS.md` |
| [era-grill](skills/era-grill/SKILL.md) | Turn a blurry requirement into a spec |
| [era-architect](skills/era-architect/SKILL.md) | Find the design that solves a problem, teach it, and list the tasks |
| [era-build](skills/era-build/SKILL.md) | Build a requirement with tests, following the repo's conventions |
| [era-review](skills/era-review/SKILL.md) | Review the branch; not ready while a critical or major issue remains |
| [era-ship](skills/era-ship/SKILL.md) | Plan a safe release and verify it after deploy |

### Fix and clean up

| Skill | What it does |
|---|---|
| [era-debug](skills/era-debug/SKILL.md) | Find and fix a bug's root cause, with a regression test |
| [era-unslop](skills/era-unslop/SKILL.md) | Strip AI slop from a code diff |
| [era-codebase-check](skills/era-codebase-check/SKILL.md) | Audit the whole repo, ranked by impact |

### Design UI

These two need Doop, a shared design canvas, connected to Claude Code over MCP.

| Skill | What it does |
|---|---|
| [era-ui](skills/era-ui/SKILL.md) | Design a new UI, improve one, or copy a screen from code |
| [era-doop-to-code](skills/era-doop-to-code/SKILL.md) | Turn a Doop design into working code that matches it |

### Look after your skills

| Skill | What it does |
|---|---|
| [era-help](skills/era-help/SKILL.md) | List the era skills and suggest one |
| [era-retro](skills/era-retro/SKILL.md) | Turn a session's corrections into lasting rules |
| [era-agent-docs](skills/era-agent-docs/SKILL.md) | Write or tighten a skill, `CLAUDE.md` or `AGENTS.md` |
| [era-update](skills/era-update/SKILL.md) | Update your local skills to the latest from this repo |
| [list-skills](skills/list-skills/SKILL.md) | Build a searchable page of every skill you have |

### Learn and ask

| Skill | What it does |
|---|---|
| [teach-adhd](skills/teach-adhd/SKILL.md) | Teach a topic over many sessions with short, ADHD-friendly lessons |
| [bro](skills/bro/SKILL.md) | Answer a question in the shortest possible way, in Simplified Technical English (ASD-STE100) |

## Bookmarks

- [mattpocock/skills](https://github.com/mattpocock/skills): Matt Pocock's skills. `teach-adhd` is adapted from his `teach`, and `era-agent-docs` is my own take on his `writing-for-agents`.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack/skills): another inspiration for the era skills.

## License

[MIT](LICENSE)
