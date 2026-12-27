---
name: era-ship
description: Plan a safe release of a branch or PR (deploy order, flags, what to watch, how to roll back), and verify it after deploy.
disable-model-invocation: true
argument-hint: "Branch or PR, or 'verify <PR>' after deploying"
---

Get the change into production without an incident. The output is a **release plan**: every risky part of the change gets a deploy order, a signal to watch and a rollback.

When the argument is `verify`, skip to step 6. The PR is the one named after `verify`; without one, list your recently merged PRs (`gh pr list --state merged --author @me --limit 5`) and ask which one was deployed.

## 1. Pin the change

The diff between the branch or PR and its base (`git diff <base>...HEAD`, or `gh pr diff`). The base is the first that gives one: the user's argument, the PR's base (`gh pr view --json baseRefName`), the base `## Branches` in `CONVENTIONS.md` gives for this branch's kind (a hotfix when its name starts with `hotfix/` or it was cut from the production branch, otherwise a feature), or else ask the user. Read `CONVENTIONS.md` and `docs/adr/` if they exist, and any deploy docs or pipeline files (`.github/workflows`, `azure-pipelines.yml`, `Dockerfile`, infrastructure code) to learn how this repo deploys.

Done when you can state how the repo deploys in one line ("GitHub Actions builds an image and deploys to Azure Container Apps, staging then production").

## 2. List what the change touches

Check the diff for every item below and mark each one present or absent:

- Database schema or data migrations
- Configuration, secrets or feature flags
- Public API contract (routes, request or response shape, status codes)
- Message or event contracts
- Background jobs or schedules
- Dependencies (new packages, version bumps)
- Infrastructure (resources, scaling, networking)
- Caches (key format, serialised shape)
- Auth (policies, scopes, roles)

Done when every item is marked, with `file:line` for each present one.

## 3. Plan the rollout

For each present item, read its section of [rollout.md](rollout.md) and write its deploy order and rollback. Then combine the items into one ordered sequence: what ships first, what waits, and what each step needs before the next can start.

When the branch is a hotfix, the last step merges the production branch back into the feature base that `## Branches` names, so the fix is not lost at the next release.

Done when every present item has an order and a rollback, and every step that cannot be undone is marked **one-way** with how to recover instead.

## 4. Plan what to watch

For each changed path, name the signal that would show it breaking: the error rate on the endpoint, p95 latency, queue depth, dead-letter count, a business metric (orders per minute). Give each signal a threshold and a watch window. If an observability tool is connected (Grafana, Application Insights, Railway), write the exact queries.

Done when every changed path has a signal, a threshold and a window.

## 5. Release plan

Show the user:

```md
## Release plan: {risk: low | medium | high}

### Order
1. {step}: {what}. Rollback: {how}. {one-way, if so}

### Watch for {window}
- {signal}: {threshold}. Query: `{query}`

### Roll back if
{the trigger, in one line}
```

Ask, then add it to the PR body as a `## Rollout` section. Why: `verify` runs in a later session and reads the plan from there.

## 6. Verify after deploy

Read the `## Rollout` section from that PR's body (`gh pr view <PR> --json body`). If there is none, run steps 1 to 4 first. Run its watch queries through the connected tool, comparing the window before the deploy with the window after it. If no tool is connected, give the user the queries to run and wait for the numbers.

Report each signal as ✓ (within threshold) or ✗ (breached, with the numbers). Recommend a rollback when any ✗ matches the rollback trigger.
