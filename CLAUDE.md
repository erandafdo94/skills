# Skills repo

This repo holds the user's Claude Code skills: `skills/` for ones they wrote, `saved/` for ones copied from other people's repos.

- Each skill is a folder holding a `SKILL.md`. The name is kebab-case, at most 64 characters, and matches the folder.
- Start a new skill with `./scripts/skills.ps1 new <name>`. Don't create the folder by hand: the script also links the skill into `~/.claude/skills` and updates the README tables.
- Save someone else's skill with `./scripts/skills.ps1 add <url> [path]`, which records its origin in `SOURCE.yml`. It is not linked until the user has read it and runs `link`. Don't link a saved skill for them without being asked.
- After changing a skill's `name` or `description`, run `./scripts/skills.ps1 index`. Never edit the tables between the `skills:start`/`skills:end` markers in README.md by hand.
- Don't put skills in `~/.claude/skills` directly. Everything in there except the junctions this repo creates was installed by other tools.
- The `description` decides whether Claude loads the skill, so it must say what the skill does and when to use it.
