# skills

My personal [Claude Code skills](https://docs.claude.com/en/docs/claude-code/skills), kept under version control.

## Skills

<!-- skills:start -->
### Mine

| Skill | What it does |
|---|---|
| [`doop-to-code`](skills/doop-to-code/SKILL.md) | Implement a Doop design in the codebase so the result matches the Doop frame one-to-one — pixel-exact layout, tokens, type, copy and components — and wire up the backend the screen needs (API contract proposed first, then built end to end). Use this whenever the user wants to build, implement, apply, code up, port or "make it match" a screen, page, frame, flow or component from Doop (a Doop link like /c/<canvas>?frame=…, a frame or page name, or frames marked ready_for_dev), or says the app doesn't match the Doop design, even if they don't say "Doop" explicitly but refer to "the design", "the canvas" or "the mockup" in a project that uses Doop. |

### Saved from others

_None yet. Run `./scripts/skills.ps1 add <github-url>` to save one._
<!-- skills:end -->

The tables are generated from each skill's frontmatter by `./scripts/skills.ps1 index`. Don't edit them by hand.

## Layout

```
skills/<name>/      skills I wrote: SKILL.md plus any reference files or scripts it uses
saved/<name>/       skills copied from other people's repos, each with a SOURCE.yml saying where from
templates/SKILL.md  starting point for new skills
scripts/skills.ps1  new / add / update / remove / link / unlink / index / list
```

## How it works

Claude Code loads personal skills from `~/.claude/skills`. `link` adds a directory junction there for each skill in `skills/` and `saved/`, so Claude uses the files in this repo directly: any edit is live at once, and git tracks it. Junctions don't need admin rights or Developer Mode.

## My own skills

```powershell
./scripts/skills.ps1 new my-skill   # scaffold skills/my-skill, link it and update the table
# edit skills/my-skill/SKILL.md, starting with the description
./scripts/skills.ps1 index          # after changing a name or description
git add -A; git commit -m "Add my-skill"
```

## Skills from other people

```powershell
# Paste a GitHub folder URL...
./scripts/skills.ps1 add https://github.com/owner/repo/tree/main/skills/some-skill
# ...or give the repo and the folder. With no folder, it lists the skills the repo has.
./scripts/skills.ps1 add https://github.com/owner/repo skills/some-skill
./scripts/skills.ps1 add https://github.com/owner/repo skills/some-skill -As other-name   # if the name is taken

# Read saved/some-skill/ first: a skill is instructions Claude will follow. Then:
./scripts/skills.ps1 link

./scripts/skills.ps1 update some-skill   # pull the latest from its source (no name: all saved skills)
```

`add` copies the folder in, so the skill keeps working even if the original repo changes or disappears, and it is never linked until you run `link`. `update` changes the files in place, and a linked skill picks up the change at once: check `git diff` before you commit, and `git checkout saved/<name>` to undo.

A GitHub Action ([update-saved-skills.yml](.github/workflows/update-saved-skills.yml)) runs `update` every Sunday and opens a pull request if anything changed. Merge it, then `git pull` here. You can also start it from the Actions tab. For the action to open pull requests, turn on **Settings → Actions → General → Workflow permissions → Allow GitHub Actions to create and approve pull requests**.

You can edit a saved skill freely, but `update` overwrites your edits. If you want to keep changes, copy it into `skills/` and make it your own.

If this repo is ever made public, check each saved skill's licence first.

## Other commands

```powershell
./scripts/skills.ps1 list            # every skill, and whether it is linked
./scripts/skills.ps1 remove <name>   # delete a skill (mine or saved) and its link
./scripts/skills.ps1 link            # on a new machine after cloning, or after pulling
./scripts/skills.ps1 unlink          # remove only the junctions that point into this repo
```
