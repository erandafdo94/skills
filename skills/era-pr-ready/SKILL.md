---
name: era-pr-ready
description: Full code review of the current branch, ending in a READY or NOT READY verdict for opening a PR.
disable-model-invocation: true
argument-hint: "Optional base branch (defaults to main)"
---

Decide whether this branch is ready for a PR, and say what blocks it if not. The user reads the verdict first, so put it first.

## 1. Pin the diff

The base is the user's argument, or the repo's default branch (`git symbolic-ref refs/remotes/origin/HEAD`, else `main`). The diff is `git diff <base>...HEAD` plus uncommitted and untracked changes.

Fail here, with the reason, if the base does not resolve or the diff is empty.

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
- **Tests**: the full suite.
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

**READY** when there are zero blockers. **NOT READY** otherwise. Report in this order:

```md
## {READY | NOT READY}

**Gates**: build ✓ · format ✓ · types ✓ · tests ✓ · packages ✓ · spec ✓

### Blockers
1. **{short label}**: `file:line`. {problem}. Fix: {fix}.

### Should fix
...

### Nits
...

### Unslop changes
{the era-unslop report}
```

Omit empty sections. Offer to fix the blockers.

## 7. PR body

When the verdict is READY, offer to write the PR body:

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
