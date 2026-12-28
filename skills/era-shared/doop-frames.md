# Doop frames

How the UI skills lay out a canvas, so `era-doop-to-code` finds every state, size and theme of a screen.

## Canvas

If the Doop tools are missing, stop and say so. Use the canvas the user named, else the one the project's docs name, else the match in `list_canvases`. Ask before creating one when a likely match exists.

## Names

One Doop page per flow, one frame per screen, state, size and theme:

| Frame | Name |
|---|---|
| Desktop, light | `Orders` |
| A state | `Orders — empty`, `Orders — error`, `Orders — dialog open` |
| Phone | `Orders — mobile` |
| Dark | `Orders — dark`, `Orders — mobile dark` |

- Desktop frames are 1280 wide and phone frames 390, unless the project has its own breakpoints. Fit the height to the content.
- A dark frame is the same markup with `data-doop-theme="dark"` on `<html>`. Every colour difference lives in the tokens. Make dark frames last, so light fixes are not made twice.

## Motion

A still frame cannot show motion, so record it in a style guide named `motion` (`set_guidelines`): for each animation, the trigger, the element, the properties, the duration, the easing, and what replaces it under reduced motion. Put the real `@keyframes` and transitions in the frame's `<style>` too.
