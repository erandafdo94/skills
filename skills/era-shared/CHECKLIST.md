# Review checklist

Shared by `era-review` and `era-codebase-check`. `CONVENTIONS.md` and the ADRs override any item here.

## Severity

- **Critical**: breaks production. A crash, wrong result, data loss, security hole, breaking API or schema change, or a failing build or test.
- **Major**: a real bug in some cases, a breach of a `CONVENTIONS.md` rule or ADR, a risky path with no test, or a performance problem at expected load.
- **Minor**: naming, style, small cleanups. Fine to merge. Never more than five; drop the rest.

A critical or major finding names a concrete scenario: the input or state, and the wrong outcome. One without a scenario is minor. Why: without that bar, each fresh review finds one more edge case and the verdict never settles.

## Correctness and failure modes
- The code does what the task or issue asked; nothing is missing or extra.
- Edge cases: empty, null, max size, boundaries, duplicates.
- Each category in [failure-modes.md](failure-modes.md) is handled where it applies.
- Errors travel the way `CONVENTIONS.md` says, and the caller gets a useful response (ProblemDetails, correct status code).

## Tests
- New behaviour is tested through public seams, and each risky failure mode has a test.
- Integration tests use a real database through Testcontainers, not the EF Core in-memory provider.
- Tests are deterministic: no `Thread.Sleep` or `Task.Delay` for timing, no real clock, no order dependence.
- Each expected value comes from an independent source (a literal or the spec), not a recomputation of the code.

## Design
- **KISS**: the simplest design that meets the requirement.
- **SOLID**: one reason to change per class; dependencies point the way `CONVENTIONS.md` says.
- **YAGNI**: no abstraction, option or hook the task does not need.
- Code smells (Fowler, *Refactoring*, ch.3), always judgement calls: mysterious name, duplicated code, feature envy, data clumps, primitive obsession, repeated switches, shotgun surgery, divergent change, speculative generality, message chains, middle man, refused bequest.
- New code follows the pattern of the nearest existing feature.

## .NET
- Async all the way: no `.Result`, `.Wait()` or `async void` (except event handlers). `CancellationToken` flows through.
- `HttpClient` comes from `IHttpClientFactory` or a typed client, with a timeout and a resilience handler.
- `DbContext` is scoped, never captured by a singleton or shared across threads.
- EF Core reads use `AsNoTracking()` and `Select` projections; lists are paginated; no N+1 queries (check loops with database calls and lazy loading).
- `IDisposable` and `IAsyncDisposable` values are disposed (`using`, `await using`).
- Logs use message templates (`LogInformation("Order {OrderId}", id)`), never string interpolation.
- Time comes from `TimeProvider` or `DateTime.UtcNow`, never `DateTime.Now`, and is stored in UTC.
- Configuration is bound to options classes with validation (`ValidateOnStart`).

## React
- Server data goes through the query library; no copies of it in global state.
- Every data-fetching view has loading, error and empty states.
- No `useEffect` for derived state; effect dependencies are complete; every effect with a subscription or timer cleans up.
- List keys are stable IDs, never array indexes for dynamic lists.
- No `dangerouslySetInnerHTML` with unsanitised data.
- Interactive elements are reachable by keyboard and labelled.

## Other stacks
- For a stack with no section above (Python, Go, Java, React Native, and others), apply that stack's idiomatic equivalent of every .NET and React item: async and cancellation, pooled HTTP clients with timeouts, scoped database sessions, no N+1 queries, disposed resources, structured logs, UTC time, validated config, and the UI items for any frontend.

## Security
- Every endpoint has explicit authorisation, and resource access checks ownership or tenant (no IDOR).
- Input is validated at the boundary.
- SQL is parameterised; there is no string-built SQL, `FromSqlRaw` included.
- No secrets in code or committed config. No PII or tokens in logs.
- CORS, cookies (`Secure`, `HttpOnly`, `SameSite`) and headers are deliberate.

## Performance
- Queries hit indexes; new filter and sort columns have them.
- No unbounded result sets, loops or in-memory collections growing with data size.
- Hot paths avoid repeated allocations, repeated serialisation, and sync I/O.
- Caching has a clear owner for invalidation.

## Observability
- Failures are logged once, at the boundary that handles them, with enough context to debug.
- Distributed traces propagate (OpenTelemetry), and new external calls appear as spans.
- New background work and integrations have metrics or health checks.

## Data and migrations
- Migrations are backward compatible with the currently deployed app version (expand, then contract).
- Large-table changes avoid long locks: batched backfills, indexes created online or concurrently.
- New non-null columns have a default or a backfill.
- The migration has a rollback path, or the PR says why it does not.
