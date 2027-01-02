---
name: era-review
description: Review the code written on this branch for critical, major and minor issues, and open the PR when it is ready.
disable-model-invocation: true
argument-hint: "Optional base branch"
---

Review only the code this branch wrote. The branch is **not ready** while that code has any critical or major issue.

Severities are **critical**, **major** and **minor**, as defined in [CHECKLIST.md](../era-shared/CHECKLIST.md#severity).

## 1. Pin the diff

The base is the first that gives one: the user's argument, the open PR's base (`gh pr view --json baseRefName`), the base `## Branches` in `CONVENTIONS.md` gives for this branch's kind (a hotfix when its name starts with `hotfix/` or it was cut from the production branch, otherwise a feature), or else ask the user. The diff is `git diff <base>...HEAD` plus uncommitted and untracked files.

If this conversation didn't write or discuss the branch's code, or more than one repo has an open branch, name the repo, branch and PR and ask before reviewing. Why: the skill once reviewed another chat's PR by mistake.

Done when the diff is non-empty. Fail with the reason otherwise.

## 2. Load the history

The history file is `$(git rev-parse --git-common-dir)/era-reviews/<branch>.md`, outside the working tree so it is never committed. `<branch>` is the open PR's head branch: the PR whose head commit is HEAD or whose head branch is this branch's upstream (`gh pr list --state open --json number,headRefName,headRefOid`). With no PR, it is the current branch. Why: a worktree's local branch can differ from the branch it pushes to, and the history would then be missed.

The file holds the PR number, the last reviewed commit and every earlier finding with its status: `open`, `fixed` or `accepted` (a known limit the user chose to keep).

First delete every history file in that folder whose branch is finished: its PR is merged or closed (`gh pr view <branch> --json number,state`), its PR number differs from the one saved, or the branch is gone both locally and on `origin`. Why: a reused branch name would otherwise inherit an old PR's findings.

When the history exists and its last reviewed commit is an ancestor of HEAD (`git merge-base --is-ancestor`), the **new code** is `git diff <last reviewed commit>..HEAD`; everything else in the diff was reviewed before. When it is not an ancestor, as after a rebase or force-push, review the whole diff and keep only the earlier findings' statuses.

Done when finished branches have no history file, and you know the last reviewed commit and each earlier finding's status, or that there is no history.

## 3. Find the spec

The spec is what the branch was asked to do. Take it from the first that gives one: this conversation, a file in `docs/specs/` that matches the branch or the change, an issue or ticket referenced in the branch name, commits or conversation, or the open PR's body. Fetch a ticket with `gh issue view` for GitHub, or with the tracker's connected tool or CLI; if neither works, ask the user to paste it.

Done when you have the spec, or have noted that none exists.

## 4. Run the checks

Run the build, the tests and the format check from `## Commands` in `CONVENTIONS.md`, or as CI runs them, or else ask the user for them. Each failure is a critical issue.

Done when every check has run and each failure is listed as critical.

## 5. Review

Spawn two sub-agents in parallel, in the foreground. Give each the diff command, the path to `CONVENTIONS.md` and the ADRs, the path to [CHECKLIST.md](../era-shared/CHECKLIST.md) with the sections it owns, the spec from step 3, and, when there is history, the new-code diff command and the earlier findings with their statuses.

- **Bugs** owns the checklist's Correctness and failure modes, Tests, Security, Performance, Observability, and Data and migrations: "Apply every item in your sections to every hunk. Also report anything the spec asked for that is missing or wrong."
- **Rules** owns Design and the stack sections (.NET, React, Other stacks): "Find every place the diff breaks `CONVENTIONS.md`, an ADR, the dependency direction, or an item in your sections."

With history, both briefs add: "Review the new code in full. In code reviewed before, report only critical issues and regressions the new code caused. Do not report an accepted finding unless the code at its lines changed. Do not re-grade an earlier finding."

Both briefs end with: "Report each finding with `file:line`, its severity, the scenario for critical and major ones, what goes wrong in one line, and the fix in one line. Only lines this diff added or changed count; list problems in untouched code separately under 'Existing'. Skip what lint already enforces. Under 400 words."

## 6. Report

Merge the findings and drop duplicates. Check each critical and major one yourself against the code and its scenario before you report it. An earlier finding keeps its earlier severity.

```md
## ❌ Not ready: {n} critical, {n} major
{One plain sentence: what would go wrong in production.}

**Critical**
1. **{label}** ({new | missed}): {what breaks}. Fix: {fix}. (`file:line`)

**Major**
1. **{label}** ({new | missed}): {what goes wrong}. Fix: {fix}. (`file:line`)

**Minor** ({n}, fine to merge): {label}, {label}
**Existing** (not from this branch): {label}, {label}
**Accepted** ({n}, known limits): {label}, {label}
```

`new` means the finding is in the new code; `missed` means it is in code reviewed before. When there are no critical or major issues, the heading is `## ✅ Ready` with one sentence on why it is safe. Omit empty sections.

## 7. Save the history

Write the history file: the PR number, HEAD as the last reviewed commit, earlier findings the new code fixed as `fixed`, and every finding still open.

Offer to fix the critical and major issues, or to accept any of them as known limits; record the user's choice in the history file.

Done when the history file matches the report.

## 8. Open the PR

When the verdict is ready, commit this branch's work, push it and open the PR without asking. Leave unrelated changes uncommitted. Why: the user had to ask for the PR after every ready review. With an open PR, push to it instead.

The body says what changed, why, how it was tested, the risk, the open minors and the accepted limits. Do not fix minors first. Why: the PR should hold the code that was reviewed.

Save the PR number and new commit in the history file, then give the user the link, and say so if the repo merges or deploys PRs by itself.

Done when, for a ready branch, the PR is open and the history file names it.
