---
name: era-update
description: Update the local skills in ~/.claude/skills to the latest main of the skills repo, keeping local edits unless the user says to replace them.
disable-model-invocation: true
argument-hint: "Optional branch or commit (defaults to main)"
---

Bring `~/.claude/skills/` up to date with the skills repo, without losing edits made locally (for example by `era-retro`). The repo is `https://github.com/erandafdo94/skills`; its skills live under `skills/<name>/`.

`~/.claude/skills/.era-version` holds the commit the local skills were last updated from. It may not exist yet.

## 1. Fetch

Clone the repo into a new temporary directory (`mktemp -d`) and check out the user's argument, or `main`. Note its commit SHA.

Done when the clone is at the target commit. Fail with the reason if the clone or checkout fails.

## 2. Classify

Compare every file under the clone's `skills/` with the same path under `~/.claude/skills/`, and put each in one group:

- **New**: missing locally.
- **Same**: identical.
- **Outdated**: differs, and the local file matches the version at the commit in `.era-version` (`git show <sha>:skills/<path>`). Safe to replace.
- **Edited locally**: differs, and there is no `.era-version` or the local file does not match its commit.
- **Removed upstream**: a file in a local skill folder that the repo also has, but not in the target commit; or a local folder that the target commit does not have and that is `era-*` or was in the repo at the `.era-version` commit (a renamed skill leaves its old folder behind).

Leave local folders that were never in the repo and are not `era-*` alone, and leave local dotfiles (such as `list-skills/.artifact`) alone: they are state the skill keeps, not files the repo removed.

Done when every file is in exactly one group.

## 3. Ask

Show one table: the count per group and the skills each touches. Then:

- **Edited locally**: show each file's diff against the repo version, and ask per file: take the repo version, or keep the local one. When there is no `.era-version`, first offer to take the repo version for all of them at once. When a local edit looks worth keeping for good, say it belongs in the repo and offer to show the change to commit there.
- **Removed upstream**: ask once whether to move them to `~/.claude/skills/.trash/`.

Wait for the answers before changing anything.

## 4. Apply

Copy **New** and **Outdated** files, and the **Edited locally** files the user chose to replace. Move the approved **Removed upstream** items to `~/.claude/skills/.trash/<name>-<timestamp>`; never delete. Write the target SHA to `.era-version`, then delete the temporary clone.

Done when every file not kept by the user matches the clone, and `.era-version` holds the target SHA.

End with the commits since the previous `.era-version` (`git log --oneline <old>..<new>`), or "first update" when there was none, and one line per skill changed.
