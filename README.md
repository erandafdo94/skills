# skills

My personal [Claude Code skills](https://docs.claude.com/en/docs/claude-code/skills), kept under version control.

## Skills

<!-- skills:start -->
### Mine

| Skill | What it does |
|---|---|
| [`doop-to-code`](skills/doop-to-code/SKILL.md) | Implement a Doop design in the codebase so the result matches the Doop frame one-to-one — pixel-exact layout, tokens, type, copy and components — and wire up the backend the screen needs (API contract proposed first, then built end to end). Use this whenever the user wants to build, implement, apply, code up, port or "make it match" a screen, page, frame, flow or component from Doop (a Doop link like /c/<canvas>?frame=…, a frame or page name, or frames marked ready_for_dev), or says the app doesn't match the Doop design, even if they don't say "Doop" explicitly but refer to "the design", "the canvas" or "the mockup" in a project that uses Doop. |

### Saved from others

| Skill | What it does | Source |
|---|---|---|
| [`ask-matt`](saved/ask-matt/SKILL.md) | **Slash only.** Ask which skill or flow fits your situation. A router over the skills in this repo. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`claude-handoff`](saved/claude-handoff/SKILL.md) | **Slash only.** Hand the current conversation off to a fresh background agent that picks up the work immediately. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`codebase-design`](saved/codebase-design/SKILL.md) | Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`code-review`](saved/code-review/SKILL.md) | Review the changes since a fixed point (commit, branch, tag, or merge-base) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/spec asked for?). Runs both reviews in parallel sub-agents and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\". | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`diagnosing-bugs`](saved/diagnosing-bugs/SKILL.md) | Diagnosis loop for hard bugs and performance regressions. Use when the user says "diagnose"/"debug this", or reports something broken/throwing/failing/slow. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`domain-modeling`](saved/domain-modeling/SKILL.md) | Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`ea`](saved/ea/SKILL.md) | **Slash only.** Your executive assistant: hand it anything, it remembers what it learns, and you never manage its context. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`git-guardrails-claude-code`](saved/git-guardrails-claude-code/SKILL.md) | Set up Claude Code hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. Use when user wants to prevent destructive git operations, add git safety hooks, or block git push/reset in Claude Code. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`grilling`](saved/grilling/SKILL.md) | Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`grill-me`](saved/grill-me/SKILL.md) | **Slash only.** A relentless interview to sharpen a plan or design. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`grill-with-docs`](saved/grill-with-docs/SKILL.md) | **Slash only.** A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`handoff`](saved/handoff/SKILL.md) | **Slash only.** Compact the current conversation into a handoff document for another agent to pick up. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`implement`](saved/implement/SKILL.md) | **Slash only.** Implement a piece of work based on a spec or set of tickets. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`implement-spec`](saved/implement-spec/SKILL.md) | **Slash only.** Implement the result of /to-spec and /to-tickets in code. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`improve-codebase-architecture`](saved/improve-codebase-architecture/SKILL.md) | **Slash only.** Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`loop-me`](saved/loop-me/SKILL.md) | **Slash only.** Grill me about specs for the workflows I want to build, within this workspace. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`migrate-to-shoehorn`](saved/migrate-to-shoehorn/SKILL.md) | Migrate test files from `as` type assertions to @total-typescript/shoehorn. Use when user mentions shoehorn, wants to replace `as` in tests, or needs partial test data. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`perfect-docs`](saved/perfect-docs/SKILL.md) | The target state for a library's documentation site: quick starts, Learn, Guides and Reference, one home per fact, concepts taught in learning-graph order, every code example checked against the source, every export covered, rigorous cross-links, redirects for every moved URL. Use when writing, restructuring or auditing a docs site, deciding where a piece of documentation belongs, or adding a check that keeps docs true to the code. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`pr`](saved/pr/SKILL.md) | Use when writing a PR body. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`prototype`](saved/prototype/SKILL.md) | Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`research`](saved/research/SKILL.md) | Investigate a question against high-trust primary sources and capture the findings as a Markdown file in the repo. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`retro`](saved/retro/SKILL.md) | **Slash only.** Conduct a retrospective on a coding session. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`scaffold-exercises`](saved/scaffold-exercises/SKILL.md) | Create exercise directory structures with sections, problems, solutions, and explainers that pass linting. Use when user wants to scaffold exercises, create exercise stubs, or set up a new course section. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`setup-matt-pocock-skills`](saved/setup-matt-pocock-skills/SKILL.md) | **Slash only.** Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`setup-ts-deep-modules`](saved/setup-ts-deep-modules/SKILL.md) | **Slash only.** Wire dependency-cruiser into a TypeScript repo so each package is a deep module, with implementation hidden in subfolders and reachable only through its entry-point files. User-invoked. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`software-factory`](saved/software-factory/SKILL.md) | **Slash only.** Shared language for designing a software factory: the tasks it runs and the services it plugs into. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`tdd`](saved/tdd/SKILL.md) | Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`teach`](saved/teach/SKILL.md) | **Slash only.** Teach the user a new skill or concept, within this workspace. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`to-questionnaire`](saved/to-questionnaire/SKILL.md) | **Slash only.** Turn a decision you can't fully answer into a questionnaire for someone else to fill in. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`to-spec`](saved/to-spec/SKILL.md) | **Slash only.** Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`to-tickets`](saved/to-tickets/SKILL.md) | **Slash only.** Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`triage`](saved/triage/SKILL.md) | **Slash only.** Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`wait-what`](saved/wait-what/SKILL.md) | **Slash only.** Stop. That last message did not land: re-pitch it. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`wayfinder`](saved/wayfinder/SKILL.md) | **Slash only.** Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`wizard`](saved/wizard/SKILL.md) | Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`writing-beats`](saved/writing-beats/SKILL.md) | **Slash only.** Writing, exploit; assemble raw material into a journey of beats, grounding each term before a beat leans on it. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`writing-for-agents`](saved/writing-for-agents/SKILL.md) | Writing documents for agents. Use when creating or editing skills, or modifying AGENTS.md or CLAUDE.md. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`writing-fragments`](saved/writing-fragments/SKILL.md) | **Slash only.** Writing, explore: mine raw fragments, no structure yet. | [mattpocock/skills](https://github.com/mattpocock/skills) |
| [`writing-shape`](saved/writing-shape/SKILL.md) | **Slash only.** Writing, exploit: shape raw material into an article, paragraph by paragraph. | [mattpocock/skills](https://github.com/mattpocock/skills) |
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
