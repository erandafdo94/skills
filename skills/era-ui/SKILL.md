---
name: era-ui
description: Design a distinctive, easy-to-use UI in Doop from a requirement, with mobile, dark mode, states and motion, ready for era-doop-to-code.
disable-model-invocation: true
argument-hint: "What to design, or a spec in docs/specs/"
---

Design **new** screens in Doop that look made for this product and take no learning. The output is frames, not code. For a screen that already exists in code, use `/era-code-to-ui` to copy it or `/era-code-improve-ui` to make it better.

[UI-CRAFT](../era-shared/ui-craft.md) is the quality bar and [DOOP-FRAMES](../era-shared/doop-frames.md) is how to lay out the canvas. Read both first.

## 1. Read the ground

Read the spec or requirement, the project's docs, its existing UI and tokens, and the Doop canvas with its tokens, components and style guides. An existing design system is the brief: use it, and skip step 3.

Settle four things: **who** uses this and where, the **main task**, the **screens** it needs, and the **data and actions** on each. Ask only for what you cannot find, up to 3 questions in one go, each with your recommended answer. If the product already exists without a dark mode, one of them is whether to add it.

Done when all four are written down and every screen serves the main task.

## 2. Cut the friction

Write the main task as numbered steps, from arriving to done. Apply **Friction** in UI-CRAFT to each step, then write the shorter version.

Done when every remaining step has a reason to exist.

## 3. Pick a direction

Sketch **3 directions** that differ in layout and signature, not just colour, each following its own exemplar from `search_inspiration`. Check each against **Slop** and the swap test, and replace any that fails.

Draw the main screen's first view of each as a frame on a `Directions` page. Write literal values in these three, because canvas tokens would tie them together. Give the user the link and, per direction, one line: its idea, its signature, its risk. Recommend one and wait for the pick.

Done when the user has picked. Record the pick and why with `save_decision`.

## 4. Build the system

From the picked direction, create the tokens (colour by role, type, spacing, radii) with **light and dark** values, then the components with their hover, focus, disabled and loading states. When the project already has code components, set each match's `code` path.

Done when every contrast pair passes **Floor** in both themes.

## 5. Design the screens

Work in this order:

1. The main screen at phone size, then desktop. Screenshot and fix it before going on.
2. The other screens, both sizes.
3. The states each screen needs.
4. Motion, and the `motion` style guide.
5. Dark frames.
6. The prototype links for the main task, when it spans more than one screen.

Done when every screen from step 1 has its phone, desktop, state and dark frames, and every animation is in the `motion` guide.

## 6. Critique

Go through UI-CRAFT line by line against a screenshot of every frame. Screenshots skip to the end of an animation, so check animated frames mid-motion with `delay_ms` too.

- Walk the main task on the phone frames as someone who has never seen the product. Fix every point where the next step is not obvious.
- Fix every **Slop** hit and every **Floor** failure.
- Remove one thing from each screen that nobody would miss.

Done when a full pass finds nothing to fix.

## Report

The canvas or prototype link, the signature in one line, the main task's step count, and any data or action the backend may not have yet. Once the user is happy with the frames, the next step is `era-doop-to-code` with the page link.
