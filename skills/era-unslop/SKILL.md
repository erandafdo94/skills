---
name: era-unslop
description: "Strip AI slop from a code diff: narrating comments, dead code, needless defensive checks, speculative abstractions, log spam. Use when the user asks to unslop, de-slop or clean up AI-written code."
---

Remove **slop** from the changed code. Slop is code or comments an experienced engineer on this repo would delete in review: it adds lines without adding behaviour or meaning.

## Scope

The diff only: `git diff` plus untracked files, or `git diff <base>...HEAD` if a base is given. Every line outside the diff stays untouched, even when it is sloppy; list it at the end as "outside scope" instead.

`CONVENTIONS.md` overrides every rule below, if it exists. If the repo asks for something a rule would remove (for example, XML docs on every public member), keep it.

## Rules

Apply every rule to every hunk.

### Comments
1. **Keep why, cut what.** A comment explains intent, a constraint or a non-obvious reason. Delete comments that restate the code (`// Get the user`, `// Constructor`, `// Return result`).
2. **History lives in git.** Delete change narration: `// Updated to use X`, `// Fixed`, `// New:`, `// Step 1:`, `// Changed from...`.
3. **Cut chat leftovers.** Delete `// In a real app...`, `// You may want to...`, `// This ensures that...`, and TODOs the change added without a ticket reference.
4. **Docs earn their place.** Keep XML docs and JSDoc on public library APIs. Delete those that only echo the member name (`/// <summary>Gets the name.</summary>`).
5. **Plain text.** No emojis or decorative separator lines in comments, logs or exception messages.
6. **Comments you keep** are one plain sentence in the present tense, with the filler cut ("Retries twice because the vendor drops the first call after idle." not "This is important because it ensures that...").

### Code
7. **Dead code goes.** Unused usings and imports, variables, parameters, private members, and commented-out code.
8. **Trust the type system.** Delete null checks the compiler already guarantees (nullable reference types, TypeScript strict). Keep validation at trust boundaries: API input, external data, deserialisation.
9. **Catch to handle.** Delete `try/catch` blocks that only log and rethrow, swallow, or wrap without adding context. Keep those that recover, translate at a boundary, or add context the caller needs.
10. **One implementation, no interface.** Inline interfaces, factories, strategies and generic parameters that have one use and no seam need. Keep interfaces at external-system and test seams, per `CONVENTIONS.md`.
11. **Reuse what exists.** Replace helpers the change re-implemented with the repo's existing ones.
12. **Direct code.** Remove an `else` after `return`, `== true`, redundant casts, and wrapper methods that only delegate.
13. **Logs for operators.** Delete entry/exit logging and "Successfully did X" at Information level. Keep logs that help someone debug production, as structured templates.

### Tests
14. **Tests assert behaviour.** Delete tests that only check a mock was called when the behaviour is observable another way, and tests that restate the implementation.
15. **Real names.** Rename `Test1` and `ShouldWork` to the behaviour under test.

### Frontend
16. Remove `console.log`, unused state and props, `any` that a real type can replace, and `eslint-disable` without a reason.
17. Replace a `useEffect` that sets state derived from other state with a value computed during render.

## Verify

The changes must keep behaviour identical. Run the build and the tests for every project you touched.

Done when every rule has been applied to every hunk and the build and tests are green.

## Report

One line per rule that fired, with its count (`1. Restating comments: 7`), then the "outside scope" list, if any.
