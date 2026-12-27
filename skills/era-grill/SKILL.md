---
name: era-grill
description: Grill a blurry requirement into a spec in docs/specs/ that era-build and era-architect can read.
disable-model-invocation: true
argument-hint: "The rough idea or requirement"
---

Turn a blurry requirement into a **spec**: what to build, case by case, with checks that say when it is done. Settle **what**, never **how**: pattern and structure belong to `/era-architect`.

## 1. Read the ground

Read `CONVENTIONS.md`, `docs/adr/`, `docs/specs/`, and the code the requirement touches. If a spec for this requirement already exists, resume from its **Open questions**.

Find every fact yourself. Ask the user only for **decisions**.

Done when you can restate the requirement in one line and list the facts you found that shape it.

## 2. Grill in rounds

Map the requirement as a decision tree. The **frontier** is every open decision whose prerequisites are settled. Each round, ask up to **3** frontier questions in this format:

```
❓ **Q1** - **<title>**: <question, worded so "yes" accepts your recommendation>

➡️ <your recommended answer, with a one-line reason>
```

Wait for the answers, then recompute the frontier. Cover behaviour, edge cases, failure cases (a dependency down, bad input, a step failing halfway), what is out of scope, and how the user will know it is done. If a decision is really a pattern or trade-off choice, note it for `/era-architect` and do not grill it.

Done when the frontier is empty: every branch visited and nothing assumed silently.

## 3. Confirm

Show one line per slice: its name and what it does. A **slice** is a piece `/era-build` can build and test alone, and it leaves the app working. Order the slices so the first one is the thinnest end-to-end path.

Done when the user confirms the summary.

## 4. Write the spec

Write a single `docs/specs/<name>.md` when there is one slice and the spec fits in ~150 lines. Otherwise, write a folder:

```
docs/specs/<name>/
  index.md        goal, out of scope, slices in build order
  01-<slice>.md
  02-<slice>.md
```

Each slice file, or the single spec, holds exactly these sections:

- `## Behaviour`: one Given/When/Then per case.
- `## Edge cases`: each case with its expected result.
- `## Done when`: checks you can verify, like "every endpoint has a test".
- `## Open questions`: anything still unsettled. While this section has items, the slice is not ready to build.

Write for an agent reader: each slice file must make sense without reading the others, so repeat the one-line goal at the top of each.

Done when every confirmed slice has a file and every Given/When/Then could become one test.

## 5. Hand off

Recommend exactly one next skill, in one line:

- `/era-architect docs/specs/<name>` if step 2 flagged a pattern or trade-off decision.
- `/era-build docs/specs/<name>/01-<slice>.md` otherwise.
