---
name: era-init
description: Set up a new or existing repo for the era skills by writing CONVENTIONS.md and a pointer in CLAUDE.md. Changes no code.
disable-model-invocation: true
argument-hint: "Optional path to the repo"
---

Write the files the other `era-` skills read: `CONVENTIONS.md` (the repo's unwritten rules, each with its reason) and one line in `CLAUDE.md` that points to it. Change nothing else: no code, projects, packages or config.

## 1. Explore

Read what exists, without changing it:

- `git remote -v` and the remote branches (`git branch -r`).
- `CLAUDE.md` or `AGENTS.md`, `CONVENTIONS.md` and `docs/adr/`.
- Stack files: `.sln` / `.slnx` / `.csproj`, `package.json`, `global.json`, `Directory.Build.props`, `.editorconfig`, lint configs.
- CI files, for the build, test and format commands as CI runs them.
- The code itself, for the patterns it follows: layering, error handling, validation, test layout.

Done when you can say, in one line each: the stack, the branch model, the commands, and whether `CONVENTIONS.md` exists.

## 2. Ask, one section at a time

Take each section of [CONVENTIONS-FORMAT.md](CONVENTIONS-FORMAT.md) in order. Lead with your recommended answer, from what step 1 found, so the user can accept it in a word. Ask the next section only after the user answers.

- **Branches**: which branch feature branches come from, and which one is production. Always ask; git history alone cannot tell.
- **Existing `CONVENTIONS.md`**: keep every rule it has. Ask only about sections that are missing.
- **Rules**: propose only rules the code already follows. Each one gets a reason; drop a rule the user cannot give a reason for.

Done when every section of the format has an answer the user confirmed.

## 3. Draft, then write

Show the full draft of `CONVENTIONS.md` and the `CLAUDE.md` line, and let the user edit them. Then write:

- `CONVENTIONS.md` at the repo root, in the format of [CONVENTIONS-FORMAT.md](CONVENTIONS-FORMAT.md). Update an existing one in place.
- This line in `CLAUDE.md`, or in `AGENTS.md` when only that exists. If neither exists, ask which to create.

```md
Follow the rules in CONVENTIONS.md. Respect the decisions in docs/adr/.
```

Done when `git status` shows only `CONVENTIONS.md` and `CLAUDE.md` (or `AGENTS.md`) changed, and every rule has a reason.

End by naming the era skills that now read these files, and saying the user can edit `CONVENTIONS.md` directly later.
