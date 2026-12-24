# Common suspects

Bug classes that cause most .NET and React production issues, by symptom.

## Hangs, timeouts, thread starvation
- **Sync over async**: `.Result`, `.Wait()` or `.GetAwaiter().GetResult()` on a request path starves the thread pool under load.
- **Missing timeouts**: an outbound `HttpClient` call with the default 100-second timeout.
- **Connection pool exhaustion**: `DbContext` or connections not disposed; long transactions.
- **Socket exhaustion**: `new HttpClient()` per call instead of `IHttpClientFactory`.

## Intermittent wrong data or exceptions
- **`DbContext` shared across threads**: "A second operation was started on this context".
- **Captive dependency**: a scoped service (like `DbContext`) injected into a singleton.
- **Race conditions**: read-then-write without a concurrency token or a lock; double submits.
- **Static or singleton mutable state** shared across requests.

## Wrong values
- **Time**: local time vs UTC, DST boundaries, `DateTime.Kind` lost through serialisation.
- **Culture**: `decimal.Parse` or `ToString()` without `CultureInfo.InvariantCulture`.
- **EF Core tracking**: stale tracked entities, `AsNoTracking` reads then updates, missing `Include`.
- **Floating point** for money instead of `decimal`.

## Slow
- **N+1 queries**: a loop with a database call, or lazy loading.
- **Missing index** for a new filter or sort column.
- **Over-fetching**: loading whole entities where a `Select` projection would do; no pagination.
- **Cache stampede**: many requests rebuilding the same expired entry.

## After a deploy
- **Migration** ran with a table lock, or the old app version cannot read the new schema.
- **Config** missing in one environment; options not validated at startup.
- **Contract change**: an API or message shape changed while consumers still use the old one.

## React
- **Stale closure**: a callback or effect reading an old value of state.
- **Effect dependencies** incomplete, or an effect without cleanup (double subscriptions, leaks).
- **Unstable list keys** (array indexes) causing wrong rows to update.
- **Out-of-order responses**: an older request resolving after a newer one and overwriting it.
- **StrictMode double-invoke** exposing effects that are not idempotent.
