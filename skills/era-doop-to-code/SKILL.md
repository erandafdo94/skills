---
name: era-doop-to-code
description: Build a Doop design in the codebase so the running app matches the frame one-to-one, with real data behind it. Use when the user wants a Doop link, page, frame or component built or ported, refers to "the design", "the mockup" or "the canvas" as something to code, or says the app doesn't match it.
---

Make the running app look exactly like the Doop frame, and give it real data and actions through the project's own frontend and backend. The user will hold the result up next to the frame, so close is a failure.

The frame decides **how it looks**. The project's rules decide **how the code is organised**. Doop is read-only here: when the design itself looks wrong, build it as drawn and raise it in the report.

## 1. Read the ground

In every repo involved, read `CLAUDE.md` or `AGENTS.md`, `CONVENTIONS.md`, the ADRs in `docs/adr/` that touch this area, and the closest existing screen.

Check the branch before changing code. When HEAD is a branch named in `## Branches` in `CONVENTIONS.md` (or `main`, `master`, `dev` or `develop` when that section is missing), propose a branch name and its base, ask, and create it.

Done when you can name the existing screen whose structure you will copy, or say none exists, and HEAD is a work branch in every repo you will change.

## 2. Pin the frames

| The user gave | Find it with |
|---|---|
| `/c/<canvas>?frame=<id>` | that frame |
| `?page=<id>` | every frame on the page |
| `&element=<id>` | the element with `data-doop-id="<id>"` in the frame |
| A name | the canvas the project's docs name, else `list_canvases`, then match the names in `get_canvas` |
| "What's ready" | `get_canvas` with `status: "approved"` |

A screen's states, sizes and themes are separate frames named after it, such as `Orders — empty` or `Orders — mobile dark`. Include them all. When several designs could be the target, such as an older and a newer direction, list them with their sizes and ask.

Done when every frame to build is on a list with its size.

## 3. Read the design

For every frame on the list:

- `get_frame`, then again with `expand_components: true`: the structure, then the full markup and CSS.
- `inspect_frame`: the computed values you build to. Pass `selectors` for what its outline skips. Measure here, never from a screenshot.
- `export_frame` as PNG at scale 2, saved to a scratch folder: the reference for step 7.

Once for the canvas: `get_tokens` as CSS, the style guides (`motion` holds the animations), each component the frames use, and `get_prototype` for navigation. When a frame has a `doop-github-screen` meta, also load `get_guide({ topic: "imported-frames" })`.

When a style guide or the project's docs disagree with the frame, the frame wins. Report the conflict.

Done when every frame has its values and a saved reference.

## 4. Map it to the code

Give every piece of the frames a home before writing any:

- **Tokens**: reuse the project variable with the same value, or add the missing one to the token file. When a shared token's value has drifted from Doop, ask before changing it, because it restyles other screens.
- **Components**: one Doop component is one code component. Its `code` field, when set, names the file. Reuse a match, adjust one that drifted after checking who else uses it, and create a shared one when the code has none.
- **Fonts and icons**: the exact files the frame uses, added the way the project hosts its own.
- **Layout**: one-off composition goes in the page's own files.

Done when every token, component, font and icon in the frames maps to an existing or a new file.

## 5. Settle the data

List every value shown, every action and every state in the frames, and find the endpoint and field that serves each one. The design's sample numbers are never real data, and a value with no source is a **gap**: never fill it with a made-up field on the frontend.

For gaps, propose a contract and **wait for the user's OK**:

- each endpoint's method, route, auth, request and response, with field names and types
- validation and error cases, and which values the server computes
- schema and migration changes, and the layer each piece belongs in
- anything the design implies that should not be built, and why

Done when every item on the list has a source, and every gap has the user's answer.

## 6. Build

Work in this order: backend with its tests, API client and types, then UI.

Rewrite the frame in the project's own framework and CSS approach; do not paste its HTML. Carry over its hover, focus and disabled styles and its animations, with their reduced-motion rules. Add semantics, labels and keyboard behaviour without changing the look.

Done when every item from step 5 is wired up and every frame has a screen or state in the app.

## 7. Prove it matches

Compare every frame on the list with the running app:

1. **Same content.** Mock the API to return exactly the values in the frame, using the project's own test mocks and sign-in setup. Otherwise text differences hide the layout ones.
2. **Compare.** Run [compare.mjs](scripts/compare.mjs) from the frontend repo, whose Playwright it uses. The comment at its top explains the options, including how to reach dark mode or an open dialog.
3. **Read the diff.** Open `diff.png`, then check the worst regions with `--styles` against the `inspect_frame` values.
4. **Fix the code and rerun.**

When matching would break a project rule or accessibility, such as contrast that is too low, keep the design and report it as a question.

Done when every frame is under 1% mismatch and what remains is only font smoothing or live content.

## 8. Verify

Run the build, tests and format check from `## Commands` in `CONVENTIONS.md`, or as CI runs them, in every repo you changed.

Done when all are green. Leave the work uncommitted.

## Report

A table of frames with their link and final mismatch. Then the files changed per repo, the contract built, conflicts and design questions, and anything the user must decide. End with: "Check it with `/era-review`."
