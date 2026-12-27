# What a good test is

The examples are .NET and React. For another stack, use its equivalents: pytest or Go's `testing` package for the runner, Testcontainers for the real database (it exists for most languages), and the stack's fake clock.

- **Behaviour through public seams.** A test calls the same interface a real caller uses: the HTTP endpoint, the handler, the component as rendered. It survives a refactor that keeps behaviour the same.
- **Independent expected values.** The expected value comes from a literal, a worked example or the spec, never from recomputing it the way the code does.
- **Real infrastructure where it matters.** Data access is tested against the real database engine in Testcontainers, through `WebApplicationFactory` for APIs. Mock only what you do not own and cannot run: third-party HTTP APIs (fake them at the HTTP boundary), clocks (`FakeTimeProvider`), randomness.
- **Deterministic.** Time comes from `TimeProvider`, not `DateTime.UtcNow`. Wait on conditions, never on `Task.Delay`. Each test sets up its own data.
- **Named for the behaviour.** `PlaceOrder_WhenStockIsZero_Returns409` reads as a specification.
- **React components** are tested by what the user sees and does (Testing Library queries by role and label, `user-event`), with the network mocked by MSW.

## Smells

- **Implementation-coupled**: the test mocks internal collaborators or checks private state, so it breaks on a refactor while behaviour stays the same.
- **Tautological**: the assertion can never disagree with the code (it recomputes the answer, or asserts a mock returned what it was told to).
- **Horizontal**: all tests written first, then all code. Write one test and its code at a time instead.
