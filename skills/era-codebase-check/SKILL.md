---
name: era-codebase-check
description: Clean-code audit of the whole repo (or one path), ranked by impact, against CONVENTIONS.md and the review checklist.
disable-model-invocation: true
argument-hint: "Optional path to audit (defaults to the whole repo)"
---

Audit the codebase for **drift**: places where the code has moved away from `CONVENTIONS.md`, the ADRs, or the review checklist. Report it ranked by impact. This skill reports; it changes nothing until the user picks items to fix.

## 1. Map

List the projects and packages, their size in lines, and the test projects. Scope is the user's path, or the whole repo.

If `CONVENTIONS.md` is missing, audit against the checklist and the dominant patterns of the code, and mention that `/era-init` can write one.

## 2. Mechanical checks

Run each and record the result:

- Build warnings: count them by analyzer rule ID.
- Format check.
- The full test suite, with coverage if it is configured.
- Architecture tests, if they exist.
- Packages: the vulnerability and outdated-package audit for each stack in the repo, such as `dotnet list package --vulnerable --include-transitive` and `--outdated`, `npm audit` and `npm outdated`, `pip-audit`, `go list -m -u all`.
- Licences: flag every package listed in [libraries.md](../era-shared/libraries.md).

## 3. Audit

Spawn one sub-agent per area in parallel, in the foreground (each backend project or module, and the frontend). Give each the area's path, the paths to `CONVENTIONS.md` and the ADRs, and the path to [CHECKLIST.md](../era-shared/CHECKLIST.md).

The brief for each: "Apply every checklist section, plus the structure checks below, to this area. Report each finding with `file:line` or the folder, the item, a severity (as defined in CHECKLIST.md), and the fix cost: S (under 1 hour), M (under 1 day), L (more). Group repeated instances of one finding into a single entry with a count and three examples. Under 500 words."

Structure checks:

- **Dependency direction**: references between projects, modules and folders match `CONVENTIONS.md`.
- **Size**: files over 400 lines, methods over 50 lines, and classes with more than 7 constructor dependencies.
- **Duplication**: the same logic in several places.
- **Dead code**: unused public types and endpoints, and unreferenced files.
- **Test gaps**: critical paths (money, auth, data writes) with no tests.
- **Consistency**: the same concern done in different ways (error handling, validation, data access).

## 4. Report

Show the user, in chat:

```md
## Health: {one line}

**Mechanical**: build warnings {n} · format {✓/✗} · tests {pass/total} · vulnerable packages {n}

### Top 10 by impact
1. **{label}** ({severity}, {fix cost}): {where}. {problem}. Fix: {fix}.

### By area
{The remaining findings grouped per area, one line each.}
```

Rank by severity first, then by how much code the finding touches, then by lowest fix cost. Offer to write the full report to a file, and to fix the items the user picks here, one at a time: plan it, confirm it, fix it test first, and run the build and tests after each. Before the first fix, when HEAD is a branch named in `## Branches` in `CONVENTIONS.md` (or `main`, `master`, `dev` or `develop` when that section is missing), propose a `refactor/<slug>` branch from the feature base, ask, and create it.
