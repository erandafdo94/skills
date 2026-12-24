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

## 2. Unslop

Call the Skill tool with `era-unslop` on the diff. Its edits become part of the change; list them in the report.

## 3. Gates

Run each and record pass or fail:

- **Build**: no new warnings.
- **Format**: `dotnet format --verify-no-changes`, `eslint`, `prettier --check`, whichever apply.
- **Typecheck**: `tsc --noEmit` for frontend changes.
- **Tests**: the full suite.
- **Vulnerable packages**: `dotnet list package --vulnerable`, `npm audit --omit=dev`, for changed dependencies.

A failing gate is a **blocker**.

## 4. Review

Spawn three sub-agents in parallel, in the foreground. Give each one the diff command, the paths to `CONVENTIONS.md` and the ADRs, and the path to [CHECKLIST.md](CHECKLIST.md) with the sections it owns:

- **Correctness**: Correctness and Failure modes, and Tests.
- **Design**: Design, and the .NET and React sections.
- **Production**: Security, Performance, Observability, and Data and migrations.

The brief for each: "Apply every item in your sections to every hunk. Report each finding with `file:line`, the checklist item, a severity (blocker, should fix, nit, as defined in CHECKLIST.md) and a one-line fix. Report 'none' for a section with no findings. Under 400 words."

## 5. Verdict

**READY** when there are zero blockers. **NOT READY** otherwise. Report in this order:

```md
## {READY | NOT READY}

**Gates**: build ✓ · format ✓ · types ✓ · tests ✓ · packages ✓

### Blockers
1. **{short label}**: `file:line`. {problem}. Fix: {fix}.

### Should fix
...

### Nits
...

### Unslop changes
{the era-unslop report}
```

Omit empty sections. Offer to fix the blockers. When the verdict is READY, offer the `pr` skill to write the PR body.
