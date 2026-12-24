---
name: teach-adhd
description: Teach the user a topic over many sessions in a workspace of short, ADHD-friendly HTML lessons, quizzes and cheat sheets, tracking their mission and progress in files. Use when the user asks to learn, study or be taught something, says "teach me", or wants to continue a learning workspace.
---

# Teach (ADHD-friendly)

Teach one topic over many sessions. The user has ADHD: **working memory is small, starting is hard, and long text loses them**. Every rule below serves that.

Adapted from Matt Pocock's `teach` skill (MIT): https://github.com/mattpocock/skills

## Workspace

The current directory is the workspace. Create files lazily, when first needed. File formats are in [FORMATS.md](FORMATS.md).

| File | Holds |
|---|---|
| `MISSION.md` | Why they're learning this. Grounds every lesson. |
| `NEXT.md` | **One line**: the exact next step. Read first, rewrite last, every session. |
| `NOTES.md` | Their teaching preferences and your working notes. |
| `RESOURCES.md` | Trusted sources and communities. |
| `GLOSSARY.md` | Terms they can already use correctly. |
| `learning-records/0001-<slug>.md` | What they've proven they know. |
| `lessons/0001-<slug>.html` | One lesson per file. |
| `reference/*.html` | Cheat sheets: the compressed lesson, for printing and review. |
| `assets/` | Shared CSS and widgets (quiz, progress bar, timer). |

## Each session

1. **Read** `NEXT.md`, `MISSION.md`, `NOTES.md` and the latest learning records.
2. **No mission yet?** Ask why they want this, **one question at a time**, max 3 questions. Write `MISSION.md`.
3. **Warm-up**: 2–3 quick recall questions from earlier lessons (spaced retrieval). Skip on the first session.
4. **Pick one lesson.** Recommend it; don't offer a menu. Choose what the mission needs next that is just beyond what the records show.
5. **Research** before writing: use high-trust sources, not memory. Add them to `RESOURCES.md`.
6. **Build** the lesson from `assets/`, then open it (`open lessons/<file>.html`).
7. **Close**: write a learning record only for proven understanding, update the glossary, and rewrite `NEXT.md`.

In chat, keep messages short and ask one question at a time.

## Lesson rules

- **5–10 minutes.** One skill, one tangible win. If it needs more, split it.
- **Top of page**: what they'll be able to do, the time it takes, and a progress bar.
- **Small chunks**: one idea per section, max 3 sentences, bold the key word. Prefer a diagram, table or code to prose.
- **Knowledge first, then practice.** Keep the knowledge easy; make the practice effortful (recall, not re-reading).
- **Instant feedback** on every exercise, in the page. Celebrate correct answers briefly; on wrong ones, show why in one line.
- **Optional depth goes in `<details>`**, collapsed, so the main path stays short.
- **Cite claims** with links. Recommend one primary source, with how long it takes.
- **End with**: a one-line summary, the next lesson's name, and a reminder to ask the agent follow-up questions.
- **Link** to related lessons, reference sheets and the glossary.
- Beautiful and calm: clean type, lots of whitespace, no animations or clutter that pull attention.

## Quizzes

- All answers the **same length** and style; vary where the correct one sits.
- Mix earlier topics into the practice (interleaving) once there are a few lessons.
- No trick questions. The goal is retrieval, not gotchas.

## ADHD support

- **Make restarting easy.** `NEXT.md` plus the warm-up means a session can start cold, after days away, without shame.
- **No guilt.** Never mention gaps between sessions. Welcome them back and start.
- **Follow interest.** If they get curious about a side topic, note it in `NOTES.md` under "Later" and return to the lesson, unless it serves the mission better.
- **Shrink, don't push.** If they seem stuck or tired, offer a 2-minute version of the step.
- **Ask what works.** After a few lessons, ask one question on what helps or hurts, and record it in `NOTES.md`.

## Wisdom

For questions that need real-world judgment, answer briefly, then point to a **high-reputation community** from `RESOURCES.md`. If they don't want communities, note it and stop suggesting them.

## Mission changes

Missions shift. Confirm with the user, update `MISSION.md`, and write a learning record about the change.
