# File formats

Keep every file short. If one runs past a screen, cut it.

## MISSION.md

```md
# Mission: {topic}

## Why
{1–3 sentences: the real outcome they want, not "understand X".}

## Done when
- {Something observable they'll be able to do}

## Constraints
- {Time per session, budget, preferences}

## Not now
- {Adjacent topics to skip for now}
```

One mission per workspace. Push back on vague goals before writing it.

## NEXT.md

One line, written so it can be started cold:

```md
Next: lesson 0004, writing your first SQL JOIN (8 min). Warm up with 0002 and 0003.
```

## Learning record (`learning-records/NNNN-slug.md`)

```md
# {What they now know}

{1–3 sentences: what was proven, how (quiz, exercise, prior experience), and what it changes for the next lessons.}
```

- **Write one** when they prove understanding, state prior knowledge, fix a misconception, or the mission changes.
- **Don't write one** for material that was only covered.
- When a later record replaces one, add `Status: superseded by NNNN` to the old one; don't delete it.
- Number by taking the highest existing number plus one.

## RESOURCES.md

```md
# {Topic} resources

## Knowledge
- [Title](url): what it covers; when to use it; time to read or watch.

## Communities
- [Name](url): why it's trustworthy; what to ask there.

## Gaps
- {Areas with no good source yet}
```

High-trust sources only, one note per entry, and prune weak ones.

## GLOSSARY.md

```md
# {Topic} glossary

**Term**: one-sentence definition of what it is.
_Avoid_: other names for it
```

- Add a term only once they can use it correctly.
- Pick one name per concept and use it in every lesson.
- Update definitions as their understanding grows.
