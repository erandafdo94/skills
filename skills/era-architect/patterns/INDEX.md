# Pattern catalog index

The catalog is a map, not the territory. Each entry gives when to use it, when to avoid it, how it looks in .NET or React, and a source. Verify library versions against current docs, and licences against [libraries.md](../../era-shared/libraries.md), before recommending a library.

Route the problem by its signals:

| Signal in the requirement | Read |
|---|---|
| How to organise the codebase, module boundaries, monolith vs services | [structure.md](structure.md) |
| An entity with a lifecycle, approvals, multi-step processes, long-running work | [workflow.md](workflow.md) |
| Read/write imbalance, audit history, concurrency conflicts, caching, scale of data | [data.md](data.md) |
| Services or modules talking async, events, queues, background jobs | [messaging.md](messaging.md) |
| External calls, spikes, partial outages, rate limits, retries | [resilience.md](resilience.md) |
| React state, data fetching, complex UI flows, frontend structure | [frontend.md](frontend.md) |
| None of the above | No file: name off-catalog candidates, as SKILL.md step 2 says |

Most requirements hit two files. Read every file the signals route to.
