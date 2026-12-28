---
name: era-code-improve-ui
description: Find what makes an existing screen hard to use or generic, and design the better version in Doop, keeping the original to compare.
disable-model-invocation: true
argument-hint: "A route, screen or flow, and what bothers you about it"
---

Take a UI that exists in code and design a better one in Doop, without losing anything it can do. Every change answers a **finding**. The code stays untouched until `era-doop-to-code`.

[UI-CRAFT](../era-shared/ui-craft.md) is the quality bar and [DOOP-FRAMES](../era-shared/doop-frames.md) is how to lay out the canvas. Read both first.

## 1. Get the baseline

The baseline is a 1:1 copy of the current screen in Doop. Reuse one if it still matches the running app. Otherwise make it by following [era-code-to-ui](../era-code-to-ui/SKILL.md) for the target screens.

Then write the **inventory**: every value shown, every action, every state, and where each link goes.

Done when the baseline frames match and the inventory covers all of them.

## 2. Audit

Use the running app as a first-time user, on a phone size and on desktop, with the keyboard too. Walk the main task and count its steps. Then check every section of UI-CRAFT against the screens. For a live page with PostHog connected, read `get_page_insights`.

Write each finding as: what happens, where, the evidence (a step count, a contrast ratio, a screenshot, a file and line), and its rank:

- **Blocks**: someone cannot finish, or fails **Floor**.
- **Slows**: extra steps, confusion or hunting.
- **Looks off**: generic, inconsistent or dated.

Done when every UI-CRAFT section has been checked and every finding has evidence.

## 3. Agree the scope

Show the findings, worst first, and ask the user to pick one scope. Recommend one:

- **Polish**: same layout and brand; fix spacing, type, states, contrast and copy.
- **Rework**: same brand; new layout and flow.
- **Rebrand**: new look too.

In the same message, ask to put the new design on a **copy of the canvas** (`duplicate_canvas`). Why: changing a shared token or component restyles every frame that uses it, the baseline included.

The scope fixes the direction, so make one design, not Doop's usual two.

Done when the user has answered both.

## 4. Design it

Work through the findings in rank order, within the scope. For **Rebrand**, first follow "Pick a direction" in [era-ui](../era-ui/SKILL.md).

- **On a copy**: change the copied frames, tokens and components in place and keep their names. The original canvas is the "before".
- **On the same canvas**: make new frames on an `Improved` page, and give every changed token and component a new name.
- Keep every item in the inventory. Moving one is fine; removing one needs the user's yes.
- Keep the real copy and facts. Mark any value or action the backend lacks as **needs backend**.
- Add the phone, dark, state and motion work the baseline lacks, when the scope covers it. If the app has no dark mode at all, ask before adding it.

Done when every finding in scope has a change and every inventory item has a place.

## 5. Check

Run "Critique" in [era-ui](../era-ui/SKILL.md) on the new frames. Then walk the main task again and count its steps. If the count did not drop where a **Slows** finding said it would, go back to step 4.

Done when the evidence for every finding in scope has been measured again and passes, and nothing in the inventory is missing.

## Report

Links to the before and after, then a table: finding, what changed, frame. Add the main task's steps before and after, anything that **needs backend**, and which shared tokens or components changed, because those restyle other screens in the app. Once the user is happy with the frames, the next step is `era-doop-to-code` with the improved frames.
