---
name: doop-to-code
description: Implement a Doop design in the codebase so the result matches the Doop frame one-to-one — pixel-exact layout, tokens, type, copy and components — and wire up the backend the screen needs (API contract proposed first, then built end to end). Use this whenever the user wants to build, implement, apply, code up, port or "make it match" a screen, page, frame, flow or component from Doop (a Doop link like /c/<canvas>?frame=…, a frame or page name, or frames marked ready_for_dev), or says the app doesn't match the Doop design, even if they don't say "Doop" explicitly but refer to "the design", "the canvas" or "the mockup" in a project that uses Doop.
---

# Doop → code, one-to-one

The user's Doop canvas is the visual source of truth. The job is to make the running app look
exactly like the frame — same spacing, sizes, colours, type, radii, borders, icons and copy — and
to give the screen real data and real actions through the project's own frontend and backend.
"Close enough" is a failure: the user will hold the result up next to the frame.

Doop is read-only for this skill. Don't edit, approve or restyle frames; if the design itself looks
wrong, say so and let the user fix it in Doop.

## 0. Ground yourself

- Call `get_guide({ topic: "doop-instructions" })` once (the Doop server requires it), and
  `get_guide({ topic: "imported-frames" })` if a frame carries a `doop-github-screen` meta.
  Use one `agent_name` (e.g. "Claude") on every Doop call and `set_status` per phase so people
  on the canvas see what you are doing ("Implementing Holdings screen in code").
- Read the project's rules before touching code: `AGENTS.md`, `CLAUDE.md`, `README.md`,
  `CONVENTIONS.md`, the ADRs in `docs/adr/`, migration notes, in every repo involved (frontend and backend). They decide file placement,
  naming, styling approach, test and format commands, and what needs the user's sign-off.
  Project rules win on *how code is organised*; the Doop frame wins on *how it looks*.

## 1. Resolve the target

The user may give any of these:

- **A Doop link** — `/c/<canvas_id>?frame=<frame_id>` (one frame), `?page=<page_id>` (every
  frame on that page), `&element=<id>` (one element: find `data-doop-id="<id>"` in the frame).
- **A name** — "the Holdings screen on Portfolio · Graphite". `list_canvases` → `get_canvas`
  (with `page_id` once you know the page) and match frame names. Project docs often name the
  canvas and page id; use them.
- **"What's ready"** — `get_canvas` with `approval_status: "ready_for_dev"`.

If the match is ambiguous (several frames with similar names, an older and a newer direction,
desktop and mobile variants), list the candidates with names and sizes and ask which to build.
Nearby frames named like states ("— empty", "— error", "— dialog open", "mobile") belong to the
same screen: include them, because the user expects those states to match too.

## 2. Collect the design precisely

For each frame:

1. `get_frame` (default) to see structure and which parts are `<doop-use>` component instances,
   and `get_frame` with `expand_components: true` for the full rendered markup and CSS.
2. `inspect_frame` for computed values — fonts, sizes, colours, radii, shadows, element boxes.
   Pass `selectors` for anything the automatic outline skips. These numbers are what you build to;
   do not eyeball from the screenshot.
3. `get_tokens` with `format: "css"` (and `json` if you need types/themes).
4. `get_guidelines` for style guides that are relevant, and `list_components`/`get_component`
   for each component the frame uses.
5. `export_frame` as PNG at `scale: 2` — this is the reference image for the comparison loop.
   Download it to a scratch directory.
6. If the page has a prototype (`get_prototype`), read it for navigation and interactions.

**Conflicting sources.** If a Doop style guide, the frame, and the project docs disagree (e.g. a
guideline describes an older direction than the frame), the frame you were asked to build wins
for visuals. Mention the conflict in your report; ask only if it changes what you'd build.

## 3. Map design to the codebase

Before writing code, map every piece of the frame to where it belongs:

- **Tokens.** Map each Doop token the frame uses to the project's token file (find it — e.g.
  `src/theme/tokens.css`). Reuse an existing variable whose value matches; add a missing token
  there rather than hard-coding a value in a component. If a project token has drifted from the
  Doop value, flag it — changing a shared token restyles other screens, so confirm first unless the
  user asked to sync tokens.
- **Components.** Each Doop component should correspond to one code component. Reuse the existing
  one when it matches; adjust it (carefully — other screens use it) when it has drifted; create a
  shared component when Doop treats something as a component and the code has none. Don't inline a
  copy of something that is a component in Doop.
- **Layout.** One-off composition (page grid, section wrappers) goes in the page's own files,
  following the project's page structure.
- **Assets.** Use the same icons and images: fetch the SVG/URL the frame uses and add it to the
  project's assets the way the project does. No substitute icon sets, no emoji.
- **Fonts.** Use the exact family, weight, size, line-height and letter-spacing. If the project
  lacks the font, add it the way the project hosts fonts.

Translate Doop's markup into the project's idiom (its framework, CSS approach, semantic HTML,
accessibility patterns) — don't paste the frame HTML. Native semantics, labels, focus styles and
keyboard behaviour are added without changing what the frame looks like. Hover/focus/disabled
states come from the frame's `<style>` block; carry them over.

## 4. Work out the data contract (backend)

The frame shows sample content; the real screen needs real data and real actions. Build an
inventory from the UI:

- Every value shown (list rows, totals, labels that come from data, badges, dates, currencies)
- Every action (buttons, forms, filters, sort, pagination, menus, dialogs, deletes)
- Every state the frames show (loading, empty, error, validation messages)

Then read the backend: which endpoints, DTOs, services and entities already cover these. Check the
frontend's API client and types too.

- **Already covered** → wire the UI to it. Never invent response fields on the frontend to fill
  the design; if a shown value has no source, it's a gap.
- **Gaps** → write a short contract proposal and stop for the user's OK before building it:
  - endpoints (method, route, auth), request and response shapes with field names and types
  - validation and error cases, which values are computed server-side
  - entity / schema / migration changes and where each piece lives in the project's layers
  - anything the design implies that you think should *not* be built (and why)

  Show this with `send_to_user` (or in your reply) and ask. Building backend structure unasked is
  exactly what projects with "discuss architecture first" rules forbid, and a wrong contract is
  expensive to unwind.

Business logic (calculations, authorization, eligibility) stays in the backend; the frontend
formats and displays. Sample numbers from the design are never used as real data.

## 5. Build

After the contract is agreed: backend first (following its layers, with tests at the level the
project's rules ask for), then the frontend API calls and types, then the UI. Keep each change in
the repo that owns it, and follow each repo's formatter.

## 6. Prove it matches — the comparison loop

This is what makes it one-to-one rather than "inspired by". Render the real page at the frame's
size with data that matches the design's sample content, compare, fix, repeat.

1. **Make the page show the design's content.** Run the app the way the project's browser tests do
   (e.g. its Playwright/Vite setup) with API responses mocked to return exactly the values the frame
   shows — same names, numbers, dates. Without this, text differences drown out real layout
   differences. Reuse the project's mocking (MSW handlers, Playwright routes) instead of inventing
   a new harness; for signed-in pages, set up the session the way the project's e2e tests do.
   Put the setup in a small module for `--setup` (see the script), and keep it out of the repo
   unless it's useful as a test.
2. **Run the comparison** with the bundled script (Playwright from the project's `node_modules`,
   no other dependencies):

   ```bash
   cd <frontend-repo>   # so the project's Playwright is found
   node ~/.claude/skills/doop-to-code/scripts/compare.mjs \
     --url http://localhost:5173/app/portfolio \
     --ref /path/to/doop-frame@2x.png \
     --width 1280 --height 800 --scale 2 \
     --out /path/to/scratch/compare-1 \
     [--setup /path/to/setup.mjs] [--wait "main h1"] [--full-page]
   ```

   It writes `actual.png`, `diff.png` (mismatches in red over a faded copy of the reference) and
   prints JSON: overall mismatch percentage and the worst regions as boxes in design px. Look at
   `diff.png` and the two images — don't just trust the number.
3. **Check values, not only pixels.** For the elements in the worst regions, compare the
   `inspect_frame` values (font size/weight, line-height, letter-spacing, colours, padding, gaps,
   radii, borders) against the computed styles in the browser. `--styles "<selector>,…"` makes the
   script print computed styles and boxes for those elements.
4. **Fix and rerun** until the remaining mismatch is only what can't match (font anti-aliasing,
   a live chart, a timestamp). Typical target: under ~1% mismatch and no structural region left.
   Do the same for each state frame (empty, error, dialog) and each breakpoint the design has.

If something can't match without breaking a project rule or accessibility (e.g. contrast too low,
a control too small to tap), keep the design, and list it in the report as a design question rather
than silently "improving" it.

## 7. Finish

- Run every check the project requires for the repos you changed (format, tests, build, e2e).
- `set_status` to empty on Doop.
- Report briefly: frames implemented (with links), files changed per repo, the API contract that
  was built, the final mismatch per frame and what the residue is, conflicts found between Doop and
  the code or docs, checks run and their results, and anything left for the user to decide.
