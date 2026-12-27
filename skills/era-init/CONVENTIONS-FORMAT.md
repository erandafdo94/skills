# CONVENTIONS.md format

`CONVENTIONS.md` holds what an agent cannot find by looking: the unwritten rules and the reason behind each. Config files, scripts and the folder tree are already the source of truth for themselves, so point to them instead of restating them.

Every rule is one line plus its reason. Rules are positive ("Return `Result<T>` from handlers"), not bans, unless a ban cannot be phrased positively.

## Template

```md
# Conventions

## Stack
{One line per layer: framework and version family, database, frontend, test stack.}

## Architecture
{The pattern in one or two lines. Point to the ADRs.}
- Dependency direction: {for example, Api → Application → Domain; Infrastructure → Application}.

## Branches
- Feature branches come from `{branch}`; PRs target `{branch}`. Why: {for example, `main` is production}.
- Hotfix branches (`hotfix/...`) come from `{production branch}`; PRs target `{production branch}`, then merge back into `{branch}`.

## Rules
- {Rule}. Why: {reason}.

## Errors and validation
- {How errors travel: exceptions, Result type, ProblemDetails.} Why: {reason}.

## Testing
- {What gets unit tests, what gets integration tests, where test seams sit.} Why: {reason}.

## Commands
- Build: `{command}`
- Test: `{command}`
- Format: `{command}`
```

Keep it under about 60 lines. When it grows past that, the rules are restating config or code.
