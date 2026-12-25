---
name: era-pr-ready
description: Full code review of the current branch, ending in a PR-readiness score from 0% (breaking) to 100% (no findings).
disable-model-invocation: true
argument-hint: "Optional base branch (defaults to main)"
---

Decide whether this branch is ready for a PR, and say what blocks it if not. The user reads the verdict first, so put it first.

## 1. Pin the diff

Review only the code written on this branch: its commits plus uncommitted and untracked changes. The base is the branch this one was cut from, taken from the first source that gives one:

1. The user's argument.
2. The open PR's base (`gh pr view --json baseRefName`).
3. The `## Branches` section of `CONVENTIONS.md`: the branch feature branches come from.
4. The user. Ask which branch this one was cut from, and recommend the closest parent: after `git fetch`, whichever of `origin/dev`, `origin/develop`, `origin/main` and `origin/master` exists and has the fewest commits in `git rev-list --count $(git merge-base <candidate> HEAD)..HEAD`. Never pick a base without asking.

When the user had to answer, offer to add their answer to `CONVENTIONS.md` as a `## Branches` section, so the next run does not ask.

The diff is `git diff <base>...HEAD` plus uncommitted and untracked changes.

Done when the base resolves, the commits in `git log <base>..HEAD` are all this branch's own work, and the diff is non-empty. Fail with the reason otherwise.

When `CONVENTIONS.md` or the ADRs are missing, review against the checklist and the patterns of the surrounding code.

## 2. Find the spec

The spec is what the change was asked to do. Look in this order:

1. A path or text the user passed.
2. Issue references in commit messages or the branch name (`#123`, `ABC-45`), fetched with `gh issue view` or the tracker's CLI.
3. An open PR for the branch (`gh pr view`).
4. A spec, plan or ADR under `docs/` matching the branch or feature.
5. The task the user gave earlier in this conversation.

If none is found, ask the user once. If they say there is none, the Spec reviewer skips.

## 3. Unslop

Run `era-unslop` on the diff with the Skill tool. Its edits become part of the change; list them in the report.

## 4. Gates

Run each and record pass or fail:

- **Build**: no new warnings.
- **Format**: `dotnet format --verify-no-changes`, `eslint`, `prettier --check`, whichever apply.
- **Typecheck**: `tsc --noEmit` for frontend changes.
- **Tests**: the suite as CI runs it, with the same filters and services (such as a test database) the README or CI workflow sets. Tests CI leaves out, such as live integration tests, are no gate.
- **Vulnerable packages**: `dotnet list package --vulnerable`, `npm audit --omit=dev`, for changed dependencies.

A failing gate is a **blocker**.

## 5. Review

Spawn four sub-agents in parallel, in the foreground. Give each one the diff command, the paths to `CONVENTIONS.md` and the ADRs, and the path to [CHECKLIST.md](../era-shared/CHECKLIST.md) with the sections it owns:

- **Correctness**: Correctness and Failure modes, and Tests.
- **Design**: Design, and the .NET and React sections.
- **Production**: Security, Performance, Observability, and Data and migrations.
- **Spec**: the spec from step 2 instead of checklist sections.

The brief for the first three: "Apply every item in your sections to every hunk. Report each finding with `file:line`, the checklist item, a severity (blocker, should fix, nit, as defined in CHECKLIST.md) and a one-line fix. Report 'none' for a section with no findings. Under 400 words."

The brief for Spec: "Report (a) requirements the spec asked for that are missing or partial, (b) behaviour in the diff the spec did not ask for, and (c) requirements that look implemented but wrong. Quote the spec line for each. A missing or wrong requirement is a blocker; unrequested behaviour is should fix. Under 400 words."

## 6. Verdict

Score the branch, and give one plain sentence on why:

- **100%**: no findings.
- **90%**: nits only; fine to merge as is.
- **50%**: should-fix items, no blockers.
- **0%**: any blocker, such as a breaking change or a failing gate.

The report fits in about 15 lines; the reviewers' findings stay out of it until the user asks for details. Report in this form:

```md
## PR ready: {score}%. {one plain sentence: what would go wrong in production, or why it is safe}

Base: {base} ({argument | PR base | CONVENTIONS.md | you})
Gates: {all pass | all pass except X, Y}

Blockers
1. **{label}**: {what breaks, in under 25 words}. Fix: {fix}. (`file:line`)

Should fix ({n}): {label}, {label}, ...
Nits ({n}, fine to merge): {label}, ...
Unslop: {the era-unslop report, on one line}
```

Omit empty lines. Offer to fix the blockers, or the should-fix items when there are no blockers.

## 7. PR body

When the score is 90% or more, offer to write the PR body:

```md
## What
{1-3 sentences: the behaviour change, in user terms.}

## Why
{The issue or reason, with its link.}

## How it was tested
{The tests added, and any manual check.}

## Risk
{What could break in production, and how to roll back. "Low: no schema, config or contract change" is a valid answer.}
```
