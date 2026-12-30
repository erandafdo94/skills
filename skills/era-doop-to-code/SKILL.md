---
name: era-doop-to-code
description: Build a Doop design in the codebase so the running app matches the frame one-to-one, with real data behind it. Use when the user wants a Doop link, page, frame or component built or ported, refers to "the design", "the mockup" or "the canvas" as something to code, or says the app doesn't match it.
---

Make the running app look exactly like the Doop frame, and give it real data and actions through the project's own frontend and backend. The user will hold the result up next to the frame, so close is a failure.

This is **hands-off**: read everything, ask the user one round of questions in step 6, then work without them until the report. Steps 1-5 change no project files. Whatever comes up after step 6, decide it yourself and add it to the **decision log**: the choice, the reason, and what changes if the user disagrees.

The frame decides **how it looks**. The project's rules decide **how the code is organised**. Doop is read-only here: when the design itself looks wrong, build it as drawn and raise it in the report.

## 1. Read the ground

In every repo involved, read `CLAUDE.md` or `AGENTS.md`, `CONVENTIONS.md`, the ADRs in `docs/adr/` and the specs and plans in `docs/specs/` that touch this area, and the closest existing screen. A spec settles behaviour, and a plan or ADR settles design.

Check what an unattended run needs: the app starts, a test sign-in works, the tests run, and Playwright is installed in the frontend repo. Note the current branch and any uncommitted work.

Done when you can name the existing screen whose structure you will copy, or say none exists, and everything missing for an unattended run is on the question list for step 6.

## 2. Pin the frames

| The user gave | Find it with |
|---|---|
| `/c/<canvas>?frame=<id>` | that frame |
| `?page=<id>` | every frame on the page |
| `&element=<id>` | the element with `data-doop-id="<id>"` in the frame |
| A name | the canvas the project's docs name, else `list_canvases`, then match the names in `get_canvas` |
| "What's ready" | `get_canvas` with `status: "approved"` |

A screen's states, sizes and themes are separate frames named after it, such as `Orders — empty` or `Orders — mobile dark`. Include them all. When several designs could be the target, such as an older and a newer direction, put the choice on the question list, recommending the approved one, else the newest, and read that one.

Done when every frame to build is on a list with its size.

## 3. Read the design

For every frame on the list:

- `get_frame`, then again with `expand_components: true`: the structure, then the full markup and CSS.
- `inspect_frame`: the computed values you build to. Pass `selectors` for what its outline skips. Measure here, never from a screenshot.
- `export_frame` as PNG at scale 2, saved to a scratch folder: the reference for step 8.

Once for the canvas: `get_tokens` as CSS, the style guides (`motion` holds the animations), each component the frames use, and `get_prototype` for navigation. When a frame has a `doop-github-screen` meta, also load `get_guide({ topic: "imported-frames" })`.

When a style guide or the project's docs disagree with the frame, the frame wins. Report the conflict.

Done when every frame has its values and a saved reference.

## 4. Map it to the code

Give every piece of the frames a home before writing any:

- **Tokens**: reuse the project variable with the same value, or add the missing one to the token file. When a shared token's value has drifted from Doop, leave it and add a new token for these screens, because changing it restyles others. Log it.
- **Components**: one Doop component is one code component. Its `code` field, when set, names the file. Reuse a match, adjust one that drifted after checking who else uses it, and create a shared one when the code has none.
- **Fonts and icons**: the exact files the frame uses, added the way the project hosts its own.
- **Layout**: one-off composition goes in the page's own files.

Done when every token, component, font and icon in the frames maps to an existing or a new file.

## 5. Settle the data

List every value shown, every action and every state in the frames, and find the endpoint and field that serves each one. The design's sample numbers are never real data, and a value with no source is a **gap**: never fill it with a made-up field on the frontend.

Then close every open point yourself:

- **Behaviour the frames leave out**, such as who may do this, what happens when it fails, and what an empty or double submit does: answer from the spec, then the existing code, then the simplest behaviour that is safe.
- **Gaps in the API**: write the contract. Give each endpoint's method, route, auth, request and response with types, validation and error cases, server-computed values, schema changes, and the layer each piece belongs in.
- **Design choices** the code has no precedent for, such as live updates or a cache: compare 2 or 3 candidates from [CANDIDATES.md](../era-architect/CANDIDATES.md) and take the simplest that meets the need.
- **Things the design implies that should not be built**: leave them out, with the reason.

Done when every item has a source or a contract, and every open point has your answer in the decision log.

## 6. Ask once

Send one message, then wait:

1. **Plan**: the frames, the contract in short, and the main decisions, in a few lines.
2. **Questions**: at most 4, each with your recommended answer first. Ask only when a wrong guess would waste the run or be hard to undo: which design, a product rule nobody wrote down, a schema change to existing data, missing access, uncommitted work in the way. Everything else stays in the log.
3. **Branch**: when HEAD is a branch named in `## Branches` in `CONVENTIONS.md` (or `main`, `master`, `dev` or `develop` when that section is missing), the name and base of the branch you will create.

A reply of "go" accepts every recommendation. With no questions, still send the plan and wait for "go".

Done when the user has replied, the log holds their answers, and HEAD is a work branch in every repo you will change. This is the last time you ask.

## 7. Build

Work in this order: backend with its tests, API client and types, then UI. Build the backend one behaviour at a time, test first, following [testing.md](../era-build/testing.md), and test each case in [failure-modes.md](../era-shared/failure-modes.md) that applies.

**Guardrail:** run migrations and seed data against a local or test database only. Leave deploys, shared environments, deleting existing data and new paid services to the user, and list them in the report.

When something blocks one piece, log it, finish everything that does not depend on it, and report that piece as not done.

Rewrite the frame in the project's own framework and CSS approach; do not paste its HTML. Carry over its hover, focus and disabled styles and its animations, with their reduced-motion rules. Add semantics, labels and keyboard behaviour without changing the look.

Done when every item from step 5 is wired up, every frame has a screen or state in the app, and every piece not done is logged with its blocker.

## 8. Prove it matches

Compare every frame on the list with the running app:

1. **Same content.** Mock the API to return exactly the values in the frame, using the project's own test mocks and sign-in setup. Otherwise text differences hide the layout ones.
2. **Compare.** Run [compare.mjs](scripts/compare.mjs) from the frontend repo, whose Playwright it uses. The comment at its top explains the options, including how to reach dark mode or an open dialog.
3. **Read the diff.** Open `diff.png`, then check the worst regions with `--styles` against the `inspect_frame` values.
4. **Fix the code and rerun.**

When matching would break a project rule or accessibility, such as contrast that is too low, keep the design and log it.

Done when every frame is under 1% mismatch and what remains is only font smoothing or live content. When 3 fixes in a row do not lower a frame's mismatch, move on and report it as **not matched**, with its number and the likely cause.

## 9. Review your own work

1. **Clean.** Run `era-unslop` on your changes with the Skill tool.
2. **Review.** Give a fresh subagent the diff command (untracked files included), the paths to `CONVENTIONS.md`, the ADRs and [CHECKLIST.md](../era-shared/CHECKLIST.md), the contract and the decision log. It reports critical and major issues only, each with `file:line`, its scenario and the fix. Without subagents, review the diff against the checklist yourself.
3. **Fix.** Check each finding against the code, then fix every real critical and major issue, with a test where one can catch it. When there were fixes, review them once more; whatever is still open after that goes in the report.

Done when every critical and major finding is fixed, rejected with a reason in the log, or listed as not done.

## 10. Verify

Rerun step 8's comparison on every frame whose UI code changed in step 9. Then run the build, tests and format check from `## Commands` in `CONVENTIONS.md`, or as CI runs them, in every repo you changed.

Done when all are green, or each failure you could not fix is in the report with its output. Leave the work uncommitted.

## Report

1. **Not done**: anything blocked, not matched or failing, and any critical or major issue still open. Leave it out when empty.
2. **Decisions I made**: the log entries the user has not seen, most costly to reverse first, one line each.
3. **Frames**: a table with each link and final mismatch.
4. **Built**: the files changed per repo, and the contract.
5. **For you**: design conflicts, and steps only the user should run, such as a shared migration.

End with: "Reviewed once already. For a second opinion before the PR, run `/era-review`."
