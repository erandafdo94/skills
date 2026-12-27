---
name: era-init
description: Set up a repo for the era skills. A new repo gets a scaffold in the stack and architecture the user confirms; every repo gets CONVENTIONS.md and a pointer in CLAUDE.md.
disable-model-invocation: true
argument-hint: "New repo: the stack, or what you are building. Existing repo: nothing"
---

Give the repo a `CONVENTIONS.md` the other `era-` skills follow. A new repo also gets a working scaffold in the architecture the user confirms.

## 1. New or existing?

The repo is **existing** when it has source code; otherwise it is **new**.

For a new repo, the stack comes from the argument. If the argument names no stack, ask what the user is building, then recommend a stack that fits that requirement, with one line on why, and wait for the user to confirm or change it. Base the recommendation on the requirement, not on languages guessed from other folders or repos. Why: a guessed preference reads as a reason the user never gave.

Then ask for the architecture. Recommend the simplest one that fits the requirement, with one line on why: a **simple** layout for CRUD and small apps, **clean architecture** when the domain has real business rules. If the user is unsure, mention that `/era-architect` can go deeper. Wait for the user to confirm or change it.

Done when you know new or existing, and the user has confirmed the stack and the architecture.

## 2. New repo: scaffold

Use the layout for the confirmed stack and architecture in [layouts.md](layouts.md), or adapt the closest one. Create the smallest app that builds, with one passing test per layer or feature, plus lint and format config. Run `git init` if there is no `.git`.

Done when build, test, lint and format each run green.

## 3. Write CONVENTIONS.md

Follow [CONVENTIONS-FORMAT.md](CONVENTIONS-FORMAT.md).

- **New repo**: the rules come from the scaffold you just built.
- **Existing repo**: read the code, config and CI, and propose only rules the code already follows. Keep every rule an existing `CONVENTIONS.md` has.
- **Branches**: always ask which branch feature branches come from and which branch hotfixes come from, with your best guess as the recommended answer for each.

Show the draft and let the user edit it, then write it. Add this line to `CLAUDE.md`, or to `AGENTS.md` when only that exists, creating `CLAUDE.md` if neither does:

```md
Follow the rules in CONVENTIONS.md. Respect the decisions in docs/adr/.
```

Done when every rule has a reason and every command in `## Commands` has run once: green, or, in an existing repo, failing in a way the user confirms was already there.

End with: "Next: `/era-grill` if the requirement is vague, otherwise `/era-architect`, then `/era-build` and `/era-review`."
