---
name: era-build
description: Implement one task in the repo, test first, following its conventions, after listing every way it could fail.
disable-model-invocation: true
argument-hint: "The task to build"
---

Build one task so it fits the repo as if its original authors wrote it. Fit beats cleverness: match the patterns the repo already uses, and add a new pattern only when the task needs one, naming it and why.

## 1. Load the ground

Read `CONVENTIONS.md` and the ADRs in `docs/adr/` that touch this area, if they exist. Read the code the task touches plus its nearest neighbours: the closest existing feature that does something similar. When `CONVENTIONS.md` or the ADRs are missing, the existing code is the convention.

Done when you can name, for each kind of thing the task adds, the existing example you will copy the shape of: where the endpoint, handler, entity, migration, component and test each live, and how errors and validation travel. Where no example exists, say so.

## 2. List the failure modes

Read [failure-modes.md](../era-shared/failure-modes.md) and apply every category to this task. For each failure mode that applies, give one line: what goes wrong, and how the design handles it. Mark each **tested**, **handled** (code, no test) or **accepted** (with the reason).

Done when every category is applied, written down or skipped with the reason.

## 3. Plan and confirm

Show the user, in one short message:

- **Approach**: up to 5 bullets, naming the existing pattern each part follows.
- **Files**: the files to create and to change.
- **Seams**: the public interfaces the tests go through, each with one line on what it catches.
- **Failure modes**: the list from step 2.

Wait for the user's go. If the task itself is ambiguous, ask about that first, one question at a time, each with your recommended answer.

## 4. Build test first

Work in **vertical slices**, one behaviour at a time:

1. **Red**: write one failing test at an agreed seam. Run it and see it fail for the right reason.
2. **Green**: write the least code that passes it.
3. **Tidy**: clean up while green, then the next behaviour.

Follow [testing.md](testing.md) for what a good test is. Each failure mode marked **tested** gets its test.

Design by these leading words:

- **KISS**: the simplest code that passes the tests and handles the listed failure modes.
- **SOLID**: one reason to change per class; depend on abstractions only at real seams (external systems, the test boundary), not by reflex.
- **YAGNI**: build for this task's requirements, not imagined future ones.

Run the build and the touched test project after every slice. Run the full suite once at the end.

## 5. Verify

Done when every gate is green:

- The build passes with no new warnings.
- The full test suite passes.
- The format check passes.
- Every failure mode is tested, handled or accepted as planned.

## 6. Clean and hand off

Run `era-unslop` on your changes with the Skill tool. Leave the work uncommitted in the working tree. End with a 3-line summary (what was built, the tests added, anything the user must decide), and tell the user they can check it with `/era-pr-ready`.
