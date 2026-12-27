# Performance and cost patterns

## Request coalescing (single-flight)
- **Use when**: many callers ask for the same expensive value at the same moment.
- **Avoid when**: callers ask at different moments; coalescing only merges requests that overlap in time.
- **.NET**: `HybridCache.GetOrCreateAsync` coalesces concurrent misses per key; without a cache, a per-key `Lazy<Task<T>>` in a `ConcurrentDictionary`, removed when the task completes.
- **Source**: Go `singleflight` package docs. Microsoft Learn, "HybridCache library in ASP.NET Core".

## Shared subscription with fan-out
- **Use when**: many clients watch the same live value, such as a price. Subscribe once upstream per value, and push each change to every watching client.
- **Avoid when**: each client watches different data; the fan-out saves nothing.
- **.NET**: one background subscriber per watched key, reference-counted, publishing to SignalR groups.
- **Source**: Kleppmann, DDIA, ch.11. Microsoft Learn, "Manage users and groups in SignalR".

## Push instead of poll
- **Use when**: clients poll on a timer for changes that are rarer than the poll, or must see changes sooner than the poll allows.
- **Avoid when**: clients are short-lived or behind networks that drop long-lived connections; keep polling with a longer interval.
- **.NET / React**: SignalR or Server-Sent Events on the server; on the client, update the query cache from the stream instead of refetching.
- **Source**: Microsoft Learn, "Introduction to ASP.NET Core SignalR". MDN, "Using server-sent events".

## Batching
- **Use when**: one request makes many small calls of the same kind (N+1), to a database or an API that accepts many keys at once.
- **Avoid when**: the upstream has no batch endpoint and calls are already parallel.
- **.NET**: a DataLoader-style batcher (GreenDonut in Hot Chocolate), or one `WHERE id IN (...)` query.
- **Source**: graphql/dataloader README.

## Precompute
- **Use when**: the same expensive result is read far more often than its inputs change.
- **Avoid when**: inputs change on most reads; precomputing then does the work twice.
- **.NET**: a background job writes the result on input change; reads hit a table or a cache entry it owns.
- **Source**: Kleppmann, DDIA, ch.11 ("derived data").
