# Rollout patterns

## Database migrations
- **Expand, then contract.** Release 1 adds the new column or table and writes to both; release 2 switches reads; release 3 removes the old one. The old and new app versions must both work against the schema while the deploy rolls.
- **Order**: run the migration before the new code ships, never in the same step as a destructive change.
- **Large tables**: batch backfills, create indexes online (SQL Server `ONLINE = ON`) or concurrently (PostgreSQL `CREATE INDEX CONCURRENTLY`), and avoid column type changes that rewrite the table.
- **Rollback**: additive migrations need no rollback; the old code ignores the new column. Dropping or renaming data is **one-way**: take a backup or a copy first.

## Configuration and secrets
- **Order**: config and secrets ship before the code that reads them.
- **Validation**: options validated at startup (`ValidateOnStart`) fail the deploy instead of failing requests.
- **Rollback**: keep the old values until the release is verified.

## Feature flags
- **Default off** in production; turn on for internal users, then a percentage, then everyone.
- **Rollback**: turn the flag off. This is the fastest rollback there is, so put risky behaviour behind a flag.
- **Cleanup**: remove the flag and its dead branch after full rollout.

## API contracts
- **Additive changes only** within a version: new optional fields and new endpoints are safe; removed or renamed fields, new required fields and changed status codes break clients.
- **Breaking changes** get a new version (route or header), with the old one kept until every client has moved.
- **Order**: the server ships first, and clients after it.

## Message and event contracts
- **Consumers first**: deploy consumers that understand the new shape before producers start sending it.
- **Tolerant readers**: consumers ignore unknown fields.
- **In-flight messages**: messages already queued use the old shape; consumers must handle both until the queue drains.

## Background jobs
- **Overlap**: during a rolling deploy, old and new versions run at once. Jobs must be idempotent or hold a distributed lock.
- **Schedules**: a changed cron expression can fire twice or skip a run at the switch.

## Dependencies
- **Read the changelog** for every major version bump; check licences against [libraries.md](../era-shared/libraries.md).
- **Rollback**: redeploy the previous image. Ship lock files in the same commit so the rollback is exact.

## Caches
- **Shape changes**: a new serialised shape cannot be read by the old version and the reverse. Version the cache key (`orders:v2:{id}`).

## Infrastructure
- **Order**: apply infrastructure before the code that needs it. Preview it first (`terraform plan`, `az deployment what-if`).
- **Scaling and networking**: change them while the old code still runs, and check it still works before the new code ships.
- **Rollback**: re-apply the previous version of the infrastructure code. Deleting a resource that holds data is **one-way**: back it up first.

## Auth
- **Widen, then tighten**: first ship the new policies, roles or scopes alongside the old ones, then move clients and users, then remove the old ones. Tightening first locks users out.
- **Order**: grant roles and scopes in the identity provider before the code that checks them ships.
- **Rollback**: redeploy the previous version; keep the old roles and scopes until the release is verified.

## Staged rollout
- **Canary or slots**: deploy to a small share of traffic or a staging slot first, watch the signals, then promote.
- **Rollback**: shift traffic back, or swap the slot.
