# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Skills repo

This repo holds the user's Claude Code skills in `skills/`. The script still supports a `saved/` folder for skills copied from other people's repos, but the user doesn't want anyone else's skills kept here: don't add any unless they ask. It has no build and no tests. The only code is `scripts/skills.ps1` and the weekly workflow that runs it.

- Each skill is a folder holding a `SKILL.md`. The name is kebab-case, at most 64 characters, and matches the folder.
- Start a new skill with `./scripts/skills.ps1 new <name>`. Don't create the folder by hand: the script also links the skill into `~/.claude/skills` and updates the README tables.
- Save someone else's skill with `./scripts/skills.ps1 add <url> [path]` (`-All` saves every skill under that URL, `-As <name>` saves it under another name). It records the skill's origin in `SOURCE.yml`. It is not linked until the user has read it and runs `link`. Don't link a saved skill for them without being asked.
- After changing a skill's `name` or `description`, run `./scripts/skills.ps1 index`. Never edit the tables between the `skills:start`/`skills:end` markers in README.md by hand.
- Don't put skills in `~/.claude/skills` directly. Everything in there except the links this repo creates was installed by other tools.
- The `description` decides whether Claude loads the skill, so it must say what the skill does and when to use it. `disable-model-invocation: true` in the frontmatter makes a skill slash-only, and `index` marks it **Slash only.** in the table.

## The script is Windows-only

`skills.ps1` assumes Windows: it finds `~/.claude` through `$env:USERPROFILE` (or `CLAUDE_CONFIG_DIR`), uses backslash paths, and links skills with directory junctions. The user now also works on macOS, where `pwsh` isn't installed, so the script can't run there. If a command can't run, say so. Don't quietly do its steps by hand: tell the user what you did instead and what still needs the script.

`new` calls `link` with no names, which links every skill, saved ones included. Use `link <name>` when only one skill should be linked.

## Saved skills

- `SOURCE.yml` records `repo`, `path`, `ref`, the `commit` fetched, and the `saved`/`updated` dates. `update` uses it to fetch the skill again. It overwrites the whole folder, so any local edits to a saved skill are lost. To keep changes, copy the skill into `skills/` and make it your own.
- `update` decides whether a skill changed by hashing its files, leaving out `SOURCE.yml`.
- Files such as `agents/openai.yaml` come from the source repo (they are metadata for other agents). Leave them alone.
- `.github/workflows/update-saved-skills.yml` runs `update` every Sunday on `windows-latest`. It force-pushes `bot/update-saved-skills` and opens a PR, or updates the one already open. Read that diff as instructions Claude will follow, not just as code.
