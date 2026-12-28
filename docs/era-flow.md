# The era flow

Seventeen Claude Code skills for how I build .NET and React systems. Every skill runs on its own: none needs another to have run first, and none depends on skills from other people. They connect only through files in the repo they work on: `CONVENTIONS.md`, the ADRs in `docs/adr/` and the specs in `docs/specs/`.

![The era flow](era-flow.png)

```mermaid
flowchart TD
  setup["<b>/era-init</b><br/>scaffolds a new repo or reads an existing one<br/>writes CONVENTIONS.md"]
  research[["<b>7 research lenses</b><br/>books · docs · practitioners<br/>companies at scale · papers<br/>reference repos · the case against"]]
  grill["<b>/era-grill</b><br/>grills a blurry requirement<br/>writes docs/specs/"]
  arch["<b>/era-architect</b><br/>finds the real problem, grills constraints<br/>recommends a design, writes an ADR"]
  build["<b>/era-build</b><br/>builds the requirement<br/>with tests, runs era-unslop"]
  ui["<b>UI work, in Doop</b><br/>/era-ui · new design<br/>/era-code-to-ui · copy code 1:1<br/>/era-code-improve-ui · better version"]
  d2c["<b>/era-doop-to-code</b><br/>builds the design<br/>to match the frame"]
  pr["<b>/era-review</b><br/>checks + 2 parallel reviewers<br/>critical · major · minor"]
  ship["<b>/era-ship</b><br/>deploy order, what to watch<br/>rollback, verify after deploy"]

  setup -.->|vague requirement| grill -.-> arch
  setup --> arch --> build --> pr --> ship
  research -.-> arch
  setup -.->|needs a UI| ui -.-> d2c -.-> pr

  subgraph any["Run any time"]
    direction LR
    debug["<b>/era-debug</b><br/>red repro, root cause<br/>regression test"]
    unslop["<b>era-unslop</b><br/>strips AI slop<br/>from a diff"]
    check["<b>/era-codebase-check</b><br/>whole-repo audit<br/>ranked by impact"]
    retro["<b>/era-retro</b><br/>session corrections<br/>become rules"]
    help["<b>/era-help</b><br/>which skill<br/>fits now"]
    docs["<b>/era-agent-docs</b><br/>write or tighten<br/>a skill or CLAUDE.md"]
    update["<b>/era-update</b><br/>sync local skills<br/>from the repo"]
  end

  shared[("<b>Shared through the repo</b><br/>CONVENTIONS.md · docs/adr/ · docs/specs/ · no task state between skills")]

  ship ~~~ any
  any ~~~ shared

  classDef step fill:#ffffff,stroke:#1c1c1a,stroke-width:2px,color:#1c1c1a
  classDef side fill:#ffffff,stroke:#1c1c1a,stroke-width:2px,stroke-dasharray:6 4,color:#1c1c1a
  classDef res fill:#f6e7df,stroke:#b5562f,stroke-width:2px,color:#1c1c1a
  classDef data fill:#e8efe9,stroke:#2f5d50,stroke-width:2px,color:#1c1c1a
  class setup,arch,build,pr,ship step
  class grill,ui,d2c,debug,unslop,check,retro,help,docs,update side
  class research res
  class shared data
  style any fill:#f7f6f2,stroke:#c9c6bc,stroke-width:1px,color:#6b6a64
```

## The skills

| Skill | What it does |
|---|---|
| [`/era-init`](../skills/era-init/SKILL.md) | New repo: scaffolds the stack and architecture you confirm. Every repo: writes `CONVENTIONS.md` |
| [`/era-grill`](../skills/era-grill/SKILL.md) | Grills a blurry requirement in rounds of up to 3 questions, then writes a spec in `docs/specs/`, split into one file per buildable slice when it is big |
| [`/era-architect`](../skills/era-architect/SKILL.md) | Finds the real problem under the request, grills the hard constraints first, generates candidates from every family of solution (off-catalog included), runs 7 research lenses, recommends in plain words, teaches the pick, lists tasks, offers an ADR |
| [`/era-build`](../skills/era-build/SKILL.md) | Copies the shape of the closest existing feature, builds the requirement with tests, runs unslop |
| [`/era-ui`](../skills/era-ui/SKILL.md) | Cuts the main task's steps, offers 3 directions, then designs the screens in Doop with phone, dark, state and motion frames |
| [`/era-code-to-ui`](../skills/era-code-to-ui/SKILL.md) | Copies the running app into Doop with its tokens and components, checked by pixel diff |
| [`/era-code-improve-ui`](../skills/era-code-improve-ui/SKILL.md) | Audits an existing screen, agrees the scope, and designs the better version, keeping the original to compare |
| [`era-doop-to-code`](../skills/era-doop-to-code/SKILL.md) | Builds a Doop design with real data, agreeing API gaps first, and pixel-compares every frame with the running app |
| [`era-unslop`](../skills/era-unslop/SKILL.md) | Strips narrating comments, dead code, needless null checks and one-use interfaces from the diff |
| [`/era-review`](../skills/era-review/SKILL.md) | Build, test and format checks, then 2 parallel reviewers (bugs, rules); not ready while the branch's own code has a critical or major issue |
| [`/era-ship`](../skills/era-ship/SKILL.md) | Release plan: deploy order, signals to watch, rollback; `verify` checks the signals after deploy |
| [`/era-debug`](../skills/era-debug/SKILL.md) | Red reproduction, ranked hypotheses, root cause, regression test |
| [`/era-codebase-check`](../skills/era-codebase-check/SKILL.md) | Whole-repo audit for drift, ranked by impact and fix cost |
| [`/era-retro`](../skills/era-retro/SKILL.md) | Turns the session's corrections into rules in `CONVENTIONS.md`, ADRs, `CLAUDE.md` or the skills |
| [`era-agent-docs`](../skills/era-agent-docs/SKILL.md) | Shapes a skill or `CLAUDE.md` into steps and reference, sharpens pointers and done checks, prunes no-ops and duplicates |
| [`/era-help`](../skills/era-help/SKILL.md) | Lists the skills and suggests one for what you are doing |
| [`/era-update`](../skills/era-update/SKILL.md) | Updates `~/.claude/skills` to the repo's latest `main`, asking before it replaces a local edit |

[`era-shared`](../skills/era-shared/README.md) is not a skill. It holds the review checklist, the failure-mode categories and the licence list that several skills read.

## Install

```sh
git clone https://github.com/erandafdo94/skills
cp -R skills/skills/era-* ~/.claude/skills/
```

Copy `era-shared` along with the skills; several of them link to it.

## Sources

The architect's research draws on the books and sources in [SOURCES.md](../skills/era-architect/SOURCES.md), including *Designing Data-Intensive Applications*, *Fundamentals of Software Architecture*, *Software Architecture: The Hard Parts*, *Patterns of Enterprise Application Architecture*, *Domain-Driven Design*, *Enterprise Integration Patterns*, *Microservices Patterns*, *Release It!*, *Refactoring* and *Unit Testing Principles, Practices, and Patterns*.

## Credits

Inspired by [Matt Pocock's skills](https://github.com/mattpocock/skills), whose `writing-for-agents` skill shaped how these are written, and by [pstack](https://github.com/cursor/plugins/tree/main/pstack/skills).

The PNG is rendered from [era-flow.mmd](era-flow.mmd).
