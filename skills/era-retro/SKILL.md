---
name: era-retro
description: Turn this session's corrections into lasting rules in CONVENTIONS.md, ADRs, CLAUDE.md or the era skills themselves.
disable-model-invocation: true
---

Every correction the user made in this session is a rule nobody wrote down. Find them and put each one where the next session will read it, so the same correction never has to be made twice.

## 1. Find the corrections

Read this conversation from the start. List every moment where:

- The user corrected the agent, or rejected an approach.
- The user repeated an instruction.
- The agent got stuck, retried, or made the same mistake twice.
- The user explained a convention, a reason, or a fact about the repo.

Done when every such moment is listed with a short quote of what the user said.

## 2. Place each one

Decide where each lesson belongs:

| Lesson is about | Goes to |
|---|---|
| A mistake a tool could catch (a banned API, an import shape, a file location) | a lint rule, test or CI check in this repo, not a written rule |
| How code in this repo is written | `CONVENTIONS.md` |
| A design decision with a trade-off | a new ADR in `docs/adr/` |
| How the user wants to work, in every repo | `~/.claude/CLAUDE.md` |
| How a specific `era-` skill behaves | that skill's file in the skills repo, `https://github.com/erandafdo94/skills` |
| A one-off that will not recur | nowhere; drop it |

Before adding, read the target file. When an existing line already covers the lesson, sharpen that line instead of adding a new one. When the session showed an existing line is wrong or stale, propose removing it.

## 3. Propose

Show every proposed edit as a short diff, grouped by file. Each new rule is one line, phrased as what to do, with its reason ("Return 409 on concurrency conflicts. Why: the frontend retries on 409").

Wait for the user to approve, edit or drop each one.

## 4. Apply

Apply only the approved edits. For a skill edit, use a local clone of the skills repo (find it by its remote, or ask where it is): make the edit on a new branch, open a PR, and copy the file into `~/.claude/skills/` so this machine uses it now. Why: edits made only in `~/.claude/skills/` drifted from the repo.

Done when every approved edit is in its file, and each changed file still reads in order (no duplicate rules, no contradictions).

End with one line per file changed.
