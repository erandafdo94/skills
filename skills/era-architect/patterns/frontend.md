# Frontend patterns (React)

## Server state vs client state
- **Server state** (data owned by the backend) lives in a query library: TanStack Query, or RTK Query in a Redux app. It handles caching, deduplication, refetching and stale data.
- **Client state** (UI-only: open panels, form drafts) lives in `useState` or `useReducer`, lifted only as far as needed.
- **The trap**: copying server data into a global store, then hand-syncing it.
- **Source**: TanStack Query docs, "Does TanStack Query replace Redux?". Dodds, "Application State Management with React" (kentcdodds.com).

## Global client state
- **Use when**: many distant components share UI state (auth session, theme, a multi-panel editor).
- **Options**: React context for values that rarely change; Zustand or Redux Toolkit for frequent updates.
- **Avoid when**: the state has one owner; lift it up instead.

## UI state machine
- **Use when**: a component has modes with legal transitions (idle, validating, submitting, error, success) and boolean flags start contradicting each other.
- **Options**: `useReducer` with a discriminated union for simple cases; XState for nested or parallel states.
- **Source**: XState docs. Harel, "Statecharts" (1987).

## Derived state
- **Use when**: always. Compute values during render from props and state.
- **The trap**: `useEffect` that sets state from other state. It costs an extra render and drifts out of sync.
- **Source**: react.dev, "You Might Not Need an Effect".

## Feature-based folders
- **Use when**: the app has more than a handful of screens. Group by feature (`features/orders/{api,components,hooks}`), with a shared `components/ui` for primitives.
- **Source**: `bulletproof-react` (GitHub, alan2207). Feature-Sliced Design (feature-sliced.design) for a stricter layered variant.

## Optimistic updates
- **Use when**: the action almost always succeeds and latency hurts the experience (likes, toggles, reorders).
- **The trap**: no rollback path. Use the query library's `onMutate` / `onError` rollback.
- **Source**: TanStack Query docs, "Optimistic Updates".

## Forms
- **Use when**: any non-trivial form. React Hook Form with a schema validator (Zod); share the schema shape with the API contract where possible.
- **Source**: React Hook Form docs.

## API contract
- **Use when**: a .NET backend serves a TypeScript frontend. Generate the TypeScript client from the OpenAPI document (`Microsoft.AspNetCore.OpenApi` on the server; orval, NSwag or openapi-typescript on the client) so types cannot drift.
