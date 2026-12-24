# Resilience patterns

Every call over a network can be slow, fail, or succeed without the caller knowing. Design each integration point for all three.

## Timeout
- **Use when**: always, on every outbound call. The default `HttpClient` timeout is 100 seconds, which is far too long.
- **.NET**: `Microsoft.Extensions.Http.Resilience` (`AddStandardResilienceHandler`), built on Polly v8. Pass `CancellationToken` all the way down.
- **Source**: Nygard, *Release It!* (2nd ed.), ch.5 "Timeouts".

## Retry with exponential backoff and jitter
- **Use when**: failures are transient (429, 503, network blips) and the operation is idempotent.
- **The trap**: retrying non-idempotent writes, and retry storms. Retries at every layer multiply each other.
- **Source**: Azure Architecture Center, "Retry pattern". AWS Builders' Library, "Timeouts, retries, and backoff with jitter".

## Circuit breaker
- **Use when**: a dependency is failing hard. Stop calling it and fail fast so threads and connections are not tied up.
- **Source**: Nygard, *Release It!*, ch.5 "Circuit Breaker". Fowler, "CircuitBreaker" (martinfowler.com/bliki).

## Bulkhead
- **Use when**: one slow dependency must not exhaust resources shared with others.
- **.NET**: separate named `HttpClient`s with their own concurrency limits, or a separate worker pool.
- **Source**: Nygard, *Release It!*, ch.5 "Bulkheads".

## Rate limiting and load shedding
- **Use when**: protecting your own API from spikes or abusive clients.
- **.NET**: ASP.NET Core rate limiting middleware (`AddRateLimiter`: fixed window, sliding window, token bucket, concurrency). Return 429 with `Retry-After`.
- **Source**: Nygard, *Release It!*, ch.5 "Shed Load". Microsoft Learn, "Rate limiting middleware in ASP.NET Core".

## Back pressure
- **Use when**: producers can outpace consumers (queues, streams, in-process channels).
- **.NET**: bounded `Channel<T>` with `BoundedChannelFullMode`.
- **Source**: Nygard, *Release It!*, ch.5 "Back Pressure".

## Health checks
- **Use when**: always, for anything deployed behind a load balancer or orchestrator.
- **.NET**: `AddHealthChecks()` with separate liveness (the process is up) and readiness (its dependencies are reachable) endpoints.
- **Source**: Microsoft Learn, "Health checks in ASP.NET Core".
