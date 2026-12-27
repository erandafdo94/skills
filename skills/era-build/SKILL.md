---
name: era-build
description: Build a requirement in the repo with tests, following CONVENTIONS.md and the patterns the code already uses.
disable-model-invocation: true
argument-hint: "What to build, a ticket, a spec in docs/specs/, or a task from a plan"
---

Build the requirement so it fits the repo as if its original authors wrote it. Fit beats cleverness: copy the shape of the closest existing feature.

## 1. Read the ground

Read `CONVENTIONS.md`, the ADRs in `docs/adr/` that touch this area, and the closest existing feature. Without `CONVENTIONS.md`, the existing code is the convention.

Check the branch before changing code. When HEAD is a branch named in `## Branches` in `CONVENTIONS.md` (or `main`, `master`, `dev` or `develop` when that section is missing), propose a branch name and its base, ask, and create it. Why: work built on `dev` lands on `dev`, and `/era-review` then finds nothing to review. A feature branch (`feat/<slug>`) comes from the feature base.

When the argument is a spec file, or a spec in `docs/specs/` covers the requirement, its `## Behaviour`, `## Edge cases` and `## Done when` are the requirement. If its `## Open questions` has items, stop and recommend `/era-grill`.

When the argument is a plan in `docs/specs/` (`<name>/plan.md` or `<name>.plan.md`), or a task from one, the task's line and done criterion are the requirement, and the plan's design is settled. Build the first task not yet marked done, unless the user names another, and mark it done in the plan when step 3 is green. When the working tree still holds uncommitted work from an earlier task, stop and ask the user to review and commit it first. Why: stacking tasks uncommitted mixes them into one review.

When the argument is a ticket link or ID, fetch it with `gh issue view` for GitHub, or with the tracker's connected tool or CLI; if neither works, ask the user to paste it.

If the requirement is unclear, ask, one question at a time, each with your recommended answer. If it is too blurry to build, recommend `/era-grill`.

If the requirement needs a design choice nobody has made (a new pattern, a new component such as a cache or queue, or a trade-off between approaches), stop and recommend `/era-architect`. A choice is made when an ADR, the spec or this conversation settles it, or when the closest existing feature already shows the shape to copy. Why: building WARHO-93 stopped at "one choice decides the design" with no skill to hand it to.

When the requirement spans repos (for example a backend and a mobile app), read each repo's `CONVENTIONS.md`, and build one repo at a time in dependency order: the side that defines the contract (the API) first, its consumers after. Each repo gets its own branch.

When the area has no tests at all, propose the smallest test setup that fits the stack and the repo (one test project or folder, its runner, one real test), ask, and add it before building. Why: test-first needs somewhere to put the first test.

Otherwise go straight to building.

Done when you can name the existing file you will copy the shape of for each thing you add, or say none exists, a test setup exists for the area, and HEAD is a work branch, not a base branch.

## 2. Build with tests

Work one behaviour at a time: write a failing test, make it pass, tidy. Follow [testing.md](testing.md).

- **Refactor or migration**: the behaviour must stay the same, so first pin today's behaviour with tests that pass on the old code, then change the code in small steps that keep them green.
- **Work a test cannot drive** (infrastructure as code, CI pipelines, config, purely visual UI): name the check before the change, then use it in place of the failing test. For example a plan or dry run (`terraform plan`, `az deployment what-if`), a config validator, a pipeline run on the branch, or a screenshot compared with the design.
- **Simplest code** that meets the requirement. No abstraction it does not need.
- **Failure cases**: check [failure-modes.md](../era-shared/failure-modes.md) and test the ones that apply (bad input, missing data, a failing dependency, concurrent writes).
- **Layers**: respect the dependency direction in `CONVENTIONS.md`.

Done when every behaviour in the requirement, and every failure case that applies, has a test or, for work a test cannot drive, a check that passed.

## 3. Verify and clean

Run `era-unslop` on your changes with the Skill tool. Then run the build, the full test suite and the format check from `## Commands` in `CONVENTIONS.md`, or as CI runs them when that section is missing, or else ask the user for them.

Done when all three are green with no new warnings. Leave the work uncommitted.

End with 3 lines: what was built, the tests added, and anything the user must decide. With several repos, name each repo and its branch. Then: "Check it with `/era-review`."
