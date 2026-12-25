# Clean-architecture layouts

Dependency rule for every layout: **outer layers depend on inner ones, never the reverse**. The core (domain, application) has no framework, HTTP or storage imports. Infrastructure implements the interfaces (ports) the application declares.

## React + TypeScript

Vite, Vitest + Testing Library, MSW for network mocks, ESLint + Prettier.

```
src/
  domain/          entities and pure business rules; no React, no fetch
  application/     use cases and the ports (interfaces) they need
  infrastructure/  API clients and storage that implement the ports
  ui/              components, pages and hooks; calls use cases only
  main.tsx         wires infrastructure into the application
```

- `ui → application → domain`; `infrastructure → application`.
- Server data goes through TanStack Query inside `ui` hooks, backed by the use cases.
- Enforce the direction with ESLint `import/no-restricted-paths`.

## .NET

ASP.NET Core, xUnit, Testcontainers, `dotnet format`.

```
src/
  Domain/          entities, value objects; no package references
  Application/     use cases (handlers), ports, validation
  Infrastructure/  EF Core, external clients; implements Application ports
  Api/             endpoints, DI wiring
tests/
  Domain.Tests/  Application.Tests/  Api.Tests/ (integration, real database)
```

- `Api → Application → Domain`; `Infrastructure → Application`.
- Enforce the direction with project references, plus an architecture test (NetArchTest).

## Full stack

Put each app in its own folder (`web/`, `api/`), each with its own layout above.
