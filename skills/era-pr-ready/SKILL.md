---
name: era-pr-ready
description: Review the code written on this branch for critical, major and minor issues, and say whether it is ready for a PR.
disable-model-invocation: true
argument-hint: "Optional base branch"
---

Review only the code this branch wrote. The branch is **not ready** while that code has any critical or major issue.

## Severity

- **Critical**: breaks production. A crash, wrong result, data loss, security hole, breaking API or schema change, or a failing build or test.
- **Major**: a real bug in some cases, a breach of a `CONVENTIONS.md` rule or ADR, a risky path with no test, or a performance problem at expected load.
- **Minor**: naming, style, small cleanups. Fine to merge.

## 1. Pin the diff

The base is the first that gives one: the user's argument, the open PR's base (`gh pr view --json baseRefName`), `## Branches` in `CONVENTIONS.md`, or else ask the user. The diff is `git diff <base>...HEAD` plus uncommitted and untracked files.

Done when the diff is non-empty. Fail with the reason otherwise.

## 2. Run the checks

Run the build, the tests and the format check from `## Commands` in `CONVENTIONS.md`, or as CI runs them. Each failure is a critical issue.

## 3. Review

Spawn two sub-agents in parallel, in the foreground. Give each the diff command, the path to `CONVENTIONS.md` and the ADRs, the severity list above, and the task the code was built for if you know it.

- **Bugs**: "Find every bug the diff adds: wrong logic, unhandled failure cases, security holes, data and migration risks, performance problems, missing tests on risky paths, and anything the task asked for that is missing."
- **Rules**: "Find every place the diff breaks `CONVENTIONS.md`, an ADR, the dependency direction, or clean code (dead code, duplication, unneeded abstraction, unclear names)."

Both briefs end with: "Report each finding with `file:line`, its severity, what goes wrong in one line, and the fix in one line. Only lines this diff added or changed count; list problems in untouched code separately under 'Existing'. Skip what lint already enforces. Under 400 words."

## 4. Report

Merge the findings, drop duplicates, and check each critical and major one yourself against the code before you report it.

```md
## ❌ Not ready: {n} critical, {n} major
{One plain sentence: what would go wrong in production.}

**Critical**
1. **{label}**: {what breaks}. Fix: {fix}. (`file:line`)

**Major**
1. **{label}**: {what goes wrong}. Fix: {fix}. (`file:line`)

**Minor** ({n}, fine to merge): {label}, {label}
**Existing** (not from this branch): {label}, {label}
```

When there are no critical or major issues, the heading is `## ✅ Ready` with one sentence on why it is safe. Omit empty sections.

Offer to fix the critical and major issues. When ready, offer to write the PR body: what changed, why, how it was tested, and the risk.
