# Layouts

## Simple

For CRUD and small apps. Group code by feature; split it into layers only when a feature grows business rules.

- **React + TypeScript**: Vite, Vitest + Testing Library, ESLint + Prettier. `src/features/<feature>/` holds that feature's components, hooks and API calls; shared pieces go in `src/shared/`.
- **.NET**: ASP.NET Core, xUnit, Testcontainers, `dotnet format`. One `Api` project with `Features/<Feature>/` folders (endpoint, handler, data access together), and one `Api.Tests` project with integration tests against a real database.

## Clean architecture

For domains with real business rules. Dependency rule for every layout: **outer layers depend on inner ones, never the reverse**. The core (domain, application) has no framework, HTTP or storage imports. Infrastructure implements the interfaces (ports) the application declares.

### React + TypeScript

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

### .NET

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

## Other stacks

For a stack without a layout here (Python, Go, Java, React Native), use the same shapes in its idiom: **simple** groups code by feature folder; **clean architecture** keeps the same four layers as packages or modules, with the same dependency rule. Use the stack's standard test runner, linter and formatter.

## Full stack

Put each app in its own folder (`web/`, `api/`), each with its own layout above. The two apps may use different architectures.
