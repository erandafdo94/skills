# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Skills repo

This repo holds personal Claude Code skills in `skills/`. Other people’s skills belong in README.md as links only. Do not copy, install, or auto-update them from this repository.

- Each skill is a folder holding a `SKILL.md`. The name is kebab-case, at most 64 characters, and matches the folder.
- Start a new skill with `./scripts/skills.ps1 new <name>`. Don't create the folder by hand: the script also links the skill into `~/.claude/skills` and updates the README personal-skills table.
- After changing a skill's `name` or `description`, run `./scripts/skills.ps1 index`. Never edit the table between the `skills:start`/`skills:end` markers in README.md by hand.
- Don't put skills in `~/.claude/skills` directly. Everything in there except the links this repo creates was installed by other tools.
- The `description` decides whether Claude loads the skill, so it must say what the skill does and when to use it. `disable-model-invocation: true` in the frontmatter makes a skill slash-only, and `index` marks it **Slash only.** in the table.

## The script is Windows-only

`skills.ps1` assumes Windows: it finds `~/.claude` through `$env:USERPROFILE` (or `CLAUDE_CONFIG_DIR`), uses backslash paths, and links skills with directory junctions. The user now also works on macOS, where `pwsh` isn't installed, so the script can't run there. If a command can't run, say so. Don't quietly do its steps by hand: tell the user what you did instead and what still needs the script.

`new` calls `link` with no names, which links every personal skill in this repo. Use `link <name>` to link just one.
