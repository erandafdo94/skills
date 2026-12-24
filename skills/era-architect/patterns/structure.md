# Structure patterns

## Transaction script
- **Use when**: logic is simple, mostly CRUD with validation.
- **Avoid when**: the same business rules repeat across many scripts.
- **.NET**: a minimal API endpoint or handler that talks to `DbContext` directly.
- **Source**: Fowler, *Patterns of Enterprise Application Architecture* (PoEAA), ch.9.

## Domain model with aggregates
- **Use when**: rich invariants must hold together (an order total must match its lines, stock must not go negative).
- **Avoid when**: the domain is thin; aggregates then add ceremony with no rule to protect.
- **.NET**: entities with private setters and behaviour methods, one aggregate per transaction, EF Core owned types for value objects.
- **Source**: Evans, *Domain-Driven Design*, ch.6. Vernon, *Implementing Domain-Driven Design*, ch.10 (aggregate design rules).

## Layered / Clean / Hexagonal (ports and adapters)
- **Use when**: domain logic is valuable and must outlive frameworks, databases or vendors.
- **Avoid when**: small services or CRUD apps; layers then add mapping with no payoff.
- **.NET**: `Domain` (no dependencies), `Application` (use cases, ports), `Infrastructure` (EF Core, HTTP clients), `Api`. Enforce dependency direction with architecture tests (NetArchTest or ArchUnitNET).
- **Source**: Martin, *Clean Architecture*, ch.22. Cockburn, "Hexagonal Architecture" (alistair.cockburn.us).

## Vertical slice architecture
- **Use when**: features are mostly independent and change one at a time.
- **Avoid when**: features share heavy domain rules; those then get duplicated across slices.
- **.NET**: `Features/Orders/PlaceOrder.cs` holding request, validator, handler and endpoint together.
- **Source**: Bogard, "Vertical Slice Architecture" (jimmybogard.com).
- **Licensing**: check MediatR against [libraries.md](../../era-shared/libraries.md). Plain handler classes or minimal API endpoints do the same job.

## Modular monolith
- **Use when**: you need clear module boundaries but one deployable. This is the default for a new system with a small to mid-size team.
- **Avoid when**: modules have very different scaling or deployment needs.
- **.NET**: one project per module, a public contracts project per module, a schema per module, in-process events between modules. Architecture tests block cross-module references.
- **Source**: Grzybek, `modular-monolith-with-ddd` (GitHub). Richardson, *Microservices Patterns*, ch.2 (decomposition by business capability).

## Microservices
- **Use when**: independent teams need independent deploys, or parts have very different scale or availability needs.
- **Avoid when**: one team, unclear boundaries, or no operational maturity (CI/CD, tracing, on-call). Start with a modular monolith and extract later.
- **.NET**: .NET Aspire for local orchestration and service defaults, OpenTelemetry, one database per service.
- **Source**: Richardson, *Microservices Patterns*, ch.1-2. Microsoft, *.NET Microservices: Architecture for Containerized .NET Applications* (learn.microsoft.com).
