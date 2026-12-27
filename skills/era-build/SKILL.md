---
name: era-build
description: Build a requirement in the repo with tests, following CONVENTIONS.md and the patterns the code already uses.
disable-model-invocation: true
argument-hint: "What to build, or a spec file in docs/specs/"
---

Build the requirement so it fits the repo as if its original authors wrote it. Fit beats cleverness: copy the shape of the closest existing feature.

## 1. Read the ground

Read `CONVENTIONS.md`, the ADRs in `docs/adr/` that touch this area, and the closest existing feature. Without `CONVENTIONS.md`, the existing code is the convention.

When the argument is a spec file, or a spec in `docs/specs/` covers the requirement, its `## Behaviour`, `## Edge cases` and `## Done when` are the requirement. If its `## Open questions` has items, stop and recommend `/era-grill`.

If the requirement is unclear, ask, one question at a time, each with your recommended answer. If it is too blurry to build, recommend `/era-grill`. Otherwise go straight to building.

Done when you can name the existing file you will copy the shape of for each thing you add, or say none exists.

## 2. Build with tests

Work one behaviour at a time: write a failing test, make it pass, tidy. Follow [testing.md](testing.md).

- **Simplest code** that meets the requirement. No abstraction it does not need.
- **Failure cases**: check [failure-modes.md](../era-shared/failure-modes.md) and test the ones that apply (bad input, missing data, a failing dependency, concurrent writes).
- **Layers**: respect the dependency direction in `CONVENTIONS.md`.

Done when every behaviour in the requirement, and every failure case that applies, has a test.

## 3. Verify and clean

Run `era-unslop` on your changes with the Skill tool. Then run the build, the full test suite and the format check from `## Commands` in `CONVENTIONS.md`.

Done when all three are green with no new warnings. Leave the work uncommitted.

End with 3 lines: what was built, the tests added, and anything the user must decide. Then: "Check it with `/era-review`."
