# Data patterns

## Repository and unit of work
- **Use when**: you need a seam over persistence for a rich domain model.
- **Avoid when**: wrapping EF Core in a generic `IRepository<T>`. `DbContext` already is a unit of work and `DbSet` already is a repository; the wrapper hides `Include`, projection and tracking control.
- **Source**: Fowler, PoEAA, ch.10-11.

## Optimistic concurrency
- **Use when**: concurrent edits to the same row are possible and rare.
- **.NET**: a `rowversion` column (SQL Server) or `xmin` (Npgsql) as the concurrency token; handle `DbUpdateConcurrencyException`. Return 409 to the client.
- **Source**: Fowler, PoEAA, "Optimistic Offline Lock". Kleppmann, *Designing Data-Intensive Applications* (DDIA), ch.7.

## CQRS
- **Use when**: reads and writes have very different shapes or load, or reads need denormalised views.
- **Avoid when**: the same model serves both well. Start with separate query handlers over the same database (light CQRS) before separate stores.
- **.NET**: commands go through the domain model; queries use `AsNoTracking()` with `Select` projections, or Dapper.
- **Source**: Richardson, *Microservices Patterns*, ch.7. Fowler, "CQRS" (martinfowler.com/bliki).

## Event sourcing
- **Use when**: the history is the business value (finance, audit, compliance) or you need to rebuild state at any point in time.
- **Avoid when**: you only want an audit log; an append-only audit table is far cheaper. Event schema versioning is a permanent cost.
- **.NET**: Marten (PostgreSQL), EventStoreDB.
- **Source**: Richardson, *Microservices Patterns*, ch.6. Young, "CQRS Documents". Marten docs.

## Cache-aside
- **Use when**: reads dominate and slightly stale data is acceptable.
- **Avoid when**: you cannot define who invalidates the entry; that missing owner is the usual bug. Also when the value must be live: share the read ([performance.md](performance.md)) instead of keeping it.
- **.NET**: `HybridCache` (.NET 9 and later; in-memory plus distributed, with stampede protection). Output caching for whole responses.
- **Source**: Azure Architecture Center, "Cache-Aside pattern".

## Read replicas
- **Use when**: read load outgrows one database and the application tolerates replication lag.
- **The trap**: read-your-own-writes. Route a user's reads to the primary right after they write.
- **Source**: Kleppmann, DDIA, ch.5.

## Partitioning and sharding
- **Use when**: one database cannot hold the data or the write load. This is a late move; exhaust indexing, caching and replicas first.
- **The trap**: picking the partition key. It decides which queries stay cheap, forever.
- **Source**: Kleppmann, DDIA, ch.6.

## Idempotency keys
- **Use when**: clients retry writes (payments, orders, any POST behind a flaky network).
- **.NET**: an `Idempotency-Key` header; store the key and response in the same transaction as the write; replay the stored response on repeat.
- **Source**: Leach, "Implementing Stripe-like Idempotency Keys in Postgres" (brandur.org).
