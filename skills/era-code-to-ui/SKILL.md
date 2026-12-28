---
name: era-code-to-ui
description: Recreate screens that exist in code as Doop frames that match the running app 1:1, with its tokens and components.
disable-model-invocation: true
argument-hint: "A route, screen or component (or 'whole app')"
---

Copy the **running app** into Doop exactly as it is, flaws included. The app is the source of truth, and this skill never changes its code. Improving it is `/era-code-improve-ui`.

Read [DOOP-FRAMES](../era-shared/doop-frames.md) first; it sets the canvas layout.

**Privacy:** Doop is an external service. Run against mock or seed data. If only real data is available, replace names, emails, amounts and anything else personal with fakes of the same length.

## 1. Pin the screens

Find each target's route, page file and components, plus the states, breakpoints and themes the code really has. For more than 5 screens, list them in order and confirm before starting.

Done when every target has a list of frames to make. Do not add a dark, mobile or empty frame the app does not have.

## 2. Run and capture

Start the app the way the project's docs or browser tests do, with its own mocks and sign-in setup. For every frame on the list, capture a screenshot at 2x and the computed styles and boxes of its elements. Code says what should happen; the rendered page says what does, so the rendered value wins.

If the app will not run, say why and ask whether to go on from source alone. Then mark every frame in the report as **unverified**.

Done when every frame on the list has a screenshot.

## 3. Rebuild the system

- **Tokens**: carry over the code's tokens with their names, adjusted only to fit Doop's namespaces, with every theme's values. A value hard-coded in one place stays a literal; list it in the report.
- **Fonts**: use the app's real files. Add any that Doop does not host with `upload_font`.
- **Components**: make one Doop component per shared code component, with its variants and states as props, and set `code` to its name, path and usage. If the project has a published Storybook, use `import_storybook` instead.
- **Icons and images**: use the app's own files.

Reuse what the canvas already has when it matches the code. If it differs, ask before changing it, because other frames use it.

Done when every shared component on the target screens has a Doop component that points at its file.

## 4. Build the frames

Compose each screen from those components as static markup, with the same copy and data as the capture. Carry over hover and focus rules, keyframes and transitions, and write the `motion` style guide if the app animates.

Done when every frame on the list exists and every animation is in the `motion` guide.

## 5. Prove it matches

Export each frame as PNG at scale 2 and compare it with the app, using [compare.mjs](../era-doop-to-code/scripts/compare.mjs). Run it from the frontend repo, whose Playwright it uses, with the app as `--url` and the frame's PNG as `--ref`. The comment at its top explains the options, including how to reach dark mode or an open dialog.

Look at `diff.png`, fix the **frame**, and rerun. Without Playwright or the script, compare screenshots side by side and measured values, and say so in the report.

Done when every frame is under 1% mismatch and what remains is only font smoothing or live content.

## Report

The canvas link, a table of frames with their mismatch, the hard-coded values and near-duplicate components you found, and anything you could not match. List UI problems you noticed in one line each, unfixed, and offer `/era-code-improve-ui` for them.
