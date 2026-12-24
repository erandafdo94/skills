---
name: era-codebase-setup
description: Set up a new or existing .NET / React repo with structure, analyzers, formatting, test projects and a CONVENTIONS.md.
disable-model-invocation: true
argument-hint: "New repo, or path to an existing one"
---

Set the repo up so it starts clean and stays clean. The output every other `era-` skill depends on is `CONVENTIONS.md`: the repo's rules and the reason behind each.

## 1. Detect

Find out what exists: `.sln` / `.slnx` / `.csproj` files, `package.json`, `global.json`, `Directory.Build.props`, `.editorconfig`, lint configs, test projects, CI files, `CLAUDE.md`, `CONVENTIONS.md`. Note the .NET SDK and Node versions installed (`dotnet --list-sdks`, `node -v`) and whether Docker is running (Testcontainers needs it).

Done when you can say, in one line each: backend stack, frontend stack, existing tests, existing tooling. Say "none" for each that is absent.

## 2. Research current versions

Package versions and licences change. Before proposing anything, check the current stable version of every library you will propose against its official docs, NuGet or npm page (use the Microsoft Learn tools for .NET), and its licence against [libraries.md](../era-shared/libraries.md) and its repo. Run this as a background agent when the list is long, and draft step 3 while it reads.

Done when every library in the proposal has a verified version and licence.

## 3. Propose and ask

Read [dotnet.md](dotnet.md) for a backend, [react.md](react.md) for a frontend. Build one proposal covering layout, analyzers and formatting, and the test stack, with your recommended pick for each choice and one alternative.

- **Existing repo**: the conventions the repo already follows win. Propose additions only where nothing exists, and list each change to an existing file separately so the user can veto it.
- **New repo**: also ask the project's name and its architecture. If the user has not decided the architecture, propose the simplest layout that fits and mention that `/era-architect` can go deeper.

Present the proposal as one table. Wait for the user's answer before changing anything.

## 4. Apply

Create or change only what the user approved. Prefer CLI templates (`dotnet new`, `npm create vite@latest`) over hand-written project files, so files match the SDK's current defaults.

Done when every approved item exists and no unapproved file changed (check with `git status`).

## 5. Prove it works

Write one real test per test project, each testing something that exists. For the integration project that means a `WebApplicationFactory` test that hits one endpoint against a Testcontainers database.

Done when every gate is green:

- The build passes with zero warnings.
- The format check passes (`dotnet format --verify-no-changes`, `eslint`, `prettier --check`).
- Every test project runs at least one passing test.

## 6. Write CONVENTIONS.md

Write `CONVENTIONS.md` at the repo root in the format of [CONVENTIONS-FORMAT.md](CONVENTIONS-FORMAT.md). Add this line to `CLAUDE.md` (create the file if needed) so every session loads it:

```md
Follow the rules in CONVENTIONS.md. Respect the decisions in docs/adr/.
```

Done when `CONVENTIONS.md` follows the format, every rule has a reason, and `CLAUDE.md` points to it.

End with the commands the user will run daily (build, test, format).
