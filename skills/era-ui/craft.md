# UI craft

The bar every new or improved design meets. The user's words and an existing brand win over the taste sections; nothing wins over **Floor**.

## Taste

- **Subject first.** Take colour, type, shape and imagery from the product's own world: its materials, tools, paperwork, places. Name the source of each choice.
- **One signature.** One element people would describe to a friend: a layout, an interaction, a way of showing the data. Everything around it stays quiet.
- **Swap test.** Put a competitor's name on the screen. If it still fits, the design is generic: change the layout or the signature, not just the colours.
- **Type does the work.** Pick faces for this subject, with a clear size jump between display, body and label. Use tabular figures where numbers line up.
- **Match the register.** A tool used all day earns its wow from speed, density and small moments. A marketing page can be louder.

## Slop

Each of these reads as AI-made. Remove it, unless the user or the existing brand asked for it:

- **Default faces**: Inter, Roboto, Arial, Open Sans, Poppins, Montserrat, Space Grotesk, DM Sans, Geist, Playfair Display, Instrument Serif, Fraunces.
- **Default palettes**: purple or indigo gradients; cream with a serif and terracotta; near-black with one neon accent.
- **Default layouts**: centred hero, two buttons and three feature cards; a row of four stat tiles over a chart; everything in same-radius cards with the same soft shadow.
- **Decoration**: gradient text, glass panels, glow blobs, a coloured stripe on a card's edge, emoji as icons, an icon in a tinted square above every heading.
- **Label tics**: an all-caps eyebrow above each heading, `01 / 02 / 03` on things that are not a sequence, `→` on every link, one headline word in another colour.
- **Copy**: "Seamless", "Elevate", "Unlock", "Welcome back!", invented testimonials or metrics.

## Friction

- **Main task first.** Each screen has one job and one primary action, visible without scrolling on a phone.
- **Count the steps** of the main task: every tap, field and decision. Remove, default or infer each one that does not change the outcome.
- **Undo beats confirm.** Confirm only what cannot be undone, and name the thing being destroyed.
- **Keep what people typed** through errors, back and refresh. Validate a field when it is left, and say how to fix it beside the field.
- **Show what happened.** Every action gets feedback where the person is looking. A button's verb matches its result: "Publish", then "Published".
- **Familiar controls.** Put the originality in the look and the signature. Navigation, forms and menus work the way people expect.

## Floor

- **Contrast**: 4.5:1 for text, 3:1 for large text, icons and control borders, in both themes. Compute it.
- **Not colour alone**: pair status colour with text or an icon.
- **Touch**: targets at least 44×44px with 8px between them. Nothing depends on hover.
- **Phone**: works at 320px with no sideways scroll. Redesign for the width instead of stacking: tables become rows, primary actions sit in thumb reach, inputs use 16px text or larger (iOS zooms below that).
- **Keyboard**: a visible focus style on every control, and focus order matches reading order.
- **States**: loading, empty and error for every screen that has data, and one awkwardly long name or list in the normal one. An empty state offers the first action.

## Dark mode

Design it; do not invert. Raise surfaces by making them lighter, since shadows vanish. Soften pure white text, desaturate the accent until it stops vibrating, and check images and charts on the dark ground.

## Motion

- **Every animation explains something**: where this came from, what changed, what is loading. Cut the rest, starting with fade-up on scroll.
- **One big moment** per flow at most, tied to the signature.
- **Fast**: 100–200ms for feedback, 200–350ms for panels and page changes. Ease out on enter, ease in and quicker on exit.
- **Cheap**: animate `transform` and `opacity`. Never block input while something moves.
- **Reduced motion**: under `prefers-reduced-motion`, replace movement with a short fade or nothing.

## Critique

Go through this file line by line against a screenshot of every new frame. Screenshots skip to the end of an animation, so check animated frames mid-motion with `delay_ms` too.

- Walk the main task on the phone frames as someone who has never seen the product. Fix every point where the next step is not obvious.
- Fix every **Slop** hit and every **Floor** failure.
- Remove one thing from each screen that nobody would miss.

Repeat until a full pass finds nothing to fix.
