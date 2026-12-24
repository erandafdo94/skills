# .NET defaults

Recommended defaults, each with its reason. Verify versions and licences before proposing (step 2).

## Layout

```
src/
  <Name>.Api/
  <Name>.<Module>/            # or Domain / Application / Infrastructure, per the chosen architecture
tests/
  <Name>.UnitTests/
  <Name>.IntegrationTests/
  <Name>.ArchitectureTests/
global.json
Directory.Build.props
Directory.Packages.props
.editorconfig
<Name>.slnx                   # or .sln on older SDKs
```

## Build settings (`Directory.Build.props`)

- `Nullable` set to `enable`: the compiler catches null bugs, so the code needs no defensive null checks.
- `TreatWarningsAsErrors` set to `true`: warnings never pile up.
- `AnalysisLevel` set to `latest-recommended`, plus `EnforceCodeStyleInBuild` set to `true`: `.editorconfig` style rules fail the build.
- `ImplicitUsings` set to `enable`.

Use central package management (`Directory.Packages.props`): one version per package across the solution. Pin the SDK in `global.json` with `rollForward: latestFeature`.

## Formatting

Use `.editorconfig` plus `dotnet format`. Take `.editorconfig` from `dotnet new editorconfig` and adjust only what the team disagrees with.

## Tests

| Need | Recommended | Alternative | Why |
|---|---|---|---|
| Test framework | xUnit v3 | TUnit, NUnit | Widest ecosystem; v3 adds parallelism control and better async |
| Assertions | Shouldly | AwesomeAssertions | FluentAssertions v8+ needs a commercial licence; AwesomeAssertions is its open-source fork |
| Mocks | NSubstitute | none (hand-written fakes) | Clean syntax. Moq had the 2023 SponsorLink data-collection incident |
| API integration | `WebApplicationFactory` (`Microsoft.AspNetCore.Mvc.Testing`) | | Runs the real pipeline in memory |
| Real database | Testcontainers (`Testcontainers.PostgreSql`, `Testcontainers.MsSql`, and others) | | Tests the real engine. The EF Core in-memory provider hides SQL behaviour, constraints and transactions |
| DB reset between tests | Respawn | Transaction rollback per test | Fast and deterministic |
| Test data | Bogus | Builders | Realistic data without hand-typed fixtures |
| Architecture rules | NetArchTest.Rules | ArchUnitNET | Fails the build when a layer references the wrong layer |
| Time | `TimeProvider` and `FakeTimeProvider` | | Makes time-based code testable without a static clock |

Integration tests share one container per test collection (xUnit collection fixture), not one per test.

## Libraries to flag

These moved to commercial licences in 2025. Mention it whenever one is proposed or already present: MediatR, AutoMapper, MassTransit v9+, FluentAssertions v8+. Plain handlers and hand-written mapping often remove the need for the first two.
